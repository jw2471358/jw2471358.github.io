# jw2471358.github.io — Chirpy 블로그

https://jw2471358.github.io/ — Jekyll + [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy) 테마.

## 브랜치

| 브랜치 | 내용 |
| --- | --- |
| `master` (기본) | **빌드 결과물**. GitHub Pages가 이 브랜치를 그대로 서비스한다(`.nojekyll` 포함). 손으로 고치지 않는다. |
| `source` | **소스**. 글, 설정, 테마 구성이 여기 있다. 글은 여기서 고친다. |
| `backup-jekflix` | 테마 전환 직전의 옛 Jekflix 사이트 (`fdb2f1f`). |

## 글 쓰기

1. `source` 브랜치에서 `_posts/YYYYMM/YYYY-MM-DD-slug.md` 파일을 추가한다.
2. 빌드·배포한다 (아래).
3. 주소는 `https://jw2471358.github.io/<slug>/` (파일명의 날짜와 확장자를 뺀 부분).

```yaml
---
title: 글 제목
description: 한 줄 요약
image: /assets/img/uploads/사진.jpg   # 선택
tags: [태그1, 태그2]
categories: [분류]                     # 선택
---
```

이미지는 `assets/img/uploads/`에 넣고 `/assets/img/uploads/파일명` 으로 참조한다.

## 빌드와 배포

Ruby 3.1+ 와 Bundler가 필요하다.

```bash
bundle install
./publish.sh          # 빌드 후 master 브랜치로 배포
```

`publish.sh`는 `JEKYLL_ENV=production bundle exec jekyll build`로 `_site/`를 만들고,
`master` 브랜치에 그대로 커밋·푸시한다. 로컬 미리보기는 `bundle exec jekyll serve`.

## GitHub Actions를 쓰지 않는 이유

Chirpy 표준 구성은 `.github/workflows/pages-deploy.yml`로 자동 빌드·배포하는 방식이지만,
현재 이 저장소에 연결된 Pickle GitHub 앱에 `workflows` 권한과 Pages 관리 권한이 없어
워크플로 파일을 푸시할 수 없고(`refusing to allow a GitHub App to create or update workflow`),
Pages 설정도 API로 바꿀 수 없다. 그래서 미리 빌드한 결과물을 `master`에 올리는 방식으로 운영한다.

GitHub 앱 권한에 `workflows`(그리고 가능하면 Pages)를 추가하면 워크플로 방식으로 되돌릴 수 있다.
그때는 `master`를 소스로 되돌리고 `.github/workflows/pages-deploy.yml`을 추가한다.

## 구성 메모

- `lang: ko-KR`, `timezone: Asia/Seoul`
- 글 주소는 예전 테마와 같게 `/ :title/` (파일명의 날짜·확장자 제외)
- 댓글: Disqus `James` (예전 사이트와 동일)
- 검색 확인 파일: `google6b5f4bd44d060142.html`, `naverbffd2f34b61e7f46a994bbc32a9cb4d0.html`
