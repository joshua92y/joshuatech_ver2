"""T100 ss-1 – ss-6 — 관리 명령 sentry_smoke(US7 AC3 「의도적 예외」).

계약(정본): contracts/pod-template.md 「django-common 공개 API」의 sentry_smoke 문단 · contracts/identity-admin-api.md §관측 Sentry 줄
(T100 보정 2026-12-17). 설계 근거: design/t073-design.md D28 인계 · T100 브리프 §3.4 · §5(ss-*).

- 전송 대역 = 127.0.0.1 임시 포트의 Sentry ingest 대역(IngestDouble — POST /api/<project>/envelope/를 풀어 쌓고 정해 둔 상태 코드로
  답한다). 명령은 운영과 똑같이 configure_sentry()를 부르고(전송 이음매 없음), SDK의 실제 HttpTransport가 이 대역으로 보낸다 —
  전송 실패 · 비 2xx · 시간 초과 판정이 실제 전송 계층의 동작으로 시험된다. 바깥 네트워크 0 · 이름 조회 0(DSN 호스트는 IPv4 리터럴).
- 시험마다 SENTRY_* · 프록시 env를 지우고 NO_PROXY=127.0.0.1을 둔다(개발자 셸 · Windows 레지스트리 프록시가 루프백 DSN을 프록시로
  보내지 않게 — stdlib getproxies는 env에 프록시 키가 하나라도 있으면 레지스트리를 읽지 않는다). Sentry 클라이언트는 시험이 끝나면
  닫고 전역 scope에서 뗀다(T071 sentry_scope와 같은 정리).
- 시험 설정의 OUTBOX_SOURCE(identity-admin) · APP_GIT_SHA(0000000)로 release = identity-admin@0000000 · ENV = test.
- 가짜 DSN은 자격 꼴 URL이라 단언 식에 넣지 않는다 — 누출 판정은 이름 목록(_leaks)으로만 단언한다(규칙 django-pod.md §Tests).
- 출력 위생(계약 ⑥): 명령은 urllib3 로거 트리를 끄고 되돌리지 않으므로 그 상태가 시험 세션에 남는다(다른 시험은 urllib3 로그에
  기대지 않는다). 연결 실패 사례는 urllib3 로거를 기본(NOTSET)으로 되돌린 뒤 시작한다 — 배경 전송이 남는 사례(flush 시간 초과 —
  응답 없는 소켓 · 닫힌 뒤의 재전송)는 그 뒤에 둔다(남은 재시도 줄이 되돌린 로거로 이 시험의 sink에 닿지 않게).

빨간 상태(구현 전): 시험마다 맨 앞의 `COMMAND in get_commands()`가 실패한다(명령이 없으면 call_command도 CommandError라 부정
사례가 구현 전에 초록이 되지 않게 먼저 본다 — identity-admin test_identity_commands.py와 같은 순서).
"""

from __future__ import annotations

import gzip
import importlib
import io
import logging
import os
import re
import threading
from collections.abc import Callable, Iterator, Mapping
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from typing import TYPE_CHECKING, Any

import pytest
import sentry_sdk
from django.conf import settings as django_settings
from django.core.management import CommandError, call_command, get_commands
from django.http import HttpRequest, HttpResponse
from django.test import RequestFactory
from django.urls import Resolver404, resolve
from django.urls.utils import get_callable
from sentry_sdk.envelope import Envelope

from django_common import observability
from django_common.observability import configure_sentry
from tests._obs_fakes import blackhole, call_wsgi, closed_port
from tests._problem import assert_problem, problem_type
from tests._secret import Secret

if TYPE_CHECKING:
    from pytest_django.fixtures import SettingsWrapper

    from tests.conftest import LogLines

