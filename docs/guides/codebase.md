# 코드베이스 지침

> 폴더 구조·파일 위치·허용 패키지의 기준 문서. 설계 이유는 `docs/06-architecture.md`.

## 1. 기본 값

| 항목 | 값 |
|---|---|
| 앱 ID (iOS Bundle ID / Android applicationId) | `com.ddtt.homecleanhome` |
| Dart 패키지 이름 (`pubspec.yaml`의 `name`) | `homecleanhome` |
| 생성 명령 | `flutter create --org com.ddtt --project-name homecleanhome --platforms ios,android .` |
| 저장소 루트 | Flutter 프로젝트 루트 = 저장소 루트 |

## 2. 폴더 구조

```
.
├── CLAUDE.md
├── .claude/
│   ├── agents/              # ui-dev, logic-dev, reviewer
│   └── skills/              # grilling, grill-me
├── docs/
│   ├── 01~06-*.md           # 기획·디자인·설계
│   ├── guides/              # 팀·코드베이스·컨벤션·리뷰·테스트 지침
│   └── plans/               # /grill-me 결과
├── lib/
│   ├── main.dart            # 초기화(DB, timezone, 알림) + ProviderScope + runApp
│   ├── app.dart             # MaterialApp.router + 테마
│   ├── router.dart          # go_router, 하단 탭
│   ├── theme/               # app_colors, app_typography, app_spacing, app_theme
│   ├── widgets/             # 공통 컴포넌트 (두 화면 이상에서 쓰는 것만)
│   ├── db/
│   │   └── database.dart    # drift 테이블 + DB 클래스 (+ database.g.dart 생성 파일)
│   ├── notifications.dart   # 알림 권한·예약·취소
│   └── features/
│       ├── onboarding/      # S01, presets.dart
│       ├── auth/            # S02
│       ├── home/            # S03
│       ├── routine/         # S04~S07, schedule.dart, routine_repository.dart, routine_providers.dart
│       ├── my/              # S13, S14
│       └── gallery/         # 컴포넌트 갤러리 (개발용)
├── test/                    # lib/와 같은 구조로 미러링
│   └── features/routine/schedule_test.dart
└── assets/
    ├── fonts/NotoSansKR/
    └── icons/
```

## 3. 파일을 어디에 두나

| 무엇 | 어디 |
|---|---|
| 한 화면에서만 쓰는 위젯 | 그 화면 파일 안 (private `_XxxSection`) 또는 같은 feature 폴더 |
| 두 기능 이상에서 쓰는 위젯 | `lib/widgets/` |
| 색·글자·간격 값 | `lib/theme/` 에만. 위젯에 숫자·색 하드코딩 금지 |
| 기능 하나의 DB 접근 | `features/<기능>/<기능>_repository.dart` |
| 기능 하나의 Provider | `features/<기능>/<기능>_providers.dart` |
| Flutter와 무관한 계산 | `features/<기능>/<이름>.dart` (순수 Dart, `package:flutter` import 금지) |
| 더미 데이터 | `features/<기능>/dummy_data.dart` (DB 연결 후 삭제) |

- feature 안 하위 폴더(`data/`, `domain/`, `presentation/`)는 **만들지 않는다**. 파일이 10개를 넘으면 리드와 상의해서 나눈다.
- 파일이 300줄을 넘으면 나눈다.

## 4. 의존 방향

```
*_screen.dart  →  *_providers.dart  →  *_repository.dart  →  db/database.dart
      ↓                                       ↓
  widgets/, theme/                       schedule.dart (순수 Dart)
```

- 화면은 Repository나 DB를 직접 import하지 않는다.
- `theme/`, `widgets/`는 `features/`를 import하지 않는다.
- feature끼리는 Provider를 통해서만 쓴다(다른 feature의 화면·Repository 직접 import 금지).

## 5. 허용 패키지 (MVP)

| 패키지 | 용도 | 들어오는 시점 |
|---|---|---|
| `material_ui` | Material 위젯(Flutter 3.50부터 `flutter create` 기본 포함, `package:material_ui/material_ui.dart`로 import) | 1단계 |
| `flutter_riverpod` | 상태관리 | 1단계 |
| `go_router` | 라우팅 | 1단계 |
| `intl` | 날짜 표시("12월 3일 수요일") | 2단계 |
| `drift`, `drift_flutter`, `path_provider` | 로컬 DB | 4단계 |
| `build_runner`, `drift_dev` (dev) | drift 코드 생성 | 4단계 |
| `uuid` | 기기에서 id 생성 | 4단계 |
| `flutter_local_notifications`, `timezone`, `flutter_timezone` | 로컬 알림 | 5단계 |
| `url_launcher` | 바로 구매 | 2~4단계 |
| `image_picker` | 루틴 메모 사진 | 필요 시 |
| `supabase_flutter`, `kakao_flutter_sdk_user`, `sign_in_with_apple`, `google_sign_in` | 로그인·백업 | 7단계 |
| `flutter_lints` (dev) | 린트 | 1단계 |

- 이 목록에 없는 패키지는 **사용자에게 묻고** 추가한다. 추가하면 이 표도 고친다.
- 쓰지 않는 것: `freezed`, `json_serializable`, `riverpod_generator`, `get_it`, `bloc`, `provider`, `hive`, `isar`.

## 6. 생성 파일

- drift가 만드는 `*.g.dart`는 **커밋한다**(입문자가 클론 직후 바로 실행할 수 있게).
- 테이블을 바꾸면 `dart run build_runner build --delete-conflicting-outputs` 후 함께 커밋.
