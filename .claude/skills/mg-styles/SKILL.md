---
name: mg-styles
description: 코드로 그리는 짧은 모션그래픽(MG)을 만든다. PT 오프닝, 엔드카드, 타이틀·인트로, 로고 스팅, 브랜드 무드 테스트를 mg-styles-15의 15가지 스타일(플랫 벡터, 라인아트, 아이소메트릭, 3D, 셀 애니메이션, 콜라주, 리퀴드, 셰이프 모프, 바우하우스, 신스웨이브/VHS, 오로라 글래스, 예능 자막, 스티커 설명, 픽셀, 사이버펑크 HUD) 중 하나로 만들 때 쓴다. 그림·음악·효과음을 모두 코드로 만들고 MP4로 렌더한다. Use for a short code-rendered motion-design title, opening, end card or logo sting. Not for live action, actors, AI-generated footage, or editing existing video.
---

# mg-styles: 15가지 MG 스타일로 10초 모션 만들기

출처: [Vincentwei1021/mg-styles-15](https://github.com/Vincentwei1021/mg-styles-15) (MIT). 스타일마다 완성된 10초 영상, 그 영상을 만든 프롬프트, 전체 소스가 있다. 이 스킬은 그 라이브러리를 받아서, 프롬프트를 작업 지시서로 쓰고 HIZE 브랜드에 맞춰 새 영상을 만든다. 배우 연기나 실사 컷을 만드는 도구는 아니다.

## 1. 준비

1. `sh "<이 스킬 폴더>/scripts/setup.sh"`를 실행한다. 처음이면 라이브러리를 `~/mg-styles-15`에 받는다(완성 영상과 README 이미지는 빼서 약 140 MB). npm 패키지와 사운드트랙용 Python 패키지도 설치한다. 마지막 줄의 `LIB=<path>`가 라이브러리 위치다. `MG_CHROME=…`, `MG_GPU_ARGS=…` 줄이 나오면 렌더할 때 그대로 환경변수로 쓴다.
2. HIZE 작업이면 `sh "<이 스킬 폴더>/scripts/setup.sh" fonts`도 실행한다. Geist, Geist Mono, Noto Sans KR(모두 SIL OFL)을 `$LIB/assets/fonts/hize/`에 넣고 `hize-fonts.css`를 만든다.
3. 필요한 것: Node 22.12+, ffmpeg, Python 3.11+(또는 uv), Chrome/Chromium. 빠진 게 있으면 질문 한 번에 모아서 알리고, 시스템 소프트웨어는 직접 설치하지 않는다.

## 2. 스타일 고르기

사용자가 스타일을 말하지 않았으면 용도에 맞는 2–3개를 제안하고 한 번만 묻는다. 원본 영상은 `https://vincentwei1021.github.io/mg-styles-15/#<slug>`에서 볼 수 있다.

| slug | 스타일 | HIZE 용도 |
|---|---|---|
| `09-bauhaus` | 기하 구성 / 바우하우스 | **PT 오프닝·엔드카드 1순위.** 그리드, 박자, 원·삼각·사각 |
| `08-morph` | 셰이프 모프 | 로고 스팅, 한 도형이 로고로 변하는 엔드카드 |
| `02-line-art` | 라인아트 | 한 줄 드로잉으로 그려지는 타이틀, 차분한 브랜드 톤 |
| `01-flat-vector` | 플랫 벡터 | 설명형 오프닝, 밝은 캠페인 톤 |
| `12-aurora-glass` | 오로라 & 글래스모피즘 | 테크·제품 PT 오프닝 |
| `22-hud` | 사이버펑크 HUD / FUI | 데이터·타깃팅 콘셉트 PT |
| `10-synthwave` | 80년대 신스웨이브 / VHS | 레트로 콘셉트 |
| `06-collage` | 콜라주 / 컷아웃 | 매거진·에디토리얼 톤 |
| `05-cel-boil` | 프레임 바이 프레임 / 라인 보일 | 손맛 있는 캐릭터 동작 |
| `03-isometric` | 아이소메트릭 2.5D | 도시·서비스 구조 설명 |
| `07-liquid` | 리퀴드 모션 | 음료·뷰티 무드 |
| `19-paperclip` | 스티커 설명 | 정보형 숏폼 |
| `18-hanazi` | 예능 자막 (9:16) | 세로 숏폼 자막 연출 |
| `20-pixel` | 픽셀 아트 | 게임·레트로 |
| `04-3d-render` | 3D 렌더 | Blender가 있어야 한다. 클라우드 세션에서는 피한다 |

## 3. 프롬프트를 작업 지시서로 쓰기

1. `$LIB/prompts/<slug>.md`의 「提示词」 아래 코드 블록 전체가 지시서다. 안내 문장은 중국어지만 프롬프트는 영어다. 그 안의 How to work, Rules, Craft checklist, Deliver를 따른다.
2. 바꾸는 곳은 두 군데뿐이다. `Creative seed`에는 이야기, 카피, 색, 브랜드를 넣고, `Output`에는 크기와 길이를 넣는다(PT는 1920×1080, 숏폼은 1080×1920. 엔드카드는 5–6초도 괜찮다). **`Signature features`는 지우거나 바꾸지 않는다.** 그 스타일이 한눈에 알아보이는 근거다.
3. 기법은 원본 소스 `$LIB/demos/<slug>/`에서 참고한다. 렌더러는 `$LIB/harness/render.mjs`를, 사운드는 `$LIB/lib/audio`(mgaudio)를 그대로 쓴다. 처음부터 다시 만들지 않는다.
4. 새 스타일을 만들 때는 `$LIB/template.md`의 네 칸을 채운다.

## 4. HIZE 브랜드 (사용자가 다른 브랜드를 말하지 않았을 때)

이 레포(hize-site)가 기준이다. 값이 바뀌었을 수 있으니 작업 전에 `assets/css/style.css` 맨 위 `:root`를 다시 확인한다.

- 색: ink `#0E0E0D`, ink-2 `#171716`, paper `#F3F3F0`, mute `#85857F`, line `#262624`, point `#FF3B1F`(빨간 점). 어두운 바탕에 빨간 포인트는 한 군데만 쓴다.
- 글꼴: 디스플레이는 Geist, 본문·한글은 Noto Sans KR, 마이크로타입은 Geist Mono(대문자, 넓은 자간). 페이지에서 `<link rel="stylesheet" href="/assets/fonts/hize/hize-fonts.css">`로 불러온다.
- 로고: `assets/img/logo/`의 SVG를 영상 폴더로 복사해서 쓴다. 어두운 바탕에는 `hize_wordmark_white_red-point.svg`나 `hize_lockup_white_red-point.svg`를 쓴다. 워드마크는 `hize.`이고 마침표가 빨간 점이다.
- 톤: 상영관(screening room)처럼 어둡고 절제된 화면. 마이크로타입만 장식으로 쓰고, 템플릿 느낌이 나는 화려함은 피한다.
- 클라이언트 PT라면 사용자가 준 클라이언트 자료(로고, 색, 카피)를 쓴다. 받은 게 없으면 임의로 실제 브랜드를 쓰지 않는다.

## 5. 만들기와 렌더

- 영상 폴더: `$LIB/demos/hize-<name>/`. 렌더러는 `$LIB` 루트에서 파일을 내보내므로, 페이지 안 경로는 `/assets/…`, `/node_modules/…`처럼 루트 기준으로 쓴다.
- 페이지 규칙: `window.DEMO = {width, height, fps, duration}`, `window.renderAt = async (t) => {…}`를 정의한다. 글꼴 로딩이 끝난 다음 `window.__ready = true`를 켠다.
- 명령(모두 `cd "$LIB"`에서 실행):

```sh
.venv/bin/python demos/hize-<name>/audio.py                                   # → out/audio.wav
MG_CHROME=… MG_GPU_ARGS=… node harness/render.mjs demos/hize-<name> --stills 0.5,2,5,7,9.5 --scale 0.5   # 키 프레임 확인
MG_CHROME=… MG_GPU_ARGS=… node harness/render.mjs demos/hize-<name>          # → out/video.mp4
python3 -m http.server 8000   # 미리보기: http://localhost:8000/harness/preview.html?demo=hize-<name>
```

주의할 점:
- **글꼴 파일이 없으면 렌더가 멈춘다.** `document.fonts.load()`가 실패해서 `__ready`가 켜지지 않고, 렌더러가 5분 동안 기다리다 시간 초과로 끝난다. 원본 데모를 그대로 돌릴 때는 `$LIB/assets/fonts/README.md`에 나온 글꼴을 그 경로에 넣는다. OFL 글꼴은 npm의 `@fontsource/<이름>`이나 `@expo-google-fonts/<이름>`에서 받을 수 있다.
- **GPU가 없는 리눅스(클라우드 세션)는 SwiftShader 소프트웨어 WebGL로 렌더해서 느리다.** `09-bauhaus` 10초 1080p 한 편에 약 30분이 걸렸다. 반복 확인은 `--stills`와 `--scale 0.5`로 하고, 전체 렌더는 마지막에 한 번만 한다.

## 6. 검토와 전달

1. 키 프레임 스틸을 직접 보고 고친다. 완성본은 `$LIB/rubric.md`로 검토한다. 가능하면 다른 에이전트에게 맡기고, 낮은 항목을 고쳐 한 번 더 렌더한다.
2. `out/video.mp4`를 사용자가 작업을 시작한 폴더의 `motion-out/<name>.mp4`로 복사하고, 대표 스틸 한 장도 같이 둔다. 어디에 있는지 사용자에게 알린다. 영상 파일은 사이트 레포에 커밋하지 않는다(`motion-out/`은 gitignore에 있다).

## 라이선스

- mg-styles-15의 코드, 프롬프트, 영상은 MIT다. 하네스나 mgaudio 코드를 납품 파일에 넣을 때는 MIT 고지를 남긴다. 악기 샘플(VCSL)과 텍스처는 CC0다.
- 글꼴은 각자 라이선스를 따른다(Geist, Noto Sans KR은 SIL OFL). 직접 만든 것, CC0, OFL처럼 상업적으로 써도 되는 소재만 쓴다.