COMMAND = "sentry_smoke"
SMOKE_URLCONF = "django_common._sentry_smoke"
SMOKE_PATH = "/sentry-smoke"
SMOKE_ERROR = "SentrySmokeError"
# 고정 문구(계약 「고정 문구의 SentrySmokeError」) — 구현이 이 문구 그대로를 던져야 한다.
SMOKE_MESSAGE = "sentry_smoke: 의도적 예외 — US7 AC3 스모크(운영 오류가 아니다)"
REQUEST_ID_MIDDLEWARE = "django_common.observability.RequestIdMiddleware"
LOOPBACK = "127.0.0.1"
DSN_KEY = "smoke-public"
SVC_HOST = "identity-admin.test.svc"
# 첫 `.svc` 항목이 골라져야 한다(앞의 testserver · 뒤의 다른 svc 이름은 고르지 않는다).
ALLOWED_HOSTS = ["testserver", SVC_HOST, "second-pod.test.svc"]
RELEASE = "identity-admin@0000000"
OUTPUT = re.compile(
    r"sentry_smoke: event_id=(?P<event_id>[0-9a-f]{32}) request_id=(?P<request_id>[A-Za-z0-9._:-]{1,128})"
    r" environment=(?P<environment>[a-z]+)"
)
REQUEST_ID = re.compile(r"[A-Za-z0-9._:-]{1,128}")
SENTRY_HEADER_ALLOWLIST = frozenset({"host", "user-agent", "accept", "content-type", "content-length"})
PROXY_ENVS = ("HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY", "NO_PROXY", "http_proxy", "https_proxy", "all_proxy", "no_proxy")
SHORT_TIMEOUT = "0.3"
# --timeout 거부 값(0 초과 60 이하의 유한한 수만 받는다).
BAD_TIMEOUTS = ("0", "-1", "nan", "inf", "60.5", "abc")
# 연결 단계에서 바로 실패하는 목적지(0.0.0.0:<닫힌 포트>) — Linux는 루프백으로 바꿔 ECONNREFUSED · Windows는 WSAEADDRNOTAVAIL(둘 다
# 즉시 · urllib3 NewConnectionError → 연결 재시도 3번). 닫힌 127.0.0.1 포트는 Windows에서 SYN 재시도로 시도마다 약 2 s(4번 = 약 8 s)라
# 쓰지 않는다. 프로젝트 id는 다른 사례(1)와 달라 이 사례의 경로만 바늘이 된다.
CONNECT_FAIL_HOST = "0.0.0.0"  # noqa: S104 — 바인드가 아니라 연결 실패 목적지다
CONNECT_FAIL_PROJECT = "7"
URLLIB3 = "urllib3"
URLLIB3_POOL = "urllib3.connectionpool"  # 연결 재시도 WARNING
URLLIB3_CONNECTION = "urllib3.connection"  # 인증서 호스트 불일치 · 머리 해석 실패 WARNING(호스트 · URL을 싣는다)
URLLIB3_LATER = "urllib3.sentry_smoke_later"  # 명령 뒤에 처음 생기는 urllib3.* 로거(NOTSET → urllib3의 수준을 물려받는다)
URLLIB3_PROBE = "sentry-smoke-urllib3-probe"  # 이 시험이 urllib3 로거로 직접 남기는 표식 줄(값 없음)


# --- 전송 대역 -----------------------------------------------------------------------------------------------------


