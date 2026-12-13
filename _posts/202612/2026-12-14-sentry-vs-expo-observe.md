---
layout: post
title: "Sentry vs expo-observe 비교 — 신규 앱 출시 시 어떤 모니터링을 붙일까"
description: "신규 Expo 앱 출시 시 기존 Sentry와 EAS Observe(expo-observe)의 기능, 에러 리포팅, 무료 플랜 한도, 상황별 선택 기준 비교 정리."
date: 2026-12-14 07:00:00 +0900
categories: [개발]
tags: [Sentry, Expo, expo-observe, 모니터링, React Native]
author: jw2471358
---

새로 만든 Expo 앱을 출시하면서 기존에 쓰던 **Sentry**를 계속 붙일지, Expo가 2026년 8월에 정식 출시(GA)한 **expo-observe (EAS Observe)** 로 갈아탈지 비교해 봤다. 결론부터 말하면 **초기 출시 앱의 장애·크래시 대응이 목적이라면 Sentry를 유지하는 편이 낫다.** 두 서비스는 완전히 같은 역할이 아니라 주력 영역이 다르기 때문이다.

Sentry는 "앱이 깨졌을 때"를 보는 도구이고, expo-observe는 "앱이 얼마나 빠른가"를 보는 도구다. expo-observe도 SDK 57부터 JS 에러와 네이티브 크래시를 기록하지만 에러 리포팅은 아직 Preview 단계이고, Expo 공식 블로그에서도 "네이티브 크래시는 아직 못 잡으니 Sentry 같은 크래시 리포터는 그대로 두라"고 안내한다. 반대로 Sentry는 콜드 스타트·TTI 같은 실사용 성능 수치와 EAS 빌드·업데이트 마커를 시계열 차트로 보여주지 않는다.

### 1. 기능 · 무료 플랜 비교

<style>
  .table-wrapper > table thead th,
  .table-wrapper > table tbody tr td {
    white-space: normal;
    vertical-align: top;
    word-break: keep-all;
    overflow-wrap: anywhere;
  }
</style>

| 항목 | Sentry (Developer Free) | expo-observe (Free) |
| --- | --- | --- |
| 주력 기능 | **에러·네이티브 크래시 추적** | **실사용 앱 성능 측정** (로딩·TTI·OTA 마커) |
| 에러·크래시 완성도 | RN 부팅 전 크래시 포착, 네이티브 스택 복원 지원 | JS·네이티브 크래시 지원하나 **아직 Preview**, 네이티브 스택은 디버그 심볼을 따로 올려야 복원 |
| 실시간 알림 | **이메일 즉시 알림 지원** (Slack·Jira 연동은 유료 Team부터) | **미지원** (대시보드 직접 확인·개발 중) |
| 사용자 식별 | 특정 유저 ID·세션 리플레이 연동 가능 | 기기별 **익명 ID**만 지원 |
| 무료 플랜 한도 | 월 **에러 5,000건** (프로젝트 수 제한 없음) | 월 **10만 이벤트** (단, **에러 조회는 최근 3일만**) |
| 배포/빌드 연동 | Expo 대시보드 연동 시 확인 가능 | 모든 EAS 빌드·OTA 업데이트가 차트에 자동 표시 |
| 요구 사양 | 제한 거의 없음 | Expo **SDK 55 이상** (에러는 SDK 57+) · 새 빌드 필요 |

무료 한도만 보면 expo-observe가 10만 이벤트로 20배 넉넉해 보인다. 하지만 이벤트는 앱 시작 1회마다 TTI·TTR·번들 로드 같은 지표가 여러 건씩 쌓이는 단위라, 에러 1건과 같은 무게가 아니다. 진짜 차이는 **에러를 조회할 수 있는 범위**에 있다. Sentry Developer 플랜은 월 5,000건 안에서 보관 기간 30일치 에러를 문제 단위로 묶어 보여 주고, expo-observe 무료 플랜의 Errors 대시보드는 **최근 3일 데이터만** 노출한다. 금요일 밤에 터진 크래시를 월요일 아침에 몰아서 보는 식이라면 3일은 금방 지나간다.

또 expo-observe는 **알림 기능이 아직 없다.** Expo 공식 문서 기준으로 이메일·Slack·웹훅 알림은 개발 중이고, 지금은 대시보드에 들어가 보거나 `eas-cli`로 주기적으로 수치를 조회하는 방식이다. 반면 Sentry는 무료 플랜에서도 장애가 터지는 즉시 이메일로 알려 준다.

사용자 식별 차이도 운영에 바로 영향을 준다. expo-observe는 설치 단위 익명 ID만 쓰기 때문에 "이 세션이 느리다"까지는 찾아도 "문의한 그 고객 계정"으로 이어 붙일 수 없다. Sentry는 유저 ID와 세션 리플레이를 붙일 수 있어서, 문의가 들어왔을 때 그 사용자의 에러·세션을 바로 따라갈 수 있다.

### 2. 상황별 선택 기준

| 출시·운영 상황 | 추천 선택 | 이유 |
| --- | --- | --- |
| **신규 앱 초기 출시 · 장애 대응 중심** | **Sentry 유지** | 프로젝트 여러 개를 합산 월 5,000건 안에서 무료로 쓸 수 있고, 장애 즉시 알림과 네이티브 스택 복원이 된다. |
| **실사용 체감 속도 · OTA 영향 확인** | **expo-observe** | 콜드 스타트, TTR, TTI와 모든 EAS 빌드·업데이트 마커가 시계열 차트에 자동 표시된다. (라우트별 TTI·업데이트 다운로드 차트는 유료 플랜) |
| **안정성 + 성능 둘 다 챙기고 싶을 때** | **Sentry + expo-observe 병행** | 두 라이브러리는 충돌 없이 함께 동작하므로, 우선 Sentry로 출시한 뒤 필요할 때 `expo-observe`를 얹는 구성이 가장 안정적이다. |

정리하면 이번 앱도 **출시 직후에는 Sentry 하나로 가는 게 맞다.** 크래시가 나면 즉시 메일이 오고, 스택이 원본 코드까지 복원되고, 사용자 문의와 세션을 연결할 수 있는 건 아직 Sentry 쪽이다. 다만 OTA 업데이트를 자주 내보내며 "이번 업데이트 뒤로 앱이 느려졌다" 같은 회귀를 잡고 싶어지면, 그때 expo-observe를 얹어 빌드·업데이트 마커 위에 TTI가 튀는 지점을 보면 된다. 두 SDK는 서로 간섭하지 않으니 설치 순서를 미리 걱정할 필요는 없고, 다만 expo-observe는 켜는 데 새 빌드가 필요하다는 점만 기억해 두면 된다.

### 참고 자료

- [Expo Observe 공식 문서 (Introduction to Expo Observe)](https://docs.expo.dev/eas/observe/introduction/)
- [Expo 공식 블로그 — Introducing Observe](https://expo.dev/blog/introducing-observe)
- [Expo 공식 문서 — Using Sentry](https://docs.expo.dev/guides/using-sentry)
