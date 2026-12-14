---
name: grilling
description: Grill the user relentlessly about a plan, decision, or idea. Use when the user wants to stress-test their thinking, or uses any 'grill' trigger phrases.
---

<!-- Based on mattpocock/skills (MIT, see LICENSE). HOME CLEAN HOME additions are marked "우리 프로젝트 규칙". -->

Interview the user relentlessly until you reach a shared understanding. Map this as a **design tree**: every decision branches into the decisions that hang off it.

Work the tree in **rounds**. The **frontier** is every decision whose prerequisites are already settled: the questions you can ask _now_ without guessing at answers you haven't heard yet. Ask the whole frontier in one round: number each question and give your recommended answer. Then wait for the user's answers before the next round.

Format a round like so:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

Word each question so "yes" accepts your recommended answer.

Each round the user answers reshapes the tree: settled decisions push the frontier outward and unblock questions that depended on them. Recompute the frontier and ask the next round. A question whose answer depends on another question still open in this round belongs to a _later_ round, not this one.

Finding _facts_ is your job, never the user's. When a frontier question needs a fact from the environment (filesystem, tools, etc.), dispatch a sub-agent with a fresh context window to find it; don't ask the user for anything you could look up yourself. The _decisions_ are the user's: put each to them and wait.

The session is done when the frontier is empty: every branch of the design tree visited, every fact looked up, nothing left silently assumed. Do not act on it until the user confirms you have reached a shared understanding.

## 우리 프로젝트 규칙 (HOME CLEAN HOME)

- 질문과 추천은 **한국어**로 쓴다. 사용자는 Flutter 입문자이므로 기술 용어는 한 줄로 풀어 쓴다.
- 한 라운드는 **질문 5개 이하**. 더 있으면 다음 라운드로 넘긴다.
- 시작 전에 `CLAUDE.md`와 관련 `docs/`를 읽는다. 문서에 이미 정해진 것은 묻지 않고 "문서 기준으로 이렇게 갑니다"라고만 말한다. 절대 규칙(CLAUDE.md 3절)과 부딪히는 추천은 하지 않는다.
- 추천은 MVP를 단순하게 유지하는 쪽으로 한다.
- 사용자가 합의를 확인하면:
  1. 결정을 `docs/plans/YYYY-MM-DD-<주제>.md`에 저장한다. 구성: 배경 / 결정 사항(질문-답 요약) / 하지 않기로 한 것 / 열린 질문.
  2. 결정 때문에 바뀌는 `docs/` 문서가 있으면 함께 고친다.
  3. `docs/guides/team.md` 4절 양식으로 **이슈 분할안**을 보여준다(역할 라벨, 수정 범위, 의존 관계, 병렬 가능 여부). 사용자가 확인하면 `gh issue create`로 이슈를 만든다.
- 이 스킬로 코드를 쓰지 않는다. 구현은 이슈 단위로 `/ponytail-task-to-pr`에서 한다.