class IngestDouble:
    """127.0.0.1 임시 포트의 Sentry ingest 대역(데몬 스레드) — POST 본문(gzip이면 풀어서)을 쌓고 status로 답한다.

    sentry-sdk HttpTransport는 brotli가 없으면 gzip으로 보낸다. 다른 Content-Encoding은 problems에 싣는다(시험이 0을 단언한다).
    """

    def __init__(self) -> None:
        self.status = 200
        self._lock = threading.Lock()
        self._bodies: list[bytes] = []
        self._problems: list[str] = []
        double = self

        class Handler(BaseHTTPRequestHandler):
            def do_POST(self) -> None:  # 메서드 이름은 BaseHTTPRequestHandler 규약(do_<METHOD>)이다
                length = int(self.headers.get("Content-Length") or "0")
                raw = self.rfile.read(length)
                encoding = (self.headers.get("Content-Encoding") or "").strip().lower()
                with double._lock:
                    if encoding == "gzip":
                        double._bodies.append(gzip.decompress(raw))
                    elif encoding == "":
                        double._bodies.append(raw)
                    else:
                        double._problems.append(f"content-encoding:{encoding}")
                    status = double.status
                payload = b"{}"
                self.send_response(status)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(payload)))
                self.end_headers()
                self.wfile.write(payload)

            def log_message(self, format: str, *args: Any) -> None:  # 인자 이름 format은 부모 시그니처 그대로다
                """요청 로그를 끈다(기본 구현은 요청마다 stderr에 한 줄을 쓴다)."""

        self._server = ThreadingHTTPServer((LOOPBACK, 0), Handler)
        self._thread = threading.Thread(
            target=self._server.serve_forever, kwargs={"poll_interval": 0.05}, name="smoke-ingest-double", daemon=True
        )
        self._thread.start()

    @property
    def port(self) -> int:
        return int(self._server.server_address[1])

    @property
    def dsn(self) -> Secret:
        return dsn_for(self.port)

    @property
    def requests(self) -> int:
        with self._lock:
            return len(self._bodies) + len(self._problems)

    @property
    def problems(self) -> list[str]:
        with self._lock:
            return list(self._problems)

    def events(self) -> list[dict[str, Any]]:
        """받은 envelope 가운데 오류 이벤트 항목의 payload(직렬화된 dict) 전부."""
        with self._lock:
            bodies = list(self._bodies)
        found: list[dict[str, Any]] = []
        for body in bodies:
            event = Envelope.deserialize(body).get_event()
            if event is not None:
                found.append(event)
        return found

    def close(self) -> None:
        self._server.shutdown()
        self._server.server_close()
        self._thread.join(timeout=5)


def dsn_for(port: int) -> Secret:
    """루프백 포트를 가리키는 가짜 DSN(비밀 아님 — 공개 키 자리는 낱말 · repr은 가린다)."""
    return Secret(f"http://{DSN_KEY}@{LOOPBACK}:{port}/1")


# --- 헬퍼 ------------------------------------------------------------------------------------------------------


def _leaks(text: str, needles: Mapping[str, str]) -> list[str]:
    """needles(이름 → 감시 값) 가운데 text에 나타난 것의 이름 목록 — 값은 실패 출력에 싣지 않는다."""
    return sorted(name for name, needle in needles.items() if needle and needle in text)


def _dsn_needles(dsn: str, port: int) -> dict[str, Secret]:
    """출력 · 오류 메시지에 없어야 할 것 — DSN 전체 · 공개 키 자리 · ingest 호스트 · 포트 · 합성 요청 Host(svc 호스트)."""
    return {
        "dsn": Secret(dsn),
        "dsn-key": Secret(f"{DSN_KEY}@"),
        "ingest-host": Secret(LOOPBACK),
        "ingest-port": Secret(f":{port}"),
        "svc-host": Secret(SVC_HOST),
    }


def _run(*args: str) -> str:
    """call_command(sentry_smoke, *args) — 명령의 stdout 전체를 돌려준다."""
    out = io.StringIO()
    call_command(COMMAND, *args, stdout=out)
    return out.getvalue()


def _run_failing(*args: str) -> tuple[CommandError, str]:
    """CommandError로 끝나야 하는 실행 — (예외, 명령의 stdout 전체)."""
    out = io.StringIO()
    with pytest.raises(CommandError) as caught:
        call_command(COMMAND, *args, stdout=out)
    return caught.value, out.getvalue()


def _only_event(double: IngestDouble) -> dict[str, Any]:
    events = double.events()
    assert len(events) == 1, f"ingest 대역이 받은 오류 이벤트 {len(events)}건"
    return events[0]


def _exception_value(event: Mapping[str, Any]) -> dict[str, Any]:
    """바깥(마지막) 예외 값 — 연쇄가 없으면 하나뿐이다."""
    values = event.get("exception", {}).get("values", [])
    assert values, "이벤트에 exception.values가 없다"
    value: dict[str, Any] = values[-1]
    return value


