"""sentry_smoke 관리 명령(T100 · US7 AC3 「의도적 예외」) — 운영 urlconf에 경로를 두지 않고 Sentry로 의도적 예외 하나를 보낸다.

계약(정본 — 규칙을 여기 되풀이하지 않는다): contracts/pod-template.md 「django-common 공개 API」의 sentry_smoke 문단 ·
contracts/identity-admin-api.md §관측 Sentry 줄(T100 보정 2026-12-17). 설계 근거: design/t073-design.md D28 인계 · T100 브리프 §3.4.

`python manage.py sentry_smoke [--timeout <초>]`: configure_sentry()(web의 wsgi.py와 같은 호출 — 전송 이음매 없음) → 스모크 전용
urlconf(django_common._sentry_smoke)와 MIDDLEWARE = RequestIdMiddleware 하나로 잠시 바꾼 설정에서 새 WSGIHandler에 합성 GET 하나 →
뷰의 SentrySmokeError → Django 예외 경로(handler500) → DjangoIntegration → before_send(태그 request_id) → sentry_sdk.flush → stdout
한 줄. 명령은 INSTALLED_APPS의 django_common에서 발견된다.

구현 메모(계약 문단이 말하지 않는 것):
- 전달 판정은 전송 계층에서 본다. 클라이언트의 transport 인스턴스에서 공개 메서드 둘을 명령 동안만 인스턴스 속성으로 가린다 —
  capture_envelope(오류 이벤트가 든 envelope를 기록하고 원래 메서드로 넘긴다)와 on_dropped_event(HttpTransport가 envelope를 버릴
  때마다 부르는 갈고리 — 연결 실패 · 비 2xx · 대기열 넘침 · 자기 속도 제한). 끝나면 인스턴스 속성을 지워 클래스 메서드로 되돌린다.
  SDK는 그대로 운영 경로(실제 HttpTransport · 배경 워커)로 보낸다.
- flush 시간 초과: sentry_sdk.flush는 결과를 돌려주지 않는다. flush(<timeout>) 뒤에 확인 flush(0.1 s)를 한 번 더 하고, 그
  callback(남은 건수)이 불리면(BackgroundWorker는 첫 0.1 s 안에 대기열이 비지 않을 때만 부른다) 아직 보내는 중 = 시간 초과로 본다.
  sentry-sdk 자신의 로그(「flush timed out」 · 「Unexpected status code」 등 — 로거 sentry_sdk.errors)는 debug=False면 그 로거에 붙은
  _DebugFilter가 모두 버린다.
- 출력 위생(계약 ⑥)의 구현: 끄는 방법은 로거 수준이다(_SILENT = CRITICAL + 1 — urllib3와 지금 있는 urllib3.* 로거 모두 · 뒤에
  생기는 자식은 NOTSET이라 urllib3의 수준을 물려받는다 · 레코드를 만들지도 않으므로 처리기 구성과 무관하다). 되돌리지 않는 까닭의
  실측: BackgroundWorker.kill은 종료 표식을 대기열 끝에 넣을 뿐이라 앞선 작업이 그대로 돌고, 그 가운데 강제 client report 작업은
  capture_envelope → submit으로 워커 스레드를 새로 띄워 보낸다. 닫기는 close(timeout=0)이다 — flush 단계를 건너뛰어 새 client
  report를 넣지 않고, transport가 None이 되어 종료 때 AtexitIntegration의 close(shutdown_timeout flush · stderr 대기 안내)가 할 일이
  없다.
- 합성 요청은 gunicorn과 같은 WSGIHandler.__call__ 경로다(Sentry가 이 메서드를 감싸 요청 정보를 이벤트에 싣는다 · request_started ·
  request_finished 신호 포함). django.test.Client는 그 층을 거치지 않는다. 설정 덮기는 django.test.utils.override_settings다 —
  끝날 때 setting_changed 수신자가 URL 캐시와 스레드 urlconf를 비운다.
- 명령이 쓰는 stdout 줄은 성공 줄 하나다. 합성 요청의 구조 로그(request_started · request_failed · django.request ERROR)는
  configure_logging이 같은 stdout에 JSON 줄로 따로 쓴다 — 결과는 `sentry_smoke:` 접두로 찾는다. 실패는 출력 줄 없이 CommandError다.
"""

from __future__ import annotations

import argparse
import io
import logging
import math
import re
import threading
import uuid
from collections.abc import Iterator
from contextlib import contextmanager
from typing import TYPE_CHECKING, Any

from django.conf import settings
from django.core.management.base import BaseCommand, CommandError, CommandParser

from django_common import _sentry_smoke
from django_common.observability import configure_sentry

if TYPE_CHECKING:
    from sentry_sdk.envelope import Envelope
    from sentry_sdk.transport import Transport

