# 04. 디자인 시스템

> 시안 원본(Design 캔버스): https://claude.ai/artifact/SgJXiFXQmPNQThXuFq7CqY
> 홈 · 루틴 등록 · 꿀템 · 커뮤니티 · 컬러 가이드 5개 아트보드. 아래 값은 그 시안에서 뽑아 정리한 것이다.

## 원칙

1. **한 화면이 한눈에.** 모든 화면은 두 층이다.
   - 위: 연한 배경(`bg`) 위에 제목·요약·필터.
   - 아래: 위 모서리만 둥근 흰 시트(`surface`) 하나에 목록을 구분선으로 나열.
2. **카드를 따로 띄우지 않는다.** 그림자 있는 카드 여러 장 대신 시트 안의 행(row)과 구분선. 묶음을 나눌 때는 8px 두께의 `bg` 색 띠를 쓴다.
3. **색의 역할을 섞지 않는다.** 누르는 것은 블루, 꾸미고 강조하는 것은 라벤더. 카테고리·공간별 색 배지 금지.
4. **경고색은 밀린 일에만**, 그것도 점 하나·짧은 텍스트 정도로 절제한다.
5. Material 기본 느낌 지우기: 리플 색, 스위치, 체크박스, 바텀시트, 스낵바까지 토큰으로 직접 테마를 준다.

## 컬러 토큰

| 토큰 | 값 | 용도 |
|---|---|---|
| `primary` | `#2D5BD7` | 버튼, 선택 상태, 진행 바, 활성 탭, 링크 |
| `primaryPressed` | `#2249B0` | 눌림 |
| `lavender` | `#8E7CE0` | 그래픽·일러스트 포인트 (텍스트로 쓰지 않음, 대비 부족) |
| `lavenderMid` | `#C9BEF3` | 일러스트 면, 완료 모션 거품 (2026-12-16 추가. 텍스트·테두리·UI 상태 표시에는 쓰지 않음) |
| `lavenderSoft` | `#EFEBFC` | 배지·D-day 원·강조 배경 |
| `lavenderTrack` | `#E5E0FA` | 진행 바 트랙 |
| `lavenderBorder` | `#D6CDF5` | 보조 버튼(아웃라인 칩) 테두리 |
| `lavenderText` | `#5B47B8` | 라벤더 배경 위 텍스트, 연속 달성 같은 강조 텍스트 |
| `bg` | `#F6F7FC` | 화면 배경(푸른 기운의 흰색), 묶음 구분 띠 |
| `surface` | `#FFFFFF` | 시트, 입력창 |
| `surfaceMuted` | `#ECEEF6` | 칩, 검색창, 세그먼트 트랙, 행 구분선 |
| `border` | `#E3E6F0` | 시트 윗선, 탭바 윗선 |
| `textPrimary` | `#1B2033` | 본문·제목, 선택된 필터 칩 배경(S05 템플릿 칩은 `primary`) |
| `textSecondary` | `#5B6275` | 보조 텍스트(날짜, 메타 정보) |
| `textTertiary` | `#8A90A2` | 완료된 항목, 비활성 (본문 크기에선 쓰지 않음) |
| `outline` | `#D5DAE6` | 체크 원 기본 테두리, 스테퍼 버튼 테두리 |
| `danger` | `#A3243B` | 밀린 일 표시에만 |

**시안에서 고칠 점:** 시안의 회색들(`#5E6B68`, `#6B7673`, `#7D8885`, `#C8D3D0`, `#DDE3E1`, `#3D4946`)은 이전 틸 시안에서 남은 **초록 기운 회색**이다. 위 표의 블루그레이 값(`textSecondary`, `textTertiary`, `outline`)으로 바꿔서 구현한다.

대비: `primary`/흰색 약 5.9:1, `textSecondary`/흰색 약 6:1로 본문 가능. `lavender`는 흰 배경 텍스트로 쓰지 않는다.

### 라벤더 사용 원칙 (2026-12-16)

> 예시 아트보드: https://claude.ai/artifact/V43Giqgd4Xb3eCGfDbhfW6 ("라벤더 사용 예시", "비교 · 홈 모두 완료", "비교 · 루틴 없는 빈 화면")

블루는 누르는 것, 라벤더는 기억에 남는 순간. 라벤더를 연한 틴트로 화면 곳곳에 흩뿌리지 않고 아래 순간에 몰아서 쓴다.