def _frames(event: Mapping[str, Any]) -> list[dict[str, Any]]:
    frames: list[dict[str, Any]] = []
    for value in event.get("exception", {}).get("values", []):
        stacktrace = value.get("stacktrace") if isinstance(value, dict) else None
        if isinstance(stacktrace, dict):
            frames.extend(frame for frame in stacktrace.get("frames", []) if isinstance(frame, dict))
    return frames


def _urllib3_loggers() -> list[logging.Logger]:
    """지금 있는 urllib3 로거 트리(urllib3 · urllib3.*)의 Logger 전부(PlaceHolder 제외)."""
    found = [logging.getLogger(URLLIB3)]
    found.extend(
        item
        for name, item in list(logging.Logger.manager.loggerDict.items())
        if isinstance(item, logging.Logger) and name.startswith(f"{URLLIB3}.")
    )
    return found


def _probe_urllib3(log_lines: LogLines, *names: str) -> list[Any]:
    """로거(names)마다 표식 CRITICAL 줄을 하나씩 남기고, sink에 닿은 표식 줄의 logger 이름 목록을 돌려준다(가장 높은 수준으로
    남겨 「모든 수준에서 끈다」를 본다)."""
    for name in names:
        logging.getLogger(name).critical(URLLIB3_PROBE)
    return [record.get("logger") for record in log_lines() if record.get("event") == URLLIB3_PROBE]


def _smoke_module() -> Any:
    return importlib.import_module(SMOKE_URLCONF)


def _handler(value: object) -> Callable[..., HttpResponse]:
    """urlconf 모듈의 handlerNNN 값(호출 가능 또는 점 경로) → 호출 가능."""
    handler: Callable[..., HttpResponse] = value if callable(value) else get_callable(value)
    return handler


# --- 픽스처 ------------------------------------------------------------------------------------------------------


@pytest.fixture
def smoke(settings: SettingsWrapper, monkeypatch: pytest.MonkeyPatch) -> Iterator[IngestDouble]:
    """ENV = test · ALLOWED_HOSTS(svc 호스트 포함) · SENTRY_DSN = ingest 대역 · env 위생 · 끝나면 Sentry 클라이언트 정리 →
    대역 종료(클라이언트를 먼저 닫아 마지막 flush가 대역에 닿게)."""
    for name in list(os.environ):
        if name.upper().startswith("SENTRY_"):
            monkeypatch.delenv(name)
    for name in PROXY_ENVS:
        monkeypatch.delenv(name, raising=False)
    monkeypatch.setenv("NO_PROXY", LOOPBACK)
    double = IngestDouble()
    settings.ENV = "test"
    settings.ALLOWED_HOSTS = list(ALLOWED_HOSTS)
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


# --- ss-1 발송 전 실패 -------------------------------------------------------------------------------------------


@pytest.mark.parametrize("dsn", ["", None], ids=["empty", "none"])
def test_ss_1_empty_dsn_is_command_error(
    smoke: IngestDouble, settings: SettingsWrapper, dsn: str | None
) -> None:
    """ss-1 — SENTRY_DSN이 빈 값(없음 포함)이면 비 0(CommandError · returncode 1) · 메시지는 설정 이름만 · stdout 0줄 · Sentry
    클라이언트 비활성 · 전송 대역 요청 0."""
    assert COMMAND in get_commands()
    settings.SENTRY_DSN = dsn
    error, stdout = _run_failing()
    assert error.returncode == 1
    message = str(error)
    assert "SENTRY_DSN" in message
    assert stdout == ""
    assert sentry_sdk.get_client().is_active() is False
    assert smoke.requests == 0


