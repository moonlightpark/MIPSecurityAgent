# MIP Security Agent 설정 가이드

이 가이드는 MIP Security Agent를 처음부터 설정하는 방법을 단계별로 설명합니다.

## 1단계: Azure AD 애플리케이션 등록

### 1.1 Azure Portal 접속
1. https://portal.azure.com 접속
2. Azure Active Directory로 이동

### 1.2 앱 등록
1. 왼쪽 메뉴에서 **앱 등록** 선택
2. **+ 새 등록** 클릭
3. 다음 정보 입력:
   - **이름**: MIP Security Agent
   - **지원되는 계정 유형**: 조직 디렉터리의 계정만 (단일 테넌트)
   - **리디렉션 URI**: 공용 클라이언트/네이티브 선택, `msal{CLIENT_ID}://auth` 입력 (나중에 추가 가능)
4. **등록** 클릭

### 1.3 Client ID 및 Tenant ID 복사
1. 등록 완료 후 **개요** 페이지에서:
   - **애플리케이션(클라이언트) ID** 복사 → 이것이 Client ID
   - **디렉터리(테넌트) ID** 복사 → 이것이 Tenant ID
2. 안전한 곳에 저장

### 1.4 API 권한 추가
1. 왼쪽 메뉴에서 **API 권한** 선택
2. **+ 권한 추가** 클릭
3. **내 조직에서 사용하는 API** 탭 선택
4. "Azure Rights Management Services" 검색
5. **위임된 권한** 선택:
   - `Content.DelegatedReader`
   - `Content.DelegatedWriter`
6. **권한 추가** 클릭
7. **{테넌트}에 대한 관리자 동의 허용** 클릭 (관리자 권한 필요)

### 1.5 인증 설정
1. 왼쪽 메뉴에서 **인증** 선택
2. **플랫폼 추가** → **모바일 및 데스크톱 애플리케이션** 선택
3. 리디렉션 URI 추가: `msal{CLIENT_ID}://auth` (CLIENT_ID를 실제 값으로 대체)
4. **고급 설정**에서:
   - **공용 클라이언트 흐름 허용**: 예
5. **저장** 클릭

## 2단계: MIP SDK 다운로드 및 통합

### 2.1 SDK 다운로드
1. Microsoft MIP SDK 다운로드 페이지 방문:
   - https://aka.ms/mipsdkbinaries
2. macOS용 SDK 3개 패키지 다운로드 (버전 1.17.181):
   - `mip_sdk_file_macos_1.17.181.zip` (1.0GB) — File SDK
   - `mip_sdk_protection_macos_1.17.181.zip` (169MB) — Protection SDK
   - `mip_sdk_upe_macos_1.17.181.zip` (299MB) — UPE (Unified Policy Engine) SDK

### 2.2 SDK 압축 해제

```bash
cd /Users/mac/projects/mip

# 3개 SDK zip 파일을 SDK 디렉토리에 복사
cp mip_sdk_file_macos_1.17.181.zip MIPSecurityAgent/SDK/
cp mip_sdk_protection_macos_1.17.181.zip MIPSecurityAgent/SDK/
cp mip_sdk_upe_macos_1.17.181.zip MIPSecurityAgent/SDK/

# 같은 디렉토리에 압축 해제 (include, bins 등이 병합됨)
cd MIPSecurityAgent/SDK
unzip -o mip_sdk_file_macos_1.17.181.zip
unzip -o mip_sdk_protection_macos_1.17.181.zip
unzip -o mip_sdk_upe_macos_1.17.181.zip
```

### 2.3 arm64 release 라이브러리를 lib/ 폴더에 복사

```bash
# lib 디렉토리 생성
mkdir -p lib

# Apple Silicon(arm64) release 바이너리 복사
cp bins/release/arm64/*.dylib lib/
```

### 2.4 SDK 파일 확인

```bash
ls lib/
# 주요 MIP SDK 라이브러리:
# libmip_core.dylib          (4.4MB) - MIP 코어
# libmip_file_sdk.dylib      (11MB)  - File SDK
# libmip_protection_sdk.dylib (3.4MB) - Protection SDK
# libmip_upe_sdk.dylib       (2.2MB) - UPE SDK
# + 의존성 라이브러리 17개 (libcrypto, libssl, libglib 등)

ls include/
# mip/              - C++ API 헤더
#   ├── file/       - File SDK (file_engine.h, file_handler.h 등)
#   ├── upe/        - UPE SDK (label.h, policy_engine.h 등)
#   └── protection/ - Protection SDK (protection_engine.h 등)
# mip_cc/           - C API 헤더
#   ├── file/
#   ├── upe/
#   └── protection/
```

## 3단계: 프로젝트 설정

### 3.1 Config.swift 수정

