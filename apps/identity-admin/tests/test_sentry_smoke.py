"""T100 ss-7 — django-common 관리 명령 sentry_smoke가 identity-admin 설정에서 잡히고 돈다.

계약(정본): contracts/pod-template.md 「django-common 공개 API」의 sentry_smoke 문단 · contracts/identity-admin-api.md §관측 Sentry 줄
(T100 보정 2026-12-17 — 「identity-admin의 운영 urlconf에는 그 경로가 없다」). 명령 자체의 사례 묶음(ss-1 – ss-6)은 django-common
tests/test_sentry_smoke.py가 맡고, 여기서는 pod 설정(INSTALLED_APPS · ALLOWED_HOSTS · OUTBOX_SOURCE · APP_GIT_SHA · ENV)으로의 발견 ·
실행과 운영 urlconf 격리만 본다.

- 전송 대역 = 127.0.0.1 임시 포트의 Sentry ingest 대역(POST 본문을 풀어 쌓고 200으로 답한다) — 명령은 configure_sentry()를 그대로
  부르고 SDK의 실제 HttpTransport가 이 대역으로 보낸다(바깥 네트워크 0 · 이름 조회 0).
- 시험 동안 SENTRY_* · 프록시 env를 지우고 NO_PROXY=127.0.0.1을 둔다 · 구조 로그는 log_lines sink로 받는다(PodConfig.ready가 건
  stdout 핸들러를 바꾼다) · 끝나면 Sentry 클라이언트를 닫고 전역 scope에서 뗀다.
- 가짜 DSN은 자격 꼴 URL이라 단언 식에 넣지 않는다(tests._secret.Secret — repr 가림).

빨간 상태(구현 전): 맨 앞의 `get_commands()` 단언이 실패한다(명령이 없다).
"""

from __future__ import annotations

import gzip
import io
import os
import re
import threading
from collections.abc import Iterator
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from typing import TYPE_CHECKING, Any

import pytest
import sentry_sdk
from django.conf import settings as django_settings
from django.core.management import call_command, get_commands
from django.urls import Resolver404, resolve
from sentry_sdk.envelope import Envelope

from tests._secret import Secret

if TYPE_CHECKING:
    from pytest_django.fixtures import SettingsWrapper

    from tests.conftest import LogLines

COMMAND = "sentry_smoke"
SMOKE_PATH = "/sentry-smoke"
POD_URLCONFS = ("identity_admin.urls", "identity_admin.urls_admin")
LOOPBACK = "127.0.0.1"
SVC_HOST = "identity-admin.test.svc"  # tests/settings.py ALLOWED_HOSTS 자리값
RELEASE = "identity-admin@0000000"  # OUTBOX_SOURCE @ APP_GIT_SHA(tests/settings.py 자리값)
OUTPUT = re.compile(
    r"sentry_smoke: event_id=(?P<event_id>[0-9a-f]{32}) request_id=(?P<request_id>[A-Za-z0-9._:-]{1,128})"
    r" environment=(?P<environment>[a-z]+)"
)
PROXY_ENVS = ("HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY", "NO_PROXY", "http_proxy", "https_proxy", "all_proxy", "no_proxy")