| 쓰는 곳 | 쓰는 토큰 |
|---|---|
| 완료 모션의 거품 | `lavender`, `lavenderMid` |
| "오늘 할 일을 다 했어요" 일러스트, 루틴 없는 빈 화면 일러스트 | `lavenderSoft`(면), `lavenderMid`(면), `lavender`(포인트), `lavenderText`(선) |
| 온보딩 첫 화면, 앱 아이콘의 거품 | `lavenderMid`, `lavenderSoft` |
| D-day 배지 | `lavenderSoft` 배경 + `lavenderText` 글자 |

- 블루와 라벤더는 색상이 가까워서(약 225° / 250°) 색만으로는 잘 구분되지 않는다(적록색약에게는 더 그렇다). 역할은 **모양과 밝기**로 나눈다: 누르는 것은 채운 면·굵은 글씨, 꾸미는 것은 연한 면·일러스트.
- 일러스트는 장식이므로 스크린리더에서 숨긴다(`ExcludeSemantics`).
- 앱 아이콘은 **블루 바탕 + 흰 집 선 + 라벤더 거품(A안)으로 확정**(2026-12-16). 원본은 `docs/assets/app-icon.svg`.
  - iOS: `ios/Runner/Assets.xcassets/AppIcon.appiconset/`에 원본에서 뽑은 PNG(모서리는 시스템이 둥글림, 투명 없음).
  - Android 8+: 적응형 아이콘(`mipmap-anydpi-v26/ic_launcher.xml`). 배경 `primary` 색, 전경·테마 아이콘(Android 13 단색)은 `drawable/`의 벡터. 원본 좌표를 0.62배로 줄여 마스크(원·둥근 사각)에 잘리지 않게 한다.
  - Android 7 이하: `mipmap-*/ic_launcher.png`(둥근 사각 PNG).
  - 아이콘을 바꿀 때는 원본 SVG를 고치고 위 파일을 모두 다시 뽑는다.

## 타이포그래피 (Noto Sans KR)

| 토큰 | 크기 / 굵기 | 쓰임 |
|---|---|---|
| `display` | 22 / 800, 자간 -0.5 | 화면 제목 ("오늘 할 일 3개 남았어요") |
| `title` | 17 / 700 | 상단 바 제목 |
| `section` | 15 / 700 | 시트 안 묶음 제목 ("오늘", "다가오는 일") |
| `body` | 15 / 500 | 행 제목, 입력값 |
| `bodyRegular` | 14 / 400, 행간 1.55 | 본문 글 |
| `label` | 13 / 500 | 칩, 세그먼트, 보조 버튼, 제휴 고지 문구 |
| `caption` | 12 / 400 | 메타 정보 ("주방 · 2주마다") |
| `micro` | 11 / 500~700 | 탭 라벨, D-day 배지 |

## 간격 · 모서리 · 크기

- 화면 좌우 여백 20. 위 영역 내부 간격 14~16. 행 상하 패딩 12.
- 모서리: 시트 24(위쪽만), 썸네일·입력창·판매처 버튼 12, 주 버튼 16, 칩·세그먼트·아웃라인 버튼은 완전 둥글게(999).
- 터치 영역 최소 44. 아이콘 버튼 44×44, FAB 56, 주 버튼 높이 54, 입력창 46, 탭바 76.
- 그림자는 FAB에만(`0 6 16 rgba(45,91,215,0.3)`). 시트는 그림자 대신 윗선 1px `border`.

## 공통 컴포넌트

