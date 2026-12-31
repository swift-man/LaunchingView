# Changelog

이 문서는 LaunchingView의 릴리즈 변경 사항을 기록합니다.

## Unreleased

- 아직 릴리즈되지 않은 변경 사항은 여기에 기록합니다.

## 0.9.5 - 2026-12-31

### Fixed

- iOS에서 공지, 선택 업데이트, 조회 실패 alert가 뜰 때 앱이 띄워 둔 시트가 닫혀 작성하던 내용이 사라지던 문제를 고쳤습니다. alert를 본 화면 위의 별도 창에 표시합니다.

### Changed

- LaunchingService 요구 버전을 0.9.4 이상으로 올렸습니다. 시작할 때의 Remote Config 조회가 7초 안에 끝나지 않으면 현재 활성값 또는 기본값으로 판단하므로, 응답이 느린 네트워크에서 시작 화면이 오래 유지되지 않습니다.

## 0.9.4 - 2026-12-25

### Fixed

- 한 번 닫은 공지 alert를 서버가 같은 공지를 주는 동안 다시 표시하지 않습니다. 앱이 active 상태가 될 때마다 다시 표시되어, 하나뿐인 버튼이 링크를 여는 공지에서는 공지 기간이 끝날 때까지 본 화면을 쓸 수 없었습니다.
- 한 번 닫은 선택 업데이트 alert도 같은 안내가 이어지는 동안 다시 표시하지 않습니다. 미룬 안내가 앱이 active 상태가 될 때마다 다시 표시되었고, alert가 뜰 때 앱이 띄워 둔 시트가 닫혀 작성하던 내용이 사라질 수 있었습니다.

## 0.9.3 - 2026-12-19

### Changed

- 강제 업데이트와 차단 공지를 서로 다른 아이콘으로 구분하고, 화면 읽기 도구가 제목을 헤더로 인식하도록 했습니다.
- 업데이트 안내와 버튼에 한국어·영어 기본 문구를 제공합니다. 서버의 제목이나 본문이 비어 있으면 해당 항목에 앱에서 지정한 기본 문구를 사용합니다.
- README에 기능별 Firebase Remote Config 필수 키를 정리하고, README와 DocC에 앱에서 기본 문구를 설정하는 예제를 추가했습니다.

### Fixed

- 글자 크기를 키우거나 긴 공지를 받을 때 차단 화면을 스크롤해 본문 끝과 버튼까지 접근할 수 있도록 했습니다.
- 앱 표시 이름이 비어 있어도 공지의 기본 제목이 표시되도록 했습니다.

## 0.9.2 - 2026-07-08

### Added

- `VERSION.txt`를 추가해 LaunchingView의 릴리즈 버전을 파일로 추적하도록 했습니다.
- `CHANGELOG.md`를 추가해 릴리즈별 변경 사항을 기록하도록 했습니다.

### Changed

- `GeneratingDocumentationSite`가 DocC bundle version 기본값을 `VERSION.txt`에서 읽도록 변경했습니다.
- `.reviewbot.yml`이 `CHANGELOG.md`와 `VERSION.txt`를 리뷰 대상에 포함하도록 갱신했습니다.

### Fixed

- DocC symbol graph 생성 전에 기존 `LaunchingView` symbol graph를 제거해 오래된 산출물이 재사용될 수 있는 위험을 줄였습니다.
- `dump-symbol-graph` 실행에 timeout과 process group 종료 처리를 추가해 문서 생성이 무한 대기하거나 하위 프로세스를 남기지 않도록 했습니다.
- `dump-symbol-graph` timeout 발생 시 불완전한 DocC 산출물을 만들지 않도록 즉시 실패 처리합니다.
- 스크립트 실행 위치, DocC catalog 존재 여부, timeout 값 검증을 추가해 실패 원인을 명확하게 만들었습니다.
- `HOSTING_BASE_PATH=/` 환경에서 정적 리소스 경로가 `//`로 변환될 수 있는 edge case를 정리했습니다.

## 0.9.1 - 2026-05-17

### Added

- 강제 업데이트와 종료형 공지를 앱 종료 대신 차단 화면으로 표시하는 `BlockingLaunchView` 흐름을 추가했습니다.
- fetch 취소, fetch error dismiss 후 재조회, optional update action, notice dismiss URL open 흐름을 Swift Testing 테스트로 보강했습니다.
- README에 LaunchingView의 목적, 동작 방식, 주요 컴포넌트, 설정 포인트를 한글로 보강했습니다.

### Changed

- `LaunchingService` 의존성을 `0.9.2`로 업데이트했습니다.
- The Composable Architecture를 `1.25.5`로 업데이트했습니다.
- Swift tools를 `6.1`로 올렸습니다.
- 최소 지원 플랫폼을 iOS 16.0, macOS 13.0으로 상향했습니다.
- `ViewStore` 기반 관찰을 제거하고 `@ObservableState`, `@Presents`, `Perception` 기반 Store 관찰로 전환했습니다.
- DocC 배포 워크플로가 `swift-man/docs` 저장소의 `main` 브랜치에 `LaunchingView/` 경로로 배포하도록 정리했습니다.

### Fixed

- fetch 실패 alert를 표시하기 전에 optional update alert와 notice alert 상태를 정리해 여러 alert binding이 동시에 활성화될 수 있는 문제를 방지했습니다.
- fetch 작업 취소 시 사용자에게 fetch error alert가 표시되지 않도록 취소 경로를 별도로 처리했습니다.
- SwiftUI view 재생성 중 Store 상태가 유실되지 않도록 Store 소유권을 안정화했습니다.

## 0.9.0 - 2026-05-17

### Changed

- Launching reducer의 부수 효과를 TCA dependency 기반으로 분리했습니다.
- URL open 동작을 `@Dependency(\.openURL)`로 주입하도록 정리했습니다.
- `LaunchingService` 테스트 의존성을 안전하게 격리했습니다.
- XCTest 기반 테스트를 Swift Testing 기반으로 전환했습니다.
