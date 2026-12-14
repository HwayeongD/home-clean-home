# 06. 아키텍처 · 프로젝트 구조

> 작성일: 2026-12-14 · 사용자 확정
> 방침: **사용자는 Flutter 입문자(강의로 기본만 학습).** MVP는 구조를 최대한 단순하게 만들고, 필요해질 때 조금씩 발전시킨다.
> 새 패키지·계층·추상화를 추가하기 전에 "지금 꼭 필요한가"를 먼저 묻는다. 필요하면 이 문서의 '나중에 발전시킬 것'으로 옮긴다.

## 1. 기본 정보

| 항목 | 값 |
|---|---|
| 패키지 ID | `com.ddtt.homecleanhome` (iOS Bundle ID, Android applicationId 동일) |
| 앱 표시 이름 | HOME CLEAN HOME |
| 플랫폼 | iOS · Android, Flutter stable 3.50.1 (CI와 같은 버전). 최소 지원: iOS 15, Android 7.0 (API 24) |

생성 명령: `flutter create --org com.ddtt --project-name homecleanhome .`

## 2. 기술 스택 (MVP)

| 영역 | 선택 | 비고 |
|---|---|---|
| 상태관리 | `flutter_riverpod` (코드 생성 없이 기본 Provider만) | `riverpod_annotation`·`riverpod_generator`는 쓰지 않음 |
| 라우팅 | `go_router` | 하단 탭 + 알림 탭 → 루틴 상세 이동 |
| 로컬 DB | `drift` (SQLite) | 코드 생성 필요: `dart run build_runner build`. drift가 만든 데이터 클래스를 그대로 모델로 사용 |
| 로컬 알림 | `flutter_local_notifications` + `timezone` | 서버 없이 기기에서 예약 |
| 백엔드 | Supabase (로그인 + 백업) | 개발 순서상 마지막에 붙임 |
| 로그인 | `kakao_flutter_sdk_user`, `sign_in_with_apple`, `google_sign_in` | Supabase `signInWithIdToken`으로 연결 |
| 외부 링크 | `url_launcher` | 바로 구매 |
| 사진 | `image_picker` | 루틴 메모 사진, 기기에만 저장 |
| 린트 | `flutter_lints` (기본) | |

**MVP에서 쓰지 않는 것**: freezed, json_serializable, Repository 인터페이스 분리, FCM 서버 푸시, 분석 도구, RevenueCat.

## 3. 핵심 원칙 (이것만은 지킨다)

1. **로컬 우선.** 화면은 로컬 DB만 읽고 쓴다. 서버는 로그인한 사람의 백업용. 그래서 비회원 체험과 오프라인이 자연스럽게 된다.
2. **다음 예정일 계산은 따로 한 파일**(`schedule.dart`)에 Flutter 없이 순수 Dart로 두고, 테스트로 지킨다. 이 앱에서 틀리면 안 되는 핵심 로직.
3. **기능별 폴더.** 화면과 그 화면의 로직을 같은 폴더에 둔다.

## 4. 흐름

```
화면(Widget)  ──ref.watch──▶  Provider  ──▶  Repository 클래스 ──▶ drift DB
```

- Repository는 기능마다 클래스 하나(예: `RoutineRepository`). 인터페이스·데이터소스 분리 없이 drift를 직접 부른다.
- 목록은 drift의 `watch()` Stream을 `StreamProvider`로 화면에 연결 → DB가 바뀌면 화면이 자동 갱신.
- 화면에서 DB를 직접 부르지 않는다. 이것 하나만 지키면 나중에 구조를 키우기 쉽다.

## 5. 폴더 구조

폴더 구조·파일 위치·허용 패키지는 `docs/guides/codebase.md`가 기준이다.

## 6. 데이터 (drift 테이블)

모든 테이블 공통: `id`(UUID 문자열, 기기에서 생성), `updatedAt`, `deletedAt`(삭제는 표시만).
→ 나중에 서버 백업·가족 공유를 붙일 때 구조를 바꾸지 않기 위한 최소한의 준비.

| 테이블 | 컬럼 |
|---|---|
| `spaces` | id, name, icon, sortOrder |
| `routines` | id, spaceId, name, category(`cleaning`/`supply`/`plant`/`etc`), ruleType(`daily`/`weekly`/`everyNDays`/`everyNWeeks`/`everyNMonths`), ruleInterval, ruleWeekdays, startDate, fixedSchedule(bool), notifyEnabled, notifyTime, notifyAdvanceDays, memo, photoPath, purchaseUrl |
| `routine_tasks` | id, routineId, scheduledDate(원래 예정일), dueDate(미루면 바뀌는 날짜), status(`pending`/`done`/`skipped`), doneOn, createdAt |
| `settings` | key, value (방해금지 시간, 집 형태, 온보딩 완료 여부 등) |

