# 코드 컨벤션

> 기본은 [Effective Dart](https://dart.dev/effective-dart). 여기에는 우리 프로젝트에서 정한 것만 적는다.
> 포맷은 `dart format`이 정한다. 사람이 줄맞춤으로 다투지 않는다.

## 1. 이름 규칙

| 대상 | 규칙 | 예 |
|---|---|---|
| 파일·폴더 | snake_case | `routine_edit_screen.dart` |
| 클래스·enum·typedef | PascalCase | `RoutineEditScreen`, `RoutineCategory` |
| 변수·함수·매개변수 | camelCase | `nextDueDate`, `calculateNextDue()` |
| 상수 | camelCase (`SCREAMING_CASE` 쓰지 않음) | `const defaultDndStart = …` |
| private | 앞에 `_` | `_HeaderSection` |
| bool | `is/has/can/should`로 시작 | `isDone`, `hasPurchaseUrl` |

### 역할별 이름

| 역할 | 파일 | 클래스/이름 |
|---|---|---|
| 화면 | `xxx_screen.dart` | `XxxScreen` |
| 공통 위젯 | `routine_row.dart` | `RoutineRow` (접미사 `Widget` 붙이지 않음) |
| Repository | `routine_repository.dart` | `RoutineRepository` |
| Provider 모음 | `routine_providers.dart` | `routineRepositoryProvider`, `todayRoutinesProvider` (항상 `Provider`로 끝남) |
| 순수 계산 | `schedule.dart` | 최상위 함수 `calculateNextDue(...)` |
| 더미 데이터 | `dummy_data.dart` | `dummyRoutines` |
| drift 테이블 | `database.dart` 안 | 클래스 복수형 `Routines`, 테이블명 snake_case 복수 `routines` |
| 라우트 경로 | `router.dart` | `/home`, `/routines`, `/routines/:id`, `/routines/new` |

### 도메인 용어 (코드에서 이 영어 단어로 통일)

| 한국어 | 코드 |
|---|---|
| 루틴 | `routine` |
| 공간 | `space` |
| 태스크(루틴의 한 회차) | `routineTask` |
| 다음 예정일 | `nextDueDate` |
| 할 때 된 일 | `due` (지난 것 포함 표시는 `overdueDays`) |
| 미루기 / 건너뛰기 | `postpone` / `skip` |
| 소모품 | `supply` |
| 방해금지 시간 | `dnd` (`dndStart`, `dndEnd`) |
| 바로 구매 | `purchase` |

## 2. Dart 스타일

- import는 항상 `package:homecleanhome/...`. 상대경로(`../`) 쓰지 않는다. 순서: dart → flutter → 외부 패키지 → 우리 패키지.
- 가능한 곳은 모두 `const`.
- 타입은 공개 API(함수 반환, 클래스 필드)에 명시. 지역 변수는 `final x = …` 허용.
- `!`(null 강제)는 쓰지 않는다. 꼭 필요하면 왜 null이 아닌지 한 줄 주석.
- `print` 금지. 디버그는 `debugPrint`, 커밋 전에 지운다.
- 날짜는 `DateTime`으로 다루되, "날짜만" 의미하는 값(예정일, 완료일)은 시·분을 0으로 맞춘 로컬 날짜로 통일한다. 헬퍼는 `schedule.dart`에 둔다.

## 3. 위젯

- 위젯 하나가 화면 높이를 넘으면 private 위젯(`_XxxSection`)으로 나눈다. 메서드로 위젯을 반환(`Widget _buildHeader()`)하지 않는다.
- 색·글꼴·간격은 `Theme.of(context)`나 `lib/theme/` 상수로만. `Color(0xFF…)`, `EdgeInsets.all(13)` 같은 직접 값 금지.
- 화면 문구는 MVP 동안 **한국어로 코드에 직접** 쓴다. 톤은 CLAUDE.md 절대 규칙 5번("할 때 됐어요").
- 상태가 있는 화면은 `ConsumerWidget` / `ConsumerStatefulWidget`. `StatefulWidget`은 컨트롤러(TextEditingController 등)가 필요할 때만.

## 4. 주석

- 코드가 보여주지 못하는 **왜**만 한 줄로. 무엇을 하는지 반복하는 주석 금지.
- 알고 쓰는 지름길은 `// shortcut: <한계>, <언제 고칠지>` 형식(ponytail 규칙과 동일).
- `TODO`는 이슈 번호와 함께: `// TODO(#23): 요약 알림 묶기`.

## 5. Git

### 브랜치

`<종류>/<이슈번호>-<짧은-설명>` — 예: `feat/12-home-screen`, `fix/31-due-date-month-end`, `docs/40-update-conventions`

종류: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`

### 커밋 (영어, Conventional Commits)

```
feat(home): add today routine list with dummy data
fix(schedule): clamp month-end dates
test(schedule): cover weekly rule
docs: add team guide
chore: bump flutter_riverpod
```

- 제목 72자 이내, 명령형, 끝에 마침표 없음. scope는 feature 폴더 이름.
- 한 커밋 = 한 가지 변경. "WIP", "fix" 같은 제목 금지.

### PR

- 제목은 커밋 규칙과 같은 형식, 본문 첫 줄에 `Closes #<이슈번호>`.
- 본문: 무엇을 / 왜 / 어떻게 확인했는지(스크린샷 첨부 권장, UI PR은 필수).
- 한 PR은 이슈 하나. 300줄(생성 파일 제외)을 넘으면 쪼갤 수 있는지 먼저 본다.
- 머지 방식: **Squash merge**. 머지 후 브랜치 삭제.

## 6. 분석기 설정

`analysis_options.yaml`:

```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    - always_use_package_imports
    - prefer_const_constructors
    - prefer_final_locals
    - avoid_print
    - require_trailing_commas

analyzer:
  exclude:
    - "**/*.g.dart"
    - build/**
    - android/**
    - ios/**
  errors:
    # shortcut: material_ui·cupertino_ui 이전 전까지만 끈다. 다른 deprecation 경고도 함께 가려지므로 이전할 때 다시 켠다.
    deprecated_member_use: ignore
```

## 7. 비밀 정보 (공개 저장소)

**절대 커밋하지 않는다:**

- Supabase `service_role` 키 (앱에는 `anon` 키만 쓴다)
- `.env`, `env/*.json` (`--dart-define-from-file`용 설정 파일)
- 안드로이드 서명: `*.jks`, `*.keystore`, `android/key.properties`
- 애플 인증서·프로비저닝: `*.p12`, `*.p8`, `*.mobileprovision`
- `google-services.json`, `GoogleService-Info.plist` (쓰게 되면)

규칙:

- 키는 `env/dev.json`처럼 파일로 두고 `--dart-define-from-file=env/dev.json`으로 주입. 저장소엔 값이 빈 `env/example.json`만 올린다.
- 위 패턴은 `.gitignore`에 넣는다.
- 실수로 올렸으면 **즉시 사용자에게 알리고 키를 재발급**한다. 커밋을 지워도 공개 기록에 남는다.