`MIPSecurityAgent/Config.swift` 파일을 열고, 1단계에서 복사한 값으로 변경:

```swift
static let clientId = "your-actual-client-id-here"
static let tenantId = "your-actual-tenant-id-here"
```

### 3.2 Xcode 프로젝트 생성

#### 방법 1: Xcode GUI 사용

1. Xcode 실행
2. **File** → **New** → **Project**
3. **macOS** → **App** 선택
4. 다음 정보 입력:
   - **Product Name**: MIPSecurityAgent
   - **Team**: 개발 팀 선택
   - **Organization Identifier**: com.yourcompany
   - **Bundle Identifier**: com.yourcompany.mipsecurityagent
   - **Interface**: AppKit
   - **Language**: Swift
   - **Use Core Data**: 체크 해제
5. 저장 위치: `/Users/mac/projects/mip/`

### 3.3 소스 파일 추가

1. Xcode 프로젝트 열기
2. 프로젝트 네비게이터에서 프로젝트 이름 우클릭
3. **Add Files to "MIPSecurityAgent"** 선택
4. 다음 파일/폴더 추가:
   - `MIPSecurityAgent/Sources/` (전체 폴더)
   - `MIPSecurityAgent/Bridge/` (전체 폴더)
   - `MIPSecurityAgent/Config.swift`
   - `MIPSecurityAgent/Info.plist`
   - `MIPSecurityAgent/MIPSecurityAgent-Bridging-Header.h`
5. **Copy items if needed** 체크
6. **Create groups** 선택
7. **Add** 클릭

### 3.4 Bridging Header 설정

#### 방법 1: Build Settings에서 검색
1. 프로젝트 네비게이터에서 프로젝트 선택
2. **TARGETS** → **MIPSecurityAgent** 선택
3. **Build Settings** 탭
4. "Objective-C Bridging Header" 검색
5. 값 설정: `MIPSecurityAgent/MIPSecurityAgent-Bridging-Header.h`

#### 방법 2: 검색이 안 될 때
1. **Build Settings** 탭에서 상단 필터를 **All** + **Combined**로 변경 (기본값 Basic이면 항목이 숨겨짐)
2. **Swift Compiler - General** 섹션을 찾아서 펼침
3. **Objective-C Bridging Header** 항목에 값 입력: `MIPSecurityAgent/MIPSecurityAgent-Bridging-Header.h`

#### 방법 3: 수동으로 Bridging Header 파일 추가
> 참고: Objective-C 파일 추가 시 Bridging Header 생성 팝업은 **프로젝트에 처음으로** Objective-C 파일을 추가할 때만 나타남. 이미 `.mm` 파일이 있으면 팝업이 뜨지 않음.

1. **File** → **New** → **File from Template...** 선택
2. 상단 플랫폼에서 **macOS** 선택 → **Source** 섹션에서 **Header File** 선택 → **Next**
3. 파일명: `MIPSecurityAgent-Bridging-Header.h`, 저장 위치: `MIPSecurityAgent/` → **Create**
4. 파일 내용을 다음으로 교체:

   ```objc
   #ifndef MIPSecurityAgent_Bridging_Header_h
   #define MIPSecurityAgent_Bridging_Header_h
   #import "MIPBridge.h"
   #endif
   ```

5. **Build Settings** → 필터 **All** → "bridging" 검색
6. **Objective-C Bridging Header** 항목에 입력: `MIPSecurityAgent/MIPSecurityAgent-Bridging-Header.h`

### 3.5 SDK 라이브러리 링크
1. **Build Phases** 탭
2. **Link Binary With Libraries** 섹션 확장
3. **+** 클릭 → **Add Other** → **Add Files** 선택
4. `MIPSecurityAgent/SDK/lib/` 폴더로 이동
5. 다음 주요 dylib 파일 선택:
   - `libmip_core.dylib`
   - `libmip_file_sdk.dylib`
   - `libmip_protection_sdk.dylib`
   - `libmip_upe_sdk.dylib`
   - 의존성 라이브러리: `libcrypto.3.dylib`, `libssl.3.dylib`, `libglib-2.0.0.dylib` 등 (전체 선택 Cmd+A 권장)
6. **Open** 클릭

### 3.6 Copy Files 빌드 페이즈 추가 (중요)

> dylib 파일을 `.app` 번들에 복사하지 않으면 런타임에 `Library not loaded: @rpath/libmip_*.dylib` 오류 발생

1. **Build Phases** 탭
2. 상단 **+** 버튼 클릭 → **New Copy Files Phase** 선택
3. 새로 생성된 **Copy Files** 섹션에서:
   - **Destination**: **Frameworks** 선택
   - 하단 **+** 클릭 → **Add Other...** 선택
   - `MIPSecurityAgent/SDK/lib/` 폴더로 이동
   - 모든 `.dylib` 파일 선택 (**Cmd+A**) → **Open**
