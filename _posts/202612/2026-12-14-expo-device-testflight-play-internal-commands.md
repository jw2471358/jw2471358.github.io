---
layout: post
title: "Expo 실기기 배포와 TestFlight·Play 스토어 내부 테스트 명령어 정리"
description: "Expo 앱을 실기기(휴대폰)에 바로 설치하는 명령어와 iOS TestFlight·Android Google Play 내부 테스트 업로드용 eas-cli 명령어 및 Play Console 첫 제출 주의사항 정리."
date: 2026-12-14 07:10:00 +0900
categories: [개발]
tags: [Expo, EAS, TestFlight, Google Play, React Native]
author: jw2471358
---

Expo로 만든 앱을 **내 휴대폰에 바로 설치해서 확인**하거나, **iOS TestFlight**와 **Android Google Play 내부 테스트 트랙**으로 올릴 때 자주 쓰는 `eas-cli` 명령어를 목적별로 정리했다. 결론부터 말하면 "내 폰에서만 빨리 확인"은 로컬 USB 빌드, "팀원·지인에게 링크로 배포"는 내부 배포(internal distribution) 프로필, "스토어 테스트 트랙"은 `production` 프로필 + `--auto-submit` 세 가지로 갈린다.

### 1. 목적별 선택 기준

<style>
  .table-wrapper > table thead th,
  .table-wrapper > table tbody tr td {
    white-space: normal;
    vertical-align: top;
    word-break: keep-all;
    overflow-wrap: anywhere;
  }
</style>

| 목적 | 사용 명령어 / 프로필 |
| --- | --- |
| **USB 연결로 내 폰에 바로 설치** | `npx expo run:ios --device` / `npx expo run:android --device` |
| **QR·링크로 실기기 내부 배포** | `eas build --profile preview` (`distribution: internal`) |
| **iOS TestFlight 업로드** | `eas build --platform ios --profile production --auto-submit` |
| **Android Play 내부 테스트 업로드** | `eas build --platform android --profile production --auto-submit` |

핵심 차이는 빌드가 **어디서 만들어지고, 어떤 서명으로 배포되느냐**다. `run:*`은 내 맥북에서 직접 컴파일해 USB로 꽂은 기기에 넣고, `preview`(내부 배포)는 EAS 클라우드에서 ad hoc·APK로 만들어 설치 링크를 주며, `production`은 스토어 제출용 `.ipa`/`.aab`를 만든다.

### 2. 내 휴대폰(실기기)에 바로 설치할 때

USB로 맥북에 폰을 연결해 바로 빌드하는 방식이 가장 빠르다. EAS 클라우드 빌드 횟수(무료 플랜의 월 빌드 쿼터)를 쓰지 않고, 코드를 고칠 때마다 몇 분 안에 폰에서 확인할 수 있다. 대신 Xcode(iOS)나 Android SDK·에뮬레이터 환경이 로컬에 갖춰져 있어야 하고, 프로젝트에 네이티브 폴더가 없다면 `expo prebuild`가 함께 돌아 `ios/`·`android/` 디렉터리가 생긴다.

내 폰 말고 **팀원이나 다른 기기에 링크로 공유**하려면 `eas.json`의 해당 프로필에 `"distribution": "internal"`을 넣은 `preview` 프로필을 쓴다. 이 설정을 켜면 Android는 `.aab` 대신 바로 설치 가능한 `.apk`가 나오고, iOS는 등록된 기기 UDID만 설치할 수 있는 ad hoc 프로비저닝으로 빌드된다. 그래서 아이폰은 빌드 전에 `eas device:create`로 UDID를 먼저 등록해야 한다.

```bash
# [로컬 USB 직결] 가장 빠르고 EAS 무료 빌드 횟수를 쓰지 않음
npx expo run:ios --device
npx expo run:android --device

# [EAS 내부 배포] QR 코드·링크로 폰에 바로 설치 (eas.json에 "distribution": "internal" 필요)
eas device:create                                   # iOS 최초 1회: 아이폰 UDID 등록
eas build --platform ios --profile preview          # iOS 실기기용 설치 링크 생성
eas build --platform android --profile preview      # Android 바로 설치 가능한 .apk 생성
eas build --platform all --profile preview          # 둘 다 한 번에 빌드
```

빌드가 끝나면 터미널에 설치 페이지 URL과 QR 코드가 출력된다. 이 링크는 기본적으로 **URL을 아는 사람이면 누구나** 열 수 있으므로, 외부에 공개되면 안 되는 빌드라면 Expo 프로젝트 설정에서 `Unauthenticated access to internal builds`를 끄고 Expo 계정 로그인을 요구하도록 바꾸면 된다.

> 참고로 **내부 배포(internal distribution)와 TestFlight 내부 테스트(internal testing)는 이름만 비슷하고 다른 기능**이다. 전자는 ad hoc·엔터프라이즈 서명으로 링크 설치하는 방식이고, 후자는 Apple을 거쳐 가는 정식 테스트 트랙이라 `"distribution": "store"` 빌드가 필요하다.

