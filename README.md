# MIP Security Agent for macOS

Microsoft Information Protection (MIP) SDK를 사용하여 macOS에서 문서 보안을 관리하는 트레이 애플리케이션입니다.

## 주요 기능

- **트레이 애플리케이션**: macOS 메뉴바에 상주하며 빠른 접근 제공
- **파일 보호**: 선택한 파일에 MIP 레이블 및 암호화 적용
- **레이블 확인**: 파일의 현재 보호 레이블 조회
- **정책 동기화**: Microsoft Purview에서 정의된 레이블 정책 자동 동기화

## 개발 환경 요구사항

### 필수 사항
- **macOS**: 11.0 (Big Sur) 이상
- **Xcode**: 13.0 이상
- **MIP SDK**: macOS용 MIP SDK 1.8 이상 (Apple Silicon 지원)
- **Azure 등록**: Azure AD에 애플리케이션 등록 필요

### Azure 설정

1. **Azure Portal에서 앱 등록**
   - https://portal.azure.com 접속
   - Azure Active Directory → 앱 등록 → 새 등록
   - 지원되는 계정 유형 선택
   - 리디렉션 URI: `msal{CLIENT_ID}://auth` (선택사항)

2. **API 권한 설정**
   - Azure Rights Management Services 권한 추가
   - 필요한 권한:
     - `Content.DelegatedReader`
     - `Content.DelegatedWriter`
     - `Content.SuperUser` (관리자용)

3. **Client ID 및 Tenant ID 확보**
   - 앱 등록 후 개요 페이지에서 확인
   - `Config.swift` 파일에 입력

### IPIA 계약

프로덕션 배포 전 Microsoft와 IPIA(Information Protection Integration Agreement) 체결 필요:
- 이메일: IPIA@microsoft.com
- 개발 및 테스트 단계에서는 필요하지 않음

## 프로젝트 구조

```
MIPSecurityAgent/
├── Sources/
│   ├── AppDelegate.swift          # 메인 애플리케이션 로직
│   └── Config.swift                # Azure 설정
├── Bridge/
│   ├── MIPBridge.h                 # Objective-C 헤더
│   ├── MIPBridge.mm                # Objective-C++ 구현 (MIP SDK 통합)
│   └── MIPBridge.swift             # Swift 래퍼
├── Resources/                      # 리소스 파일
├── SDK/                            # MIP SDK 라이브러리 (별도 다운로드)
├── Info.plist                      # 앱 메타데이터
└── MIPSecurityAgent-Bridging-Header.h
```

## 설치 및 빌드

### 1. MIP SDK 다운로드

```bash
# Microsoft에서 MIP SDK for macOS 다운로드
# https://aka.ms/mipsdkbinaries

# SDK 파일을 MIPSecurityAgent/SDK/ 디렉토리에 복사
cp -r /path/to/mip_sdk/* MIPSecurityAgent/SDK/
```

### 2. Azure 설정 구성

`MIPSecurityAgent/Config.swift` 파일을 편집:

```swift
static let clientId = "your-azure-client-id"
static let tenantId = "your-azure-tenant-id"
```

### 3. Xcode 프로젝트 생성

```bash
# Xcode에서 새 macOS App 프로젝트 생성
# - Product Name: MIPSecurityAgent
# - Interface: SwiftUI 또는 AppKit
# - Language: Swift
# - Bundle Identifier: com.yourcompany.mipsecurityagent

# 생성된 프로젝트에 소스 파일 추가:
# - Sources/ 폴더의 모든 .swift 파일
# - Bridge/ 폴더의 모든 파일
# - Info.plist
```

### 4. 프로젝트 설정

**Build Settings:**
- Deployment Target: macOS 11.0
- Swift Language Version: Swift 5
- Objective-C Bridging Header: `MIPSecurityAgent/MIPSecurityAgent-Bridging-Header.h`

**Build Phases:**
- Link Binary With Libraries:
  - `libmip_file_sdk.dylib` (MIP SDK)
  - `libmip_upe_sdk.dylib` (MIP SDK)
  - `Foundation.framework`
  - `AppKit.framework`

**Library Search Paths:**
- `$(PROJECT_DIR)/MIPSecurityAgent/SDK/lib`

**Header Search Paths:**
- `$(PROJECT_DIR)/MIPSecurityAgent/SDK/include`

### 5. 빌드 및 실행

```bash
# Xcode에서 빌드 (Cmd+B)
# 실행 (Cmd+R)
```

## 사용 방법

### 애플리케이션 시작

1. 애플리케이션 실행 시 메뉴바에 자물쇠 아이콘 표시
2. 아이콘 클릭하여 메뉴 접근

### 파일 보호 적용

1. 메뉴에서 "파일 보호 적용" 선택
2. 보호할 파일 선택
3. 적용할 레이블 선택 (일반/기밀/극비)
4. 보호 적용 완료 확인

### 레이블 확인

1. 메뉴에서 "레이블 확인" 선택
2. 확인할 파일 선택
3. 현재 레이블 정보 표시

## MIP SDK 통합 구조

### Objective-C++ 브리지 (MIPBridge.mm)

MIP SDK는 C++로 작성되어 있어 Swift에서 직접 사용할 수 없습니다. Objective-C++를 브리지로 사용:

```
Swift (AppDelegate.swift)
    ↓
Swift Wrapper (MIPBridge.swift)
    ↓
Objective-C++ Bridge (MIPBridge.mm)
    ↓
MIP SDK (C++)
```

### 주요 SDK 컴포넌트

1. **File SDK**: 파일에 레이블 및 보호 적용
2. **Policy SDK**: 조직의 레이블 정책 조회
3. **Protection SDK**: 암호화/복호화 처리

### 인증 흐름

1. MSAL (Microsoft Authentication Library) 사용
2. OAuth2 토큰 획득
3. MIP SDK에 토큰 전달
4. Azure Rights Management 서비스 인증

## 개발 로드맵

- [x] 기본 트레이 애플리케이션 UI
- [x] Objective-C++ 브리지 구조
- [ ] 실제 MIP SDK 통합
- [ ] MSAL 인증 구현
- [ ] 파일 모니터링 기능
- [ ] 자동 레이블 적용
- [ ] 설정 UI
- [ ] 로깅 및 진단

## 알려진 제한사항

### macOS 특정 제한
- 일부 Office 자동 보호 기능은 Windows에 비해 제한적
- 비 Microsoft 파일 형식 지원 제한 가능

### SDK 버전
- MIP SDK 1.8 이상 권장 (Apple Silicon 네이티브 지원)
- 이전 버전은 Rosetta 2 필요

## 문제 해결

### SDK 초기화 실패
- Azure Client ID/Tenant ID 확인
- 네트워크 연결 확인
- SDK 라이브러리 경로 확인

### 파일 보호 실패
- 파일 권한 확인
- 지원되는 파일 형식인지 확인
- 충분한 디스크 공간 확인

## 라이선스

이 프로젝트는 MIP SDK 사용을 위한 IPIA 계약이 필요합니다.

## 참고 자료

- [MIP SDK 문서](https://docs.microsoft.com/en-us/information-protection/develop/)
- [Azure AD 앱 등록](https://docs.microsoft.com/en-us/azure/active-directory/develop/quickstart-register-app)
- [MSAL for macOS](https://github.com/AzureAD/microsoft-authentication-library-for-objc)

## 지원

문제 발생 시:
1. GitHub Issues에 보고
2. IPIA@microsoft.com으로 문의 (프로덕션 배포 관련)