class IngestDouble:
    """127.0.0.1 임시 포트의 Sentry ingest 대역(데몬 스레드) — POST 본문(gzip이면 풀어서)을 쌓고 200 `{}`로 답한다."""

    def __init__(self) -> None:
        self._lock = threading.Lock()
        self._bodies: list[bytes] = []
        double = self

        class Handler(BaseHTTPRequestHandler):
            def do_POST(self) -> None:  # 메서드 이름은 BaseHTTPRequestHandler 규약(do_<METHOD>)이다
                raw = self.rfile.read(int(self.headers.get("Content-Length") or "0"))
                if (self.headers.get("Content-Encoding") or "").strip().lower() == "gzip":
                    raw = gzip.decompress(raw)
                with double._lock:
                    double._bodies.append(raw)
                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", "2")
                self.end_headers()
                self.wfile.write(b"{}")

            def log_message(self, format: str, *args: Any) -> None:  # 인자 이름 format은 부모 시그니처 그대로다
                """요청 로그를 끈다."""

        self._server = ThreadingHTTPServer((LOOPBACK, 0), Handler)
        self._thread = threading.Thread(
            target=self._server.serve_forever, kwargs={"poll_interval": 0.05}, name="ia-smoke-ingest", daemon=True
        )
        self._thread.start()

    @property
    def dsn(self) -> Secret:
        return Secret(f"http://ia-smoke-public@{LOOPBACK}:{self._server.server_address[1]}/1")

    def events(self) -> list[dict[str, Any]]:
        with self._lock:
            bodies = list(self._bodies)
        return [event for body in bodies if (event := Envelope.deserialize(body).get_event()) is not None]

    def close(self) -> None:
        self._server.shutdown()
        self._server.server_close()
        self._thread.join(timeout=5)


@pytest.fixture
def ingest(settings: SettingsWrapper, monkeypatch: pytest.MonkeyPatch) -> Iterator[IngestDouble]:
    """env 위생 · SENTRY_DSN = ingest 대역 · 끝나면 Sentry 클라이언트를 닫고(마지막 flush가 대역에 닿게) 대역을 닫는다."""
    for name in list(os.environ):
        if name.upper().startswith("SENTRY_"):
            monkeypatch.delenv(name)
    for name in PROXY_ENVS:
        monkeypatch.delenv(name, raising=False)
    monkeypatch.setenv("NO_PROXY", LOOPBACK)
    double = IngestDouble()
    settings.SENTRY_DSN = double.dsn
    try:
        with sentry_sdk.isolation_scope():
            try:
                yield double
            finally:
                sentry_sdk.get_client().close()
                sentry_sdk.get_global_scope().set_client(None)
    finally:
        double.close()


def test_ss_7_sentry_smoke_runs_with_pod_settings(ingest: IngestDouble, log_lines: LogLines) -> None:
    """ss-7 — identity-admin 설정에서 sentry_smoke가 django_common 앱 명령으로 발견된다 · 실행하면 stdout 한 줄이고 ingest 대역이
    오류 이벤트 하나를 받는다(event_id · request_id 태그 · environment = stdout 값 · release = identity-admin@<APP_GIT_SHA> · 요청
    url 호스트 = ALLOWED_HOSTS의 svc 호스트) · 명령 뒤 ROOT_URLCONF · MIDDLEWARE가 그대로다 · pod 운영 urlconf 둘(m2m · admin)
    어디에도 스모크 경로가 없다(OpenAPI 스냅샷 불변은 test_openapi_snapshot.py가 본다)."""
    assert get_commands().get(COMMAND) == "django_common"
    before = (django_settings.ROOT_URLCONF, list(django_settings.MIDDLEWARE))
    out = io.StringIO()
    call_command(COMMAND, stdout=out)
    lines = out.getvalue().splitlines()
    assert len(lines) == 1
    match = OUTPUT.fullmatch(lines[0])
    assert match is not None
    events = ingest.events()
    assert len(events) == 1
    event = events[0]
    assert event.get("event_id") == match["event_id"]
    assert event.get("tags", {}).get("request_id") == match["request_id"]
    assert event.get("environment") == "test" == match["environment"]
    assert event.get("release") == RELEASE
    assert event.get("request", {}).get("url") == f"http://{SVC_HOST}{SMOKE_PATH}"
    failed = [record for record in log_lines() if record.get("event") == "request_failed"]
    assert [record.get("request_id") for record in failed] == [match["request_id"]]
    after = (django_settings.ROOT_URLCONF, list(django_settings.MIDDLEWARE))
    assert after == before
    for urlconf in POD_URLCONFS:
        with pytest.raises(Resolver404):
            resolve(SMOKE_PATH, urlconf=urlconf)