SMOKE_URLCONF = "django_common._sentry_smoke"
SMOKE_MIDDLEWARE = ("django_common.observability.RequestIdMiddleware",)
DEFAULT_TIMEOUT_S = 10.0
MAX_TIMEOUT_S = 60.0
_PROBE_TIMEOUT_S = 0.1
_EVENT_ID = re.compile(r"[0-9a-f]{32}")  # fullmatch
# sentry-sdk의 버림 사유 이름(network · status_403 · full_queue · self_rate_limits …)만 싣는다 — 다른 꼴은 unknown.
_DROP_REASON = re.compile(r"[a-z0-9_]{1,40}")  # fullmatch
# <pod>.<ns>.svc — 소문자 LDH 라벨 둘 + svc(합성 요청의 Host · environ에 그대로 들어가므로 꼴을 닫는다).
_SVC_HOST = re.compile(r"[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.svc")  # fullmatch
_URLLIB3 = "urllib3"
_SILENT = logging.CRITICAL + 1  # 어떤 레코드 수준도 닿지 않는다 — 이 수준의 로거는 아무것도 내지 않는다


def _timeout(text: str) -> float:
    """--timeout 값 — 0 초과 MAX_TIMEOUT_S 이하의 유한한 수(초)."""
    try:
        value = float(text)
    except ValueError:
        raise argparse.ArgumentTypeError("초 단위의 수여야 한다") from None
    if not math.isfinite(value) or not 0 < value <= MAX_TIMEOUT_S:
        raise argparse.ArgumentTypeError(f"0 초과 {MAX_TIMEOUT_S:g} 이하의 유한한 수여야 한다")
    return value


def _svc_host() -> str:
    """ALLOWED_HOSTS의 첫 svc 호스트(`<pod>.<ns>.svc`) — 없으면 설정 이름만 실은 CommandError."""
    hosts = getattr(settings, "ALLOWED_HOSTS", None) or ()
    for host in hosts:
        if isinstance(host, str) and _SVC_HOST.fullmatch(host) is not None:
            return host
    raise CommandError("sentry_smoke: ALLOWED_HOSTS에 svc 호스트(<pod>.<ns>.svc)가 없다")


class _Receipt:
    """전송 계층에서 본 것 — 오류 이벤트(envelope의 event 항목) · 버림 사유. 워커 스레드와 나눠 쓰므로 잠근다."""

    def __init__(self) -> None:
        self._lock = threading.Lock()
        self._events: list[dict[str, Any]] = []
        self._dropped: set[str] = set()

    def saw(self, envelope: Envelope) -> None:
        event = envelope.get_event()
        if event is not None:
            with self._lock:
                self._events.append(event)

    def dropped(self, reason: object) -> None:
        name = reason if isinstance(reason, str) and _DROP_REASON.fullmatch(reason) is not None else "unknown"
        with self._lock:
            self._dropped.add(name)

    def snapshot(self) -> tuple[list[dict[str, Any]], list[str]]:
        with self._lock:
            return list(self._events), sorted(self._dropped)


@contextmanager
def _observed(transport: Transport, receipt: _Receipt) -> Iterator[None]:
    """transport의 capture_envelope · on_dropped_event를 블록 동안만 인스턴스 속성으로 가린다(나가면 지운다)."""
    original = transport.capture_envelope

    def capture_envelope(envelope: Envelope) -> None:
        receipt.saw(envelope)
        original(envelope)

    shadows = vars(transport)
    shadows["capture_envelope"] = capture_envelope
    shadows["on_dropped_event"] = receipt.dropped
    try:
        yield
    finally:
        shadows.pop("capture_envelope", None)
        shadows.pop("on_dropped_event", None)


def _send(host: str, request_id: str) -> tuple[int, str | None]:
    """스모크 urlconf · RequestIdMiddleware 하나로 잠시 바꾼 설정에서 합성 GET 하나를 새 WSGIHandler로 처리한다 —
    (상태 코드, 응답 X-Request-ID)."""
    from django.core.handlers.wsgi import WSGIHandler
    from django.test.utils import override_settings

    environ: dict[str, Any] = {
        "REQUEST_METHOD": "GET",
        "SCRIPT_NAME": "",
        "PATH_INFO": f"/{_sentry_smoke.SMOKE_PATH}",
        "QUERY_STRING": "",
        "SERVER_NAME": host,
        "SERVER_PORT": "80",
        "SERVER_PROTOCOL": "HTTP/1.1",
        "HTTP_HOST": host,
        "HTTP_X_REQUEST_ID": request_id,
        "wsgi.version": (1, 0),
        "wsgi.url_scheme": "http",
        "wsgi.input": io.BytesIO(b""),
        "wsgi.errors": io.StringIO(),
        "wsgi.multithread": False,
        "wsgi.multiprocess": False,
        "wsgi.run_once": True,
    }
    started: list[tuple[str, list[tuple[str, str]]]] = []

    def start_response(status: str, headers: list[tuple[str, str]], exc_info: Any = None) -> Any:
        started.append((status, headers))
        return lambda data: None

    with override_settings(ROOT_URLCONF=SMOKE_URLCONF, MIDDLEWARE=list(SMOKE_MIDDLEWARE)), _sentry_smoke.active():
        handler = WSGIHandler()
        response = handler(environ, start_response)
        try:
            for _chunk in response:
                pass
        finally:
            close = getattr(response, "close", None)
            if callable(close):
                close()
    if not started:
        raise CommandError("sentry_smoke: 합성 요청이 응답을 시작하지 않았다")
    status_line, headers = started[-1]
    echoed = next((value for name, value in headers if name.lower() == "x-request-id"), None)
    return int(status_line.split(" ", 1)[0]), echoed