def test_ss_1_no_svc_host_is_command_error(smoke: IngestDouble, settings: SettingsWrapper) -> None:
    """ss-1 — ALLOWED_HOSTS에 svc 호스트(`<pod>.<ns>.svc`)가 없으면 합성 요청 전에 CommandError(메시지는 설정 이름만) · stdout
    0줄 · flush 뒤에도 ingest 대역의 오류 이벤트 0."""
    assert COMMAND in get_commands()
    settings.ALLOWED_HOSTS = ["testserver", "svc.example"]
    error, stdout = _run_failing()
    assert error.returncode == 1
    assert "ALLOWED_HOSTS" in str(error)
    assert stdout == ""
    sentry_sdk.flush(timeout=2)
    assert smoke.events() == []


@pytest.mark.parametrize("value", BAD_TIMEOUTS)
def test_ss_1_timeout_argument_rejected(smoke: IngestDouble, value: str) -> None:
    """ss-1 — `--timeout`은 0 초과 60 이하의 유한한 수만 받는다: 거부 값이면 인자 단계의 CommandError(handle 전 — Sentry 초기화
    0 · 요청 0)."""
    assert COMMAND in get_commands()
    error, stdout = _run_failing("--timeout", value)
    assert error.returncode != 0
    assert stdout == ""
    assert sentry_sdk.get_client().is_active() is False
    assert smoke.requests == 0


# --- ss-2 이벤트 하나 · 태그 · 환경 · release ------------------------------------------------------------------------


def test_ss_2_one_error_event_with_request_id_tag(smoke: IngestDouble, log_lines: LogLines) -> None:
    """ss-2 — 가짜 DSN + 전송 대역: 오류 이벤트가 정확히 하나 · 예외 형 SentrySmokeError(고정 문구 · 스모크 urlconf 모듈) ·
    tags.request_id는 X-Request-ID 꼴이고 stdout 값과 같다 · event_id = stdout 값 · environment = ENV = stdout 값 · release =
    `<pod>@<APP_GIT_SHA>` · 그 요청의 request_failed 로그 줄도 같은 request_id다(RequestIdMiddleware를 지났다)."""
    assert COMMAND in get_commands()
    stdout = _run()
    lines = stdout.splitlines()
    assert len(lines) == 1
    match = OUTPUT.fullmatch(lines[0])
    assert match is not None
    event = _only_event(smoke)
    exception = _exception_value(event)
    assert (exception.get("type"), exception.get("value"), exception.get("module")) == (
        SMOKE_ERROR,
        SMOKE_MESSAGE,
        SMOKE_URLCONF,
    )
    tags = event.get("tags", {})
    request_id = tags.get("request_id")
    assert isinstance(request_id, str) and REQUEST_ID.fullmatch(request_id) is not None
    assert request_id == match["request_id"]
    assert event.get("event_id") == match["event_id"]
    assert event.get("environment") == "test" == match["environment"]
    assert event.get("release") == RELEASE
    assert smoke.problems == []
    failed = [record for record in log_lines() if record.get("event") == "request_failed"]
    assert [record.get("request_id") for record in failed] == [request_id]


def test_ss_2_no_event_is_failure(smoke: IngestDouble, monkeypatch: pytest.MonkeyPatch) -> None:
    """ss-2 짝 — 오류 이벤트가 전송 계층에 닿지 않으면(before_send 정리가 예외 → SDK가 버린다) 비 0 · stdout 0줄."""
    assert COMMAND in get_commands()

    def broken(event: dict[str, Any]) -> dict[str, Any]:
        raise RuntimeError("smoke scrub failure")

    monkeypatch.setattr(observability, "_scrub_event", broken)
    error, stdout = _run_failing()
    assert error.returncode == 1
    assert stdout == ""
    assert smoke.events() == []


def test_ss_2_missing_request_id_tag_is_failure(smoke: IngestDouble, monkeypatch: pytest.MonkeyPatch) -> None:
    """ss-2 짝 — 이벤트는 갔지만 tags.request_id가 보낸 값과 다르면(정리 뒤 태그를 뗀다) 비 0 · stdout 0줄."""
    assert COMMAND in get_commands()
    original = observability._scrub_event

    def untagged(event: dict[str, Any]) -> dict[str, Any]:
        scrubbed = original(event)
        tags = scrubbed.get("tags")
        if isinstance(tags, dict):
            tags.pop("request_id", None)
        return scrubbed

    monkeypatch.setattr(observability, "_scrub_event", untagged)
    error, stdout = _run_failing()
    assert error.returncode == 1
    assert "request_id" in str(error)
    assert stdout == ""


