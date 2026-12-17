"""sentry_smoke 전용 urlconf(T100) — 관리 명령 sentry_smoke만 이 모듈을 ROOT_URLCONF로 잠시 쓴다.

계약(정본): contracts/pod-template.md 「django-common 공개 API」의 sentry_smoke 문단(T100 보정 2026-12-17). 운영 urlconf에 include하지
않는다. 뷰는 active() 안(그 명령의 합성 요청)에서만 고정 문구의 SentrySmokeError를 던지고, 밖이면 404 not_found다 — 이 모듈이
어딘가에 라우팅되더라도 계약 밖 고의 500 경로가 생기지 않는다(T073 D28).

오류 처리기 넷(400 · 403 · 404 · 500)은 RFC 9457 problem+json이다 — Django는 요청의 urlconf에서 처리기를 찾는다(규칙 django-pod.md
§Errors · 템플릿 errors.py와 같은 슬러그). detail은 두지 않는다.
"""

from __future__ import annotations

from collections.abc import Iterator
from contextlib import contextmanager
from contextvars import ContextVar
from typing import NoReturn

from django.core.exceptions import DisallowedHost
from django.http import Http404, HttpRequest, HttpResponse
from django.urls import path

from django_common.problem import problem_response

SMOKE_PATH = "sentry-smoke"
SMOKE_MESSAGE = "sentry_smoke: 의도적 예외 — US7 AC3 스모크(운영 오류가 아니다)"

_ACTIVE: ContextVar[bool] = ContextVar("django_common_sentry_smoke_active", default=False)


class SentrySmokeError(Exception):
    """sentry_smoke의 합성 요청이 일부러 던지는 예외(고정 문구 SMOKE_MESSAGE)."""


@contextmanager
def active() -> Iterator[None]:
    """이 블록 안(같은 스레드 · 문맥)의 요청에서만 스모크 뷰가 예외를 던진다."""
    token = _ACTIVE.set(True)
    try:
        yield
    finally:
        _ACTIVE.reset(token)


def raise_smoke_error(request: HttpRequest) -> NoReturn:
    """활성 구간이면 SentrySmokeError(→ Django 예외 경로 · handler500) · 아니면 Http404(→ handler404)."""
    if not _ACTIVE.get():
        raise Http404
    raise SentrySmokeError(SMOKE_MESSAGE)


def bad_request(request: HttpRequest, exception: Exception) -> HttpResponse:
    """handler400 — ALLOWED_HOSTS 밖 호스트 → 400 invalid_host · 그 밖 → 400 validation_error."""
    if isinstance(exception, DisallowedHost):
        return problem_response("invalid_host", 400)
    return problem_response("validation_error", 400)


def permission_denied(request: HttpRequest, exception: Exception) -> HttpResponse:
    """handler403 — 403 forbidden."""
    return problem_response("forbidden", 403)


def page_not_found(request: HttpRequest, exception: Exception) -> HttpResponse:
    """handler404 — 404 not_found."""
    return problem_response("not_found", 404)


def server_error(request: HttpRequest) -> HttpResponse:
    """handler500 — 500 internal_error(detail 없음)."""
    return problem_response("internal_error", 500)


urlpatterns = [path(SMOKE_PATH, raise_smoke_error)]

handler400 = bad_request
handler403 = permission_denied
handler404 = page_not_found
handler500 = server_error
