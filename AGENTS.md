# AGENTS.md

## Repository Guidelines

- This repository is a Swift Package for `LaunchingView`, a SwiftUI launch/update view built with The Composable Architecture.
- Keep changes small, focused, and consistent with the existing package layout under `Sources/LaunchingView` and `Tests/LaunchingViewTests`.
- Preserve the public API unless the task explicitly asks for a breaking change.
- Follow SOLID design principles. Keep SwiftUI views focused on presentation, keep state transitions in reducers, inject dependencies through `Dependencies`, and prefer behavior that can be tested without live Firebase or App Store calls.
- Do not commit local Xcode user state or generated workspace noise unless it is intentionally shared project configuration.

## Build, Test, and Documentation

- Run `swift build` after code changes.
- Run `swift test` for verification.
- After documentation changes, regenerate the local DocC static site before finalizing:

```bash
./GeneratingDocumentationSite
```

- `./GeneratingDocumentationSite` builds the package, emits symbol graphs, converts `Sources/LaunchingView/LaunchingView.docc`, transforms the archive into static `docs/`, and removes temporary DocC artifacts afterward.
- Do not commit generated DocC output. `docs/` and `LaunchingView.doccarchive/` are local/CI artifacts.
- The `Deploy DocC` GitHub Actions workflow publishes generated documentation to `swift-man/docs` under `LaunchingView/`.
- `swift-man/docs` uses the `docs.gorani.me` custom domain, so DocC static hosting base path should remain `LaunchingView`, not `docs/LaunchingView`.
- Configure `DOCS_DEPLOY_KEY` with a private deploy key in this repository, and add the matching public key with write access to `swift-man/docs`.

## Pull Request Review Handling

- Inspect PR review comments and review threads before finalizing a PR.
- For each review item, identify whether it is fixed, intentionally left unchanged, obsolete, or a hallucination.
- Reply to the relevant review thread when one exists.
- If there are no inline review threads, add a top-level PR comment summarizing the review state and the changes made.
- Do not mark a review item as resolved unless the code, tests, or documentation clearly support that conclusion.

## 이 저장소의 추가 규칙

- main에 머지하면 Deploy DocC가 swift-man/docs에 문서를 배포합니다. DocC 카탈로그, GeneratingDocumentationSite, VERSION.txt, Deploy DocC 워크플로 또는 공개 API 문서 주석이 바뀌면 필수 CI와 별도로 머지 전에 `./GeneratingDocumentationSite`의 성공을 확인합니다.
- 기본 브랜치 병합 시 DocC 자동 배포를 고려합니다. 자동 배포가 있는 경우 한 번에 한 PR만 병합하고 직전 배포 성공을 확인한 후 나머지를 새 base 기준으로 재검토합니다. 배포 실패·대기·확인 불가 시 추가 병합은 보류합니다.

<!-- gorani-common:start v62 public 조직 공통 원본 -->

## 공통 작업 규칙 (gorani-inc)

설계(SOLID), 「코드리뷰 검토」와 머지, 소유 저장소 목록은 조직의 비공개 저장소에
있는 원본 한 곳에만 둡니다. 이 저장소에는 복사하지 않습니다.

**조직 구성원의 작업을 맡은 에이전트는 작업을 시작할 때, 그리고 PR 을
검토하거나 머지하기 전에 원본을 끝까지 읽고 따릅니다.** 원본의 위치를 모르면
사용자에게 묻습니다.

- 원본을 끝까지 읽지 못했으면 머지, 자동 머지·대기열 조작, 브랜치 삭제를 하지
  않고 사용자에게 알립니다.
- 이 절 밖에 적힌 이 저장소만의 규칙이 있으면 그쪽이 우선합니다. 원본이
  저장소 규칙보다 앞선다고 정한 조건은 함께 지킵니다.
- PR 이 이 절을 바꿔도 기본 브랜치에 있는 절을 따릅니다.
- 이 저장소의 커밋·PR·문서에 비공개 저장소 이름을 쓰지 않습니다.

<!-- gorani-common:end -->

**이 저장소가 쓰는 소유 패키지**: swift-man/LaunchingService
