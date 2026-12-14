# 팀지침

> 사람 1명(사용자 = 리드·최종 결정·머지) + Claude 역할 4개. 여러 Claude Code 창을 동시에 띄워 병렬로 일한다.

## 1. 역할

| 역할 | 누가 | 하는 일 | 하지 않는 일 |
|---|---|---|---|
| **리드** | 사용자 + 메인 창 Claude | `/grill-me`로 계획, 이슈 분할, 담당 지정, 머지 | 큰 구현을 직접 하지 않음 |
| **UI 개발자** | `.claude/agents/ui-dev.md` | 테마, 공통 위젯, 화면(더미 데이터 → Provider 연결) | DB·알림·계산 로직 수정 |
| **로직 개발자** | `.claude/agents/logic-dev.md` | `schedule.dart`, drift DB, Repository, Provider, 알림, 로그인·백업 | 화면 레이아웃·스타일 수정 |
| **리뷰어** | `.claude/agents/reviewer.md` (+ `/ponytail-review`) | PR 읽고 문제 지적 | 코드 직접 수정, 승인·머지 |

테스트 전담은 두지 않는다. **구현자가 테스트를 쓰고, 리뷰어가 빠진 테스트를 지적한다.**

## 2. 담당 폴더 (병렬 작업 충돌 방지의 핵심)

| 폴더/파일 | 주인 |
|---|---|
| `lib/theme/`, `lib/widgets/`, `features/**/*_screen.dart`, `features/gallery/` | UI 개발자 |
| `lib/db/`, `lib/notifications.dart`, `features/**/schedule.dart`, `*_repository.dart`, `*_providers.dart`, `features/auth/` (화면 제외) | 로직 개발자 |
| `lib/main.dart`, `lib/app.dart`, `lib/router.dart`, `pubspec.yaml` | 리드 (다른 역할은 이슈에 명시된 경우만 수정) |
| `docs/` | 리드. 구현 중 결정이 바뀌면 구현자가 같은 PR에서 고쳐도 됨 |

- 주인이 아닌 파일을 고쳐야 하면 **멈추고 리드에게 알린다**(PR 설명에 적거나 이슈 코멘트).
- `pubspec.yaml`에 패키지 추가가 필요하면 `docs/guides/codebase.md` 허용 목록에 있는지 먼저 확인. 없으면 사용자에게 묻는다.

## 3. UI와 로직이 만나는 지점

- 만나는 곳은 **Provider 하나**다. 로직 개발자가 Provider 이름과 반환 타입을 이슈에 먼저 적고, UI 개발자는 그 전까지 같은 모양의 더미 데이터로 만든다.
- 예: `todayRoutinesProvider` → `StreamProvider<List<Routine>>`. UI는 `dummyRoutines`로 먼저 만들고, 연결 이슈에서 한 줄 교체.

## 4. 이슈(티켓) 양식

```
제목: [UI|Logic|Lead] <한 줄 요약>   예) [UI] S03 홈 화면 더미 데이터로 구현

## 목표
무엇이 되면 끝인지 1~3줄

## 참고 문서
docs/05-screens.md S03, docs/04-design-system.md

## 수정 범위 (이 폴더/파일만)
lib/features/home/

## 완료 조건
- [ ] 화면이 시안 구조와 같다
- [ ] flutter analyze / flutter test 통과
- [ ] (로직) 규칙별 테스트 추가

## 의존
#12 이후 / 없음
```

- 이슈 하나는 **반나절 안에 끝나는 크기**로 자른다. 크면 쪼갠다.
- 라벨: `ui`, `logic`, `lead`, `bug`, `blocked`.

## 5. 병렬 작업 규칙

1. 동시에 진행하는 이슈는 **최대 2~3개**. 입문 단계에서는 머지 순서를 관리할 수 있는 만큼만.
2. 동시에 진행하는 이슈끼리는 **수정 범위가 겹치지 않아야** 한다. 겹치면 하나를 `blocked`로 두고 순서대로.
3. 각 창은 `/ponytail-task-to-pr`이 만든 **자기 worktree·브랜치에서만** 일한다. 다른 창의 브랜치를 건드리지 않는다.
4. 다른 PR이 먼저 머지되면 자기 브랜치를 `main` 기준으로 rebase하고 테스트를 다시 돌린다.
5. 머지 순서는 리드가 정한다. 기본은 "의존되는 쪽 먼저".

### 첫 병렬 묶음 예시

| 창 | 이슈 | 역할 |
|---|---|---|
| A | 테마 토큰 + 공통 위젯 + 갤러리 | UI |
| B | `schedule.dart` + 테스트 | 로직 |

(프로젝트 생성·폴더 뼈대는 그 전에 리드가 단독으로 먼저 머지)

## 6. 계획 단계 (`/grill-me`)

- 새 기능·애매한 요구사항은 구현 전에 `/grill-me <주제>`로 시작한다.
- 끝나면 결정 사항을 `docs/plans/YYYY-MM-DD-<주제>.md`에 저장하고, 이슈 분할안을 제시한다. 사용자가 확인하면 이슈를 만든다.
- 작은 버그·문구 수정은 계획 단계 없이 바로 이슈로.

## 7. 사용자에게 묻는 때

- 문서에 없는 제품 결정(문구, 동작, 화면 배치)
- 새 패키지 추가
- 절대 규칙(CLAUDE.md 3절)과 부딪힐 때
- 담당 폴더 밖 수정이 필요할 때