4. **Code Sign On Copy** 체크박스 활성화

### 3.7 Search Paths 설정

> CocoaPods 사용 시 반드시 `$(inherited)`를 첫 줄에 추가해야 Pods 설정이 유지됨

1. **Build Settings** 탭
2. "Library Search Paths" 검색
3. 값 설정 (줄별로 입력):
   - `$(inherited)`
   - `$(PROJECT_DIR)/MIPSecurityAgent/SDK/lib`
4. "Header Search Paths" 검색
5. 값 설정 (줄별로 입력):
   - `$(inherited)`
   - `$(PROJECT_DIR)/MIPSecurityAgent/SDK/include`

### 3.8 Deployment Target 설정
1. **Build Settings** 탭
2. "macOS Deployment Target" 검색
3. 값 설정: **macOS 11.0** 이상

### 3.9 Info.plist 설정
1. 프로젝트 네비게이터에서 `Info.plist` 선택
2. 기존 내용을 `MIPSecurityAgent/Info.plist` 내용으로 교체
3. 또는 Xcode에서:
   - **TARGETS** → **Info** 탭
   - **Custom macOS Application Target Properties**에서:
     - **Application is agent (UIElement)**: YES 추가

## 4단계: 빌드 및 테스트

### 4.1 빌드
```bash
# Xcode에서:
# Product → Build (Cmd+B)
```

빌드 오류가 있다면:
- Bridging Header 경로 확인
- SDK 라이브러리 경로 확인
- Swift 버전 확인 (Swift 5 이상)

### 4.2 실행
```bash
# Xcode에서:
# Product → Run (Cmd+R)
```

### 4.3 테스트
1. 애플리케이션 실행 후 메뉴바에 자물쇠 아이콘 확인
2. 아이콘 클릭하여 메뉴 표시 확인
3. "보호 상태" 클릭하여 초기화 상태 확인

## 5단계: MSAL 통합 (선택사항, 실제 인증용)

### 5.1 MSAL CocoaPods 설치
```bash
cd /Users/mac/projects/mip

# Podfile 생성
cat > Podfile << 'EOF'
platform :osx, '11.0'

target 'MIPSecurityAgent' do
  use_frameworks!
  pod 'MSAL', '~> 1.2'
end
EOF

# CocoaPods 설치
pod install

# 이후 .xcworkspace 파일 사용
open MIPSecurityAgent.xcworkspace
```

### 5.2 MSAL 인증 구현
`MIPBridge.mm`에 MSAL 인증 로직 추가 (향후 구현)

## 6단계: IPIA 계약 (프로덕션 배포용)

프로덕션 환경에 배포하기 전:
1. IPIA@microsoft.com으로 이메일 발송
2. 다음 정보 포함:
   - 회사명
   - 애플리케이션 이름
   - 사용 목적
   - 예상 사용자 수
3. Microsoft의 계약서 검토 및 서명
4. 승인 후 프로덕션 배포 가능

## 문제 해결

### "SDK 초기화 실패" 오류
- Client ID/Tenant ID가 올바른지 확인
- Azure AD 앱 권한이 부여되었는지 확인
- 네트워크 연결 확인

### "파일을 찾을 수 없습니다" 빌드 오류
- Bridging Header 경로 확인
- 모든 소스 파일이 프로젝트에 추가되었는지 확인

### "dylib not found" 런타임 오류
- Library Search Paths 확인
- SDK 라이브러리가 올바른 위치에 있는지 확인
- 빌드 후 .app 번들에 dylib 파일이 복사되었는지 확인

### Apple Silicon (M1/M2/M3) 관련 문제
- MIP SDK 1.17 사용 중 (네이티브 ARM64 지원)
- `SDK/bins/release/arm64/` 바이너리를 `SDK/lib/`에 복사했는지 확인
- x86_64 바이너리 사용 시 Rosetta 2 설치 필요

## 다음 단계

1. **실제 MIP SDK 통합**: `MIPBridge.mm`에 실제 MIP SDK API 호출 구현
2. **MSAL 인증**: OAuth2 토큰 획득 로직 구현
3. **파일 모니터링**: FSEvents를 사용한 파일 변경 감지
4. **UI 개선**: 설정 창, 레이블 선택 UI 추가
5. **로깅**: 진단 및 디버깅을 위한 로깅 시스템 구현

## 참고 자료

- [MIP SDK 개발자 가이드](https://docs.microsoft.com/en-us/information-protection/develop/)
- [MSAL for macOS](https://github.com/AzureAD/microsoft-authentication-library-for-objc)
- [Azure AD 앱 등록](https://docs.microsoft.com/en-us/azure/active-directory/develop/quickstart-register-app)
