<p align="center">
  <img src="Resources/Logo.png" width="420" alt="맥코디언 (Maccordion) 로고">
</p>

<h1 align="center">맥코디언 (Maccordion)</h1>

<p align="center">맥북 뚜껑을 아코디언 바람통처럼 여닫아 연주하는 macOS 악기 앱</p>

---

## 어떻게 연주하나요?

맥북 화면(뚜껑)이 아코디언의 **바람통**, 키보드가 **건반**이에요.
건반을 누른 채로 뚜껑을 여닫으면 소리가 나요. 빨리 움직일수록 소리가 커지고, 멈추면 소리도 멈춰요.

```
   윗줄    W E   T Y U   O P          ← 검은 건반
 가운데줄  A S D F G H J K L ; '       ← 흰 건반 (C4 ~ F5)
   아랫줄  Z X C V B N                ← 왼손 화음 C · F · G · Am · Dm · Em
```

| 키 | 기능 |
|---|---|
| `↑` `↓` | 멜로디 옥타브 올리기 / 내리기 |
| `Tab` | 아코디언 모드 ↔ 테레민 모드 |

키는 물리적 위치로 인식하므로 한글 자판 상태에서도 그대로 연주할 수 있어요.

### 테레민 모드
뚜껑 **각도**가 음높이(30°~130° = C4~C6)가 되고, 트랙패드를 누르는 세기(또는 스페이스바)가 음량이 돼요.

## 요구 사항

- macOS 14 (Sonoma) 이상
- 뚜껑 각도 센서가 있는 Apple Silicon 맥북 (MacBook Air M3에서 확인)

## 설치

1. [Releases](https://github.com/sonbumsu/Maccordion/releases/latest)에서 `Maccordion-x.x.x.zip`을 내려받아 압축을 풀어요.
2. `Maccordion.app`을 **응용 프로그램** 폴더로 옮기고 열어요.
3. **"Apple이 확인할 수 없습니다"** 경고가 뜨면: 경고 창을 닫고 **시스템 설정 → 개인정보 보호 및 보안** 아래쪽의 *"Maccordion이(가) 차단되었습니다"* 옆 **그래도 열기**를 눌러요.
   (안 되면 터미널에서 `xattr -dr com.apple.quarantine /Applications/Maccordion.app` 실행 후 다시 열기)

> Apple 개발자 인증을 받지 않은 무료 앱이라 처음 한 번은 직접 허용해야 해요.

## 빌드

Xcode 없이 Command Line Tools만으로 빌드해요.

```sh
./build.sh run      # 빌드 후 실행 (build/Maccordion.app)
./build.sh test     # 자체 테스트
./build.sh release  # 배포용 zip (dist/Maccordion-<버전>.zip)
./build.sh angle    # 뚜껑 각도 실시간 확인
./build.sh logo     # 로고/앱 아이콘 다시 만들기
```

## 새 버전 알림과 익명 사용 통계

맥코디언은 직접 운영하는 서버([등대](https://github.com/sonbumsu/Deungdae))로 아래 정보만 보냅니다.

- 새 버전 확인: 지금 버전, 칩 종류 (실행할 때와 앱 메뉴의 **업데이트 확인…**)
- 익명 사용 통계: 앱을 처음 켤 때 만드는 무작위 설치 ID, 앱·macOS 버전, 칩 종류, 실행 시각, 크래시 정보(macOS가 모아 주는 MetricKit 진단)

이름·이메일·IP 기반 위치·화면·입력 내용(누른 건반 포함)은 보내지 않습니다. 앱 메뉴의 **익명 사용 통계 보내기**를 끄면 더 보내지 않고, 보내지 못하고 쌓여 있던 기록과 설치 ID도 지웁니다.

등대 SDK는 `Vendor/LighthouseSDK/`에 복사해 두었습니다 (`Tools/update-lighthouse.sh`로 갱신, 직접 고치지 않음).

## 문서

- [SPEC.md](SPEC.md) — 제품 명세서