- MVP는 집이 하나뿐이라 `homes` 테이블은 만들지 않는다(가족 공유 때 추가).
- 템플릿은 DB가 아니라 Dart 상수 목록(`presets.dart`)으로 둔다.
- 루틴마다 `pending` 태스크는 **항상 1개**다. 루틴을 만들면 시작일로 첫 태스크를 만들고, 완료·건너뛰기로 닫으면 다음 태스크를 만든다. 밀려도 태스크가 쌓이지 않는다.
- 다음 예정일(`nextDueDate`) = 열린 태스크의 `dueDate`. `routines`에 따로 저장하지 않는다.
- 시작일·주기·고정 일정을 바꾸면 열린 태스크의 `scheduledDate`·`dueDate`를 마지막으로 만든 닫힌 태스크 기준으로 다시 계산한다(없으면 시작일). 그 밖의 수정은 태스크를 건드리지 않는다.

## 7. 다음 예정일 계산 규칙 (`schedule.dart`)

열린 태스크를 닫을 때 그 태스크의 `scheduledDate`와 `doneOn`으로 다음 태스크의 날짜를 계산한다.

- **첫 태스크**: 시작일.
- **기본(완료 기준)**: `doneOn` + 주기. 지난 날짜로 완료하면 그 날짜 기준.
- **고정 일정**(설정에서 켤 때): 시작일부터 주기 간격 날짜 중, `scheduledDate`와 `doneOn` 중 늦은 날 이후 첫 날짜. 일찍 끝내도 그 태스크가 끝난 것이다.
- **매주 N요일**: `scheduledDate`와 `doneOn` 중 늦은 날 다음 날부터 가장 가까운 지정 요일.
- **N개월마다**: 말일 보정(1월 31일 + 1개월 = 2월 28일).
- **내일로 미루기**: 열린 태스크의 `dueDate`만 바꾼다. `dueDate`와 오늘 중 늦은 날 +1일(밀린 일도 내일이 됨).
- **건너뛰기**: 태스크를 `skipped`로 닫고 완료처럼 다음 태스크를 만들되 완료율엔 넣지 않음. 기준은 오늘이 아니라 **건너뛴 회차의 예정일**(`doneOn` 대신 `scheduledDate`로 계산). 많이 밀린 일을 건너뛰면 다음 예정일이 아직 지난 날짜일 수 있음.
- **할 때 된 일**: 예정일 < 오늘 → "N일 지났어요". 재알림 없음.

구현 전에 위 규칙마다 테스트를 먼저 쓴다.

## 8. 알림 (단순 버전)

- 루틴을 저장·완료·삭제하거나 앱을 열 때 → **알림을 전부 지우고 다시 예약**한다. 증분 갱신은 하지 않는다.
- iOS는 예약 알림이 최대 64개 → 앞으로 14일 치, 최대 50개만 예약.
- 방해금지(기본 22:00~08:00)에 걸리면 08:00으로 옮김.
- 하루 3개 이상 요약 알림 묶기, 알림에서 바로 '완료' 버튼은 MVP 후반에 붙인다(처음엔 알림 탭 → 앱 열기만).
- 알림에 구매 링크를 넣지 않는다.

## 9. 로그인 · 백업 (MVP 마지막 단계)

- 처음엔 로그인 없이 앱 전체가 동작하게 만든다(= 비회원 체험).
- 백업은 가장 단순한 방식으로 시작: 로그인 시와 앱을 열 때 `updatedAt`이 바뀐 행을 Supabase에 올리고, 새 기기에서는 전부 내려받는다.
- Supabase 테이블은 로컬과 같은 구조 + `userId` 컬럼, RLS로 본인 행만 접근.

## 10. 구현 순서

1. `flutter create`, 폴더 뼈대, 테마 토큰, 공통 위젯, 갤러리 화면
2. 화면 UI를 더미 데이터로: S03 홈 → S05 등록 → S06 상세 → S04 목록 → S01 온보딩 → S13/S14
3. `schedule.dart` + 테스트
4. drift DB 연결 → 실제로 루틴 추가·완료가 되는 앱 (**여기까지면 혼자 써볼 수 있는 앱**)
5. 로컬 알림
6. 온보딩 한국 집 프리셋
7. 로그인(카카오·애플·구글) + 백업
8. 출시 준비: 아이콘, 스플래시, 스토어 문구, 개인정보처리방침

## 11. 계정 준비 시점

| 계정 | 비용 | 필요한 시점 |
|---|---|---|
| Apple Developer Program | 연 $99 | 실제 아이폰 배포·애플 로그인 테스트(7단계) 전. 승인에 며칠 걸릴 수 있어 6단계쯤 신청 |
| Google Play Console | 1회 $25 | 출시 준비(8단계). 신규 개인 계정은 출시 전 비공개 테스트 기간 요건이 있어 일찍 만드는 편이 좋음 |
| Kakao Developers | 무료 | 7단계 |
| Supabase | 무료 플랜 | 7단계 |

1~6단계는 계정 없이 iOS 시뮬레이터·안드로이드 에뮬레이터로 개발할 수 있다.

## 나중에 발전시킬 것 (MVP 이후)

- 코드가 커지면: Riverpod 코드 생성, freezed, feature 안에 data/domain/presentation 분리
- 동기화 고도화(dirty 플래그, 충돌 처리), 여러 기기 동시 사용
- 가족 공유(F9): `homes`·`home_members` 테이블, Supabase Realtime, FCM 푸시
- 분석·크래시 수집(리텐션 지표 측정용, 출시 직전 검토)
- 꿀템(2단계), 커뮤니티(3단계), 구독