def _pending_after_flush(timeout: float) -> bool:
    """sentry_sdk.flush(timeout) 뒤 확인 flush에서 아직 보내는 envelope가 있는가(있으면 시간 초과)."""
    import sentry_sdk

    sentry_sdk.flush(timeout=timeout)
    pending: list[int] = []
    sentry_sdk.flush(timeout=_PROBE_TIMEOUT_S, callback=lambda count, _limit: pending.append(count))
    return bool(pending)


def _silence_urllib3() -> None:
    """이 프로세스의 urllib3 로거 트리(urllib3 · 지금 있는 urllib3.*)를 모든 수준에서 끈다 — 되돌리지 않는다(계약 ⑥). 뒤에 생기는
    urllib3.* 로거는 수준이 NOTSET이라 urllib3의 수준을 물려받는다."""
    logging.getLogger(_URLLIB3).setLevel(_SILENT)
    for name, item in list(logging.Logger.manager.loggerDict.items()):
        if isinstance(item, logging.Logger) and name.startswith(f"{_URLLIB3}."):
            item.setLevel(_SILENT)


def _close_client() -> None:
    """Sentry 클라이언트를 flush 없이 닫는다(timeout=0 — 새 client report를 넣지 않는다 · transport None → 종료 때 atexit 재전송 없음)."""
    import sentry_sdk

    sentry_sdk.get_client().close(timeout=0)


def _smoke(timeout: float) -> str:
    """합성 요청 → flush → 전송 계층 판정 — 성공 줄을 돌려주고, 아니면 CommandError(계약 ②–⑤)."""
    host = _svc_host()

    import sentry_sdk

    transport = sentry_sdk.get_client().transport
    if transport is None:
        raise CommandError("sentry_smoke: Sentry 클라이언트에 전송 계층이 없다")
    request_id = f"sentry-smoke-{uuid.uuid4().hex}"
    receipt = _Receipt()
    with _observed(transport, receipt):
        status, echoed = _send(host, request_id)
        pending = _pending_after_flush(timeout)
    events, dropped = receipt.snapshot()
    if status != 500:
        raise CommandError(f"sentry_smoke: 합성 요청의 응답이 500이 아니다({status}) — 의도한 예외 경로를 지나지 않았다")
    if len(events) != 1:
        raise CommandError(f"sentry_smoke: 오류 이벤트가 전송 계층에 정확히 하나 닿지 않았다({len(events)}건)")
    event_id = events[0].get("event_id")
    if not isinstance(event_id, str) or _EVENT_ID.fullmatch(event_id) is None:
        raise CommandError("sentry_smoke: 이벤트의 event_id가 32자리 소문자 hex가 아니다")
    ids = f"event_id={event_id} request_id={request_id}"
    tags = events[0].get("tags")
    tag = tags.get("request_id") if isinstance(tags, dict) else None
    if echoed != request_id or tag != request_id:
        raise CommandError(f"sentry_smoke: 이벤트 태그 request_id · 응답 X-Request-ID가 보낸 값과 다르다 — {ids}")
    if dropped:
        raise CommandError(f"sentry_smoke: 전송 계층이 이벤트를 버렸다({' · '.join(dropped)}) — {ids}")
    if pending:
        raise CommandError(f"sentry_smoke: {timeout:g} s 안에 전송이 끝나지 않았다(flush 시간 초과) — {ids}")
    return f"sentry_smoke: {ids} environment={settings.ENV}"


class Command(BaseCommand):
    help = (
        "US7 AC3 스모크 — 스모크 전용 urlconf로 합성 요청 하나를 흘려 의도적 예외(SentrySmokeError)를 Sentry로 보낸다. "
        "SENTRY_DSN이 비면 실패 · 성공하면 stdout 한 줄 sentry_smoke: event_id=… request_id=… environment=…"
    )

    def add_arguments(self, parser: CommandParser) -> None:
        parser.add_argument(
            "--timeout",
            type=_timeout,
            default=DEFAULT_TIMEOUT_S,
            metavar="SECONDS",
            help=f"Sentry 전송을 기다리는 시간(초 · 0 초과 {MAX_TIMEOUT_S:g} 이하 · 기본 {DEFAULT_TIMEOUT_S:g}).",
        )

    def handle(self, *args: Any, **options: Any) -> None:
        timeout: float = options["timeout"]
        if not configure_sentry():
            raise CommandError("sentry_smoke: SENTRY_DSN이 비어 있다(빈 값 = Sentry 끔) — 보낼 곳이 없다")
        _silence_urllib3()
        try:
            line = _smoke(timeout)
        finally:
            _close_client()
        self.stdout.write(line)
