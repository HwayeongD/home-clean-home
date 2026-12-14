# HOME CLEAN HOME

집안 곳곳의 청소·소모품 교체·식물 관리 주기를 기록하고 제때 알려주는 루틴 관리 앱.
Flutter 하나로 iOS·Android를 동시에 출시한다. 앱 이름은 영문 표기 **HOME CLEAN HOME**.

이 파일은 Claude Code가 매 세션 가장 먼저 읽는 **전체지침**이다. 자세한 내용은 `docs/`에 있다.

## 0. 사용자와 일하는 법

- 사용자와는 **한국어**로 소통한다. 코드 식별자·커밋 메시지·브랜치 이름은 영어.
- 사용자는 **Flutter 입문자**다. 코드를 바꾸면 무엇을 왜 했는지 2~3줄로 설명한다. 어려운 용어는 한 번 풀어서 말한다.
- MVP는 **구조를 단순하게** 유지한다. 새 패키지·계층·추상화를 넣기 전에 꼭 필요한지 먼저 묻는다.
- 문서와 다르게 결정한 것이 생기면 해당 docs 파일을 같은 PR에서 고친다.

## 1. 문서 지도

| 파일 | 언제 읽나 |
|---|---|
| `docs/01-product-overview.md` | 제품 방향, 타깃, 출시 단계, 확정 결정 |
| `docs/02-features.md` | 기능 로직 구현할 때 (F1~F9) |
| `docs/03-differentiation.md` | 기능 우선순위나 문구 판단할 때 |
| `docs/04-design-system.md` | 색·타이포·간격·컴포넌트 (UI 작업 전 필수) |
| `docs/05-screens.md` | 화면 하나 구현할 때 (S01~S14) |
| `docs/06-architecture.md` | 기술 스택, DB, 예정일 계산, 알림, 백업 설계 |
| `docs/guides/team.md` | 역할, 담당 폴더, 티켓, 병렬 작업 규칙 |
| `docs/guides/codebase.md` | 폴더 구조, 파일 위치, 허용 패키지 |
| `docs/guides/conventions.md` | 이름 규칙, 코드 스타일, 브랜치·커밋·PR, 비밀 정보 |
| `docs/guides/review.md` | 리뷰 체크리스트와 통과 기준 |
| `docs/guides/testing.md` | 무엇을 어떻게 테스트하나 |
| `docs/plans/` | `/grill-me`로 정한 계획과 결정 기록 |

## 2. 일하는 흐름

1. **계획**: `/grill-me <주제>` 인터뷰 → 결정을 `docs/plans/YYYY-MM-DD-<주제>.md`에 저장 → GitHub 이슈로 쪼갠다.
2. **구현**: 이슈 하나 = Claude Code 창 하나 = 브랜치 하나. `/ponytail-task-to-pr #<이슈번호>`로 worktree·브랜치·코드·테스트·PR까지.
3. **리뷰**: 새 리뷰어(`/ponytail-review`)가 PR을 읽고, 구현자가 고친다. `docs/guides/review.md` 기준.
4. **머지**: 사용자만 한다. Claude는 머지하지 않는다.

자세한 규칙은 `docs/guides/team.md`.

## 3. 절대 규칙 (사용자가 확정함, 바꾸지 말 것)

1. **그린·틸 계열 색 금지.** 메인은 블루 `#2D5BD7`, 강조는 라벤더 `#8E7CE0`. 안드로이드 기본 테마처럼 보이는 색도 금지.
2. **한 화면이 한눈에.** 위 연한 배경 영역(제목·요약·필터) + 아래 흰 시트 하나(구분선 목록). 카드를 따로 띄우지 않는다. 카테고리별 색 배지 쓰지 않는다.
3. **알림에서 구매로 바로 보내지 않는다.** 소모품 루틴 상세에 '바로 구매' 버튼만 둔다.
4. **청소·소모품·식물은 '오늘 할 일' 한 목록**으로 섞어 보여준다.
5. **잔소리하지 않는 톤.** 밀린 일 알림을 반복하지 않고, 문구는 "밀렸어요" 대신 "할 때 됐어요".
6. 판매처는 쿠팡 파트너스·네이버·오늘의집 세 곳. 제휴 링크임을 고지한다.
7. Material 기본 모양이 그대로 드러나지 않게 한다. 색·모서리·컴포넌트 테마는 `docs/04-design-system.md` 토큰으로 직접 지정한다(`ColorScheme.fromSeed` 금지).
8. **공개 저장소다. 비밀 키·인증서·서명 파일은 절대 커밋하지 않는다.** (`docs/guides/conventions.md` 7절)
9. `main`에 직접 커밋·푸시하지 않는다. 항상 브랜치 → PR.

## 4. 구현 순서 (MVP)

1. 프로젝트 생성, 폴더 뼈대, 테마 토큰, 공통 위젯, 갤러리 화면
2. 화면 UI(더미 데이터): S03 홈 → S05 등록 → S06 상세 → S04 목록 → S01 온보딩 → S13/S14
3. `schedule.dart`(다음 예정일 계산) + 테스트 ← 2와 병렬 가능
4. drift DB 연결
5. 로컬 알림
6. 온보딩 한국 집 프리셋
7. 로그인(카카오·애플·구글) + 백업
8. 출시 준비

## 5. 기술 기준

- Flutter stable, Dart 3. 패키지 ID `com.ddtt.homecleanhome`, Dart 패키지 이름 `homecleanhome`.
- Riverpod(코드 생성 없이), go_router, drift, flutter_local_notifications, Supabase. 상세는 `docs/06-architecture.md`, 허용 패키지는 `docs/guides/codebase.md`.
- 폰트 Noto Sans KR(에셋 번들). 다크 모드는 MVP 이후.
- 작업을 끝내기 전에 `flutter analyze`와 `flutter test`가 통과해야 한다.