# --- ss-3 handler500 경로 ---------------------------------------------------------------------------------------


def test_ss_3_handler500_problem_and_django_mechanism(smoke: IngestDouble, monkeypatch: pytest.MonkeyPatch) -> None:
    """ss-3 — 응답은 스모크 urlconf의 handler500이 만든 500 problem+json `internal_error`이고, 이벤트는 Django 예외 경로
    (got_request_exception)로 포착됐다: mechanism type django · handled false(`capture_exception` 직접 호출이면 generic · true)."""
    assert COMMAND in get_commands()
    module = _smoke_module()
    original = _handler(module.handler500)
    responses: list[HttpResponse] = []

    def spy(request: HttpRequest) -> HttpResponse:
        response = original(request)
        responses.append(response)
        return response

    monkeypatch.setattr(module, "handler500", spy)
    _run()
    assert len(responses) == 1
    assert_problem(responses[0], 500, "internal_error")
    mechanism = _exception_value(_only_event(smoke)).get("mechanism", {})
    assert (mechanism.get("type"), mechanism.get("handled")) == ("django", False)


def test_ss_3_non_500_response_is_failure(smoke: IngestDouble, monkeypatch: pytest.MonkeyPatch) -> None:
    """ss-3 짝 — 합성 요청의 응답이 500이 아니면(handler500을 200 응답으로 바꾼다) 비 0 · stdout 0줄."""
    assert COMMAND in get_commands()
    module = _smoke_module()

    def not_500(request: HttpRequest) -> HttpResponse:
        return HttpResponse(b"", status=200)

    monkeypatch.setattr(module, "handler500", not_500)
    error, stdout = _run_failing()
    assert error.returncode == 1
    assert "500" in str(error)
    assert stdout == ""


# --- ss-4 이벤트 request 정리 ------------------------------------------------------------------------------------


def test_ss_4_event_request_is_scrubbed(smoke: IngestDouble) -> None:
    """ss-4 — 이벤트 request는 허용 키(url · method · headers · env)만 · 헤더는 Host 하나(보낸 X-Request-ID는 허용 목록 밖이라
    지워진다 — 검증된 값은 태그가 싣는다) · Host와 url 호스트 = ALLOWED_HOSTS의 첫 svc 호스트 · url에 `?` 없음 · env는
    SERVER_NAME · SERVER_PORT만 · query_string · cookies · data · user 없음 · 프레임 vars 없음."""
    assert COMMAND in get_commands()
    _run()
    event = _only_event(smoke)
    request = event.get("request")
    assert isinstance(request, dict)
    assert sorted(set(request) - {"url", "method", "headers", "env"}) == []
    headers = request.get("headers", {})
    header_names = {str(name).lower() for name in headers}
    assert header_names == {"host"}
    assert header_names <= SENTRY_HEADER_ALLOWLIST
    assert [value for name, value in headers.items() if str(name).lower() == "host"] == [SVC_HOST]
    assert request.get("method") == "GET"
    assert request.get("url") == f"http://{SVC_HOST}{SMOKE_PATH}"
    assert set(request.get("env", {})) <= {"SERVER_NAME", "SERVER_PORT"}
    assert "user" not in event
    frames = _frames(event)
    assert frames
    assert [frame.get("function") for frame in frames if "vars" in frame] == []


# --- ss-5 격리 -----------------------------------------------------------------------------------------------