### 3. TestFlight(iOS) · Play 스토어 내부 테스트(Android)로 올릴 때

스토어·TestFlight 제출용은 반드시 `"distribution": "store"`인 `production` 프로필로 빌드해야 한다. iOS는 `.ipa`, Android는 `.aab`가 나오며, 이 산출물만 Apple·Google이 받아 준다. `preview`로 만든 ad hoc 빌드나 `.apk`는 TestFlight·Play 스토어에 올릴 수 없다.

```bash
# [iOS -> TestFlight] 빌드부터 업로드까지 한 번에
eas build --platform ios --profile production --auto-submit
# (또는 최신 단축 명령어: npx testflight)

# [Android -> Play 스토어 내부 테스트] 빌드부터 업로드까지 한 번에
eas build --platform android --profile production --auto-submit

# [iOS + Android 동시] 양쪽 모두 빌드 후 각각 TestFlight / Play 스토어 제출
eas build --platform all --profile production --auto-submit

# 이미 빌드가 끝나 있고 제출(업로드)만 다시 할 때
eas submit --platform ios
eas submit --platform android
```

- `--auto-submit`은 빌드가 끝나면 `eas submit`을 자동으로 이어서 실행하는 플래그다. 재빌드 없이 방금 만든 빌드만 다시 올리고 싶으면 `eas submit`만 따로 실행하면 된다.
- **iOS TestFlight**는 업로드 후 Apple 쪽 처리가 보통 **5~10분**(공식 문서 기준, 보장된 시간은 아님) 걸리고, 끝나면 메일로 알려 준다. App Store Connect의 **내부 테스트** 그룹에 본인 계정을 넣어 두면 **Beta App Review 없이** 바로 설치할 수 있다. 내부 테스트는 App Store Connect 팀원 100명까지이고, 외부 테스트(최대 10,000명)는 첫 빌드마다 Beta App Review를 통과해야 한다. 빌드는 업로드일로부터 90일 후 만료된다.
- **Android 내부 테스트**는 Play Console의 `internal` 트랙에 릴리스가 생기고, 테스터로 등록한 계정이 Play 스토어의 내부 앱 공유 링크로 설치한다. 스토어 등록정보·앱 콘텐츠 설문이 끝나지 않은 초안 상태에서는 프로덕션 승격이 막힌다.

### 4. Google Play Console은 처음에 수동으로 올려야 할까?

예전에는 Google Play API 정책 때문에 **첫 번째 `.aab` 파일을 Play Console 웹에서 수동으로 한 번 올려야** 이후 자동 업로드가 열리는 경우가 많았다. 최신 Expo 문서 기준 흐름은 다음과 같다.

1. **최초 1회 수동 설정**: Play Console에서 앱을 먼저 만들고, Google Cloud에서 **Service Account 키(JSON)** 를 발급받아 Play Console 권한을 초대한 뒤 Expo 대시보드(프로젝트 → Credentials → Android → Application identifier → Service credentials) 또는 `eas credentials --platform android`에 등록한다. `app.json`에 `android.package`도 반드시 들어 있어야 한다.
2. **첫 `.aab` 업로드**: 위 키만 연결되어 있으면 첫 제출 시에도 `eas submit --platform android`가 **내부 테스트(`internal`) 트랙에 첫 릴리스를 생성**해 준다. 다만 스토어 등록정보·앱 콘텐츠 설문이 덜 끝난 초안 상태에서는 자동 출시가 막힐 수 있으므로, `eas.json`의 submit 프로필에 `"releaseStatus": "draft"`를 넣어 초안으로만 올리고 Play Console에서 릴리스를 완성하거나, 처음 1회만 `.aab`를 콘솔에 수동 업로드하는 편이 안전하다.
3. **두 번째 버전부터**: `eas build --platform android --profile production --auto-submit` 한 줄로 내부 테스트 트랙까지 자동 업로드된다. 이후 트랙을 `internal` → `alpha`(비공개 테스트) → `beta`(공개 테스트) → `production`으로 올리는 것은 `eas.json`의 `track` 값이나 Play Console에서 정하면 된다.

정리하면 **첫 제출만 조금 손이 가고(앱 등록 + 서비스 계정 키 + 스토어 정보), 그다음부터는 명령어 한 줄**이다. iOS도 마찬가지로 첫 빌드에서 인증서·프로비저닝 프로파일을 EAS가 만들어 주므로, Apple 개발자 계정과 App Store Connect 앱 레코드만 준비되어 있으면 된다.

### 참고 자료

- [Internal distribution — Expo Docs](https://docs.expo.dev/build/internal-distribution/)
- [Distribute an iOS app with TestFlight — Expo Docs](https://docs.expo.dev/submit/testflight/)
- [Submit to the Google Play Store with Expo Submit — Expo Docs](https://docs.expo.dev/submit/android/)