| 컴포넌트 | 설명 |
|---|---|
| `ScreenScaffold` | 위 영역(헤더 슬롯) + 흰 시트(본문 슬롯) + 하단 탭바. 모든 탭 화면의 뼈대. 화면이 낮으면(높이 480 미만, 글자가 크면 최대 1.5배까지 기준도 커짐: 가로·분할 화면) 위 영역도 함께 스크롤. 방향은 고정하지 않는다(폴더블) |
| `AppTabBar` | 홈 · 루틴 · 꿀템 · 커뮤니티 · 마이. 활성은 `primary` + 굵게, 비활성은 `textSecondary`. 선 아이콘(stroke 2) |
| `AppFilterChip` | 선택 시 `textPrimary` 배경 + 흰 글자, 미선택 `surfaceMuted`. 가로 스크롤 |
| `SegmentedControl` | `surfaceMuted` 트랙 안에 흰 알약. 선택 글자 `primary` 굵게 |
| `RoutineRow` | 체크 원(26) + 제목/메타 + 오른쪽 보조 정보(시간, "할 때 됐어요", D-day). 스와이프로 미루기·건너뛰기 |
| `CheckCircle` | 기본: `outline` 2px 테두리. 밀린 일: `danger` 테두리. 완료: `primary` 채움 + 흰 체크, 제목 취소선 + `textTertiary`. 완료로 바뀔 때 `CompletionBurst` 재생 |
| `CompletionBurst` | 완료 모션. 0ms 테두리 원 → 100ms 0.88배로 눌림 + 가벼운 햅틱 → 220ms `primary` 채움·체크 + 거품 6개(지름 7~11, `lavender`·`lavenderMid` 번갈아)가 반지름 약 30까지 퍼짐 → 480ms 거품이 흐려지며 사라지고 제목 취소선. **총 0.5초를 넘기지 않는다**(홈 체크마다 나옴). 기기 '동작 줄이기'가 켜져 있으면 거품 없이 채움만 |
| `EmptyIllustration` | 빈 화면·모두 완료 일러스트. 높이 140~160, 라벤더 단계만 사용(블루 금지), 아래에 `section`/`bodyRegular` 안내 문구 |
| `DdayBadge` | 26 원형, `lavenderSoft` 배경, `lavenderText` 11/700 "D-3" (누르는 것이 아니므로 블루를 쓰지 않는다) |
| `SectionHeader` | `section` 제목 + 오른쪽 `caption` 개수/링크 |
| `SettingRow` | 왼쪽 라벨, 오른쪽 값(`primary` 500) + ›. 행 사이 구분선 |
| `ProgressSummary` | 8px 진행 바(`lavenderTrack` 트랙, `primary` 채움) + "5개 중 2개 완료" / "12일 연속 달성 중"(`lavenderText`) |
| `PrimaryButton` | 높이 54, 모서리 16, `primary` 배경 |
| `OutlinePillButton` | `lavenderBorder` 테두리, `primary` 12/700 글자 ("필터 보기", "+ 루틴으로 추가") |
| `StoreButtons` | 쿠팡 · 네이버 · 오늘의집 3열, 높이 40, 모서리 12, `outline` 테두리. **위**에 제휴 고지 문구(확정 표현, 02-features 참고) |
| `Fab` | 56 원형 `primary`, + 아이콘. 커뮤니티는 "글쓰기" 확장형 |
| `SearchField` | 44 높이 알약형 `surfaceMuted` |
| `showDateWheelSheet` / `showTimeWheelSheet` | 바텀시트 + Cupertino 휠 + 상단 "완료". 날짜는 최소·최대 지정, 시간은 10분 단위. 완료 없이 닫으면 값 유지 |
| `showOptionSheet` | 바텀시트 목록에서 하나 고름. 현재 선택은 `primary` 글자 + 체크 |
| `AppStepper` | 32 원형 −/+ 버튼과 가운데 값 ("2주마다") |

## Flutter 구현 가이드

```
lib/theme/
  app_colors.dart      # 위 컬러 토큰 (const Color)
  app_typography.dart  # TextStyle 토큰
  app_spacing.dart     # 여백·모서리·크기 상수
  app_theme.dart       # ThemeData: ColorScheme을 토큰으로 직접 구성, 컴포넌트 테마 지정
lib/widgets/           # 위 공통 컴포넌트
lib/features/gallery/  # 컴포넌트 갤러리 화면 (개발용)
```

- `ColorScheme.fromSeed`로 자동 생성하지 말고, `primary`, `surface`, `onSurface` 등을 토큰 값으로 직접 넣는다.
- 색을 위젯에 하드코딩하지 않는다. 필요하면 `ThemeExtension`으로 라벤더·danger 같은 커스텀 토큰을 노출한다. 지금은 `AppColors` 상수로 충분하며 `lavenderMid`도 여기에 둔다.
- `CompletionBurst`는 `MediaQuery.disableAnimationsOf(context)`가 참이면 거품을 그리지 않는다. 햅틱은 `HapticFeedback.lightImpact()`.
- 폰트는 Noto Sans KR 가변 폰트(`assets/fonts/NotoSansKR/NotoSansKR.ttf`)를 에셋으로 번들한다(오프라인·첫 실행 깜빡임 방지).
- 가변 폰트는 `fontWeight`만으로 굵기가 바뀌지 않는다. `AppTypography`는 `fontVariations(wght)`를 함께 지정하고, 굵기를 바꿀 때는 `.weight()` 확장을 쓴다.
- Material의 `FilterChip`·`Stepper`와 이름이 겹쳐서 우리 위젯은 `AppFilterChip`·`AppStepper`로 짓는다.