@pytest.mark.parametrize("status", [200, 403], ids=["delivered", "dropped"])
def test_ss_5_settings_and_urlconf_restored(smoke: IngestDouble, status: int) -> None:
    """ss-5 — 명령 뒤(성공 · 실패 둘 다) ROOT_URLCONF · MIDDLEWARE가 원래 값이고, 스레드 urlconf도 스모크 urlconf에 남지 않는다
    (명령 뒤 기본 urlconf로 스모크 경로를 해석하면 404) · 시험 설정의 운영 urlconf에는 스모크 경로가 없다."""
    assert COMMAND in get_commands()
    before = (django_settings.ROOT_URLCONF, list(django_settings.MIDDLEWARE))
    with pytest.raises(Resolver404):
        resolve(SMOKE_PATH)
    smoke.status = status
    if status == 200:
        _run()
    else:
        _run_failing()
    after = (django_settings.ROOT_URLCONF, list(django_settings.MIDDLEWARE))
    assert after == before
    with pytest.raises(Resolver404):
        resolve(SMOKE_PATH)


def test_ss_5_smoke_urlconf_outside_command_is_404(smoke: IngestDouble, settings: SettingsWrapper) -> None:
    """ss-5 — 스모크 urlconf가 명령 밖에서 라우팅되면 그 경로는 404 problem+json `not_found`이고 Sentry 이벤트 0이다(계약 밖 고의
    500 경로 없음 — T073 D28). 짝: 같은 요청을 명령의 활성 구간(active()) 안에서 보내면 500 · 이벤트 1(공허하지 않음)."""
    assert COMMAND in get_commands()
    module = _smoke_module()
    settings.ROOT_URLCONF = SMOKE_URLCONF
    settings.MIDDLEWARE = [REQUEST_ID_MIDDLEWARE]
    assert configure_sentry() is True
    environ = dict(RequestFactory().get(SMOKE_PATH, HTTP_HOST=SVC_HOST).environ)
    outside = call_wsgi(dict(environ))
    sentry_sdk.flush(timeout=2)
    outside_events = len(smoke.events())
    with module.active():
        inside = call_wsgi(dict(environ))
    sentry_sdk.flush(timeout=2)
    assert (outside.status, outside_events) == (404, 0)
    assert outside.headers.get("content-type", "").startswith("application/problem+json")
    assert problem_type("not_found").encode() in outside.body
    assert (inside.status, len(smoke.events())) == (500, 1)


# --- ss-6 stdout 한 줄 · 전달 실패 ---------------------------------------------------------------------------------


def test_ss_6_stdout_is_one_line_without_dsn_or_host(smoke: IngestDouble) -> None:
    """ss-6 — 성공이면 stdout은 정확히 한 줄 `sentry_smoke: event_id=<32 hex> request_id=<id> environment=<ENV>`이고 DSN · 그 공개
    키 자리 · ingest 호스트 · 포트 · 합성 요청 Host(svc 호스트)가 없다."""
    assert COMMAND in get_commands()
    stdout = _run()
    assert stdout.endswith("\n")
    lines = stdout.splitlines()
    assert len(lines) == 1
    assert OUTPUT.fullmatch(lines[0]) is not None
    assert _leaks(stdout, _dsn_needles(smoke.dsn, smoke.port)) == []


def test_ss_6_dropped_event_is_failure(smoke: IngestDouble) -> None:
    """ss-6 — ingest가 비 2xx(403)로 답하면 전송 계층이 이벤트를 버린 것이다 → 비 0(returncode 1) · stdout 0줄 · 메시지에 사유
    `status_403` · event_id · request_id가 있고 DSN · 호스트 · 포트는 없다."""
    assert COMMAND in get_commands()
    smoke.status = 403
    error, stdout = _run_failing()
    message = str(error)
    assert error.returncode == 1
    assert stdout == ""
    assert "status_403" in message
    assert re.search(r"event_id=[0-9a-f]{32} request_id=[A-Za-z0-9._:-]{1,128}", message) is not None
    assert _leaks(message, _dsn_needles(smoke.dsn, smoke.port)) == []


