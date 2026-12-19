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

## 코드리뷰 검토 및 직접 머지

- 사용자가 “코드리뷰 검토”를 요청하면 이 저장소의 열린 PR을 확인합니다. PR 생성이나 단순 상태 조회만으로는 머지하지 않습니다.
- 리뷰 본문, 일반 댓글, 인라인 댓글과 대댓글을 모두 읽고 최신 변경과 대조합니다. 실제 결함, 오탐, 후속 개선을 구분하고 판단 근거와 처리 결과를 해당 PR에 중복 없이 남깁니다.
- 수정이 필요하면 수정·검증 후 해당 브랜치에 push하고 머지하지 않습니다. 새 커밋에 대한 재리뷰를 기다립니다.
- **이슈가 없으면 사용자 확인을 기다리지 않고 직접 머지합니다.** 최신 변경에 대한 리뷰가 완료되고 차단 이슈와 충돌이 없으며 필수 승인과 필수 CI가 모두 통과한 Ready PR만 대상입니다. 검사가 생략되거나 대기 중이면 통과로 간주하지 않습니다. 필수 CI가 없다면 저장소의 검증 절차를 실행하고, 검증할 수 없으면 보류합니다.
- 머지 직전에 새 리뷰·댓글, 대상 브랜치와 최신 커밋을 다시 확인하고 검토한 head SHA를 고정해 머지합니다. 변경이 있으면 다시 검토합니다. 저장소 보호 규칙, 별도 배포 승인 조건 및 사용자의 명시적인 대기 요청을 우회하지 않습니다.
- 의존 PR은 선행 PR부터 처리합니다. 후속 PR이 닫히지 않도록 대상 브랜치와 자동 삭제 설정을 확인하고, 대상 변경 후에는 새 기준으로 리뷰와 검증을 다시 확인합니다. 안전한 순서를 보장할 수 없으면 보류합니다.
- 완료 후 PR별 머지 결과, 보류 사유, 의미 있는 후속 개선을 보고합니다.