def test_ss_6_connect_failure_leaves_no_ingest_values_in_logs(
    smoke: IngestDouble, settings: SettingsWrapper, log_lines: LogLines
) -> None:
    """ss-6 — 연결 단계 실패(ingest에 연결이 서지 않는다)면 비 0(returncode 1) · stdout 0줄 · 메시지에 사유 `network`가 있고 DSN ·
    호스트 · 포트가 없다. 같은 프로세스의 구조 로그(configure_logging의 JSON 줄 — 운영에서는 같은 stdout)에도 urllib3 줄이 없고
    ingest 호스트 · 포트 · 프로젝트 경로가 없다(계약 ⑥ — urllib3의 연결 재시도 WARNING이 `HTTPConnection(host=…, port=…)` ·
    `/api/<project>/envelope/`를 싣는다. sentry-sdk 자신의 로그는 debug=False라 _DebugFilter가 버린다). 명령 뒤에도 urllib3 로거
    트리는 모든 수준에서 꺼져 있고(SDK 배경 스레드의 남은 재시도 · 종료 때 재전송이 명령 뒤에 올 수 있다 — 명령 뒤에 생기는
    urllib3.* 로거 포함) Sentry 클라이언트는 닫혀 있다(종료 때 AtexitIntegration의 close가 할 일이 없다 — transport None).

    짝(공허하지 않음): urllib3 로거를 새 프로세스처럼 기본(NOTSET)으로 되돌린 뒤 명령 전에는 urllib3 표식 줄이 sink에 닿는다 ·
    명령은 합성 요청을 지났다(request_failed 한 줄)."""
    assert COMMAND in get_commands()
    for logger in _urllib3_loggers():
        logger.setLevel(logging.NOTSET)
    assert _probe_urllib3(log_lines, URLLIB3_POOL, URLLIB3_CONNECTION) == [URLLIB3_POOL, URLLIB3_CONNECTION]
    port = closed_port()
    dsn = Secret(f"http://{DSN_KEY}@{CONNECT_FAIL_HOST}:{port}/{CONNECT_FAIL_PROJECT}")
    settings.SENTRY_DSN = dsn
    needles = {
        "dsn": dsn,
        "dsn-key": Secret(f"{DSN_KEY}@"),
        "ingest-host": Secret(CONNECT_FAIL_HOST),
        "ingest-port": Secret(f":{port}"),
        "ingest-port-repr": Secret(f"port={port}"),
        "project-path": Secret(f"/api/{CONNECT_FAIL_PROJECT}/"),
    }
    seen = len(log_lines.raw)
    error, stdout = _run_failing()
    records = log_lines()
    logged = log_lines.raw[seen:]
    message = str(error)
    assert error.returncode == 1
    assert stdout == ""
    assert "network" in message
    assert _leaks(message, needles) == []
    assert [record.get("event") for record in records if record.get("event") == "request_failed"] == ["request_failed"]
    assert [record.get("logger") for record in records if str(record.get("logger", "")).startswith(URLLIB3)] == []
    assert _leaks(logged, needles) == []
    assert _probe_urllib3(log_lines, URLLIB3_POOL, URLLIB3_CONNECTION, URLLIB3_LATER) == []
    assert sentry_sdk.get_client().transport is None


def test_ss_6_flush_timeout_is_failure(smoke: IngestDouble, settings: SettingsWrapper) -> None:
    """ss-6 — ingest가 응답하지 않으면(연결만 받고 답하지 않는 소켓) `--timeout` 안에 전송이 끝나지 않는다 → 비 0(returncode 1) ·
    stdout 0줄 · 메시지에 시간 초과 · DSN · 호스트 · 포트 없음."""
    assert COMMAND in get_commands()
    with blackhole() as port:
        settings.SENTRY_DSN = dsn_for(port)
        error, stdout = _run_failing("--timeout", SHORT_TIMEOUT)
    message = str(error)
    assert error.returncode == 1
    assert stdout == ""
    assert "시간 초과" in message
    assert _leaks(message, _dsn_needles(dsn_for(port), port)) == []
