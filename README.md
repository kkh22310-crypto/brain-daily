# 매일두뇌 (Flutter)

안드로이드·아이폰 공용 두뇌 훈련 앱. 미니게임 9종, 오늘의 훈련 코스, 기록, 습관 체크.

## 처음 실행
```powershell
cd brain_app
flutter create --platforms=android,ios,web --project-name brain_daily .
flutter pub get
flutter run -d chrome
```
`flutter create .` 는 android/ios/web 폴더만 새로 만들고 lib 코드는 건드리지 않습니다.

## 구조
- `lib/models.dart` – 영역(Domain), 게임 정보, 결과
- `lib/data/store.dart` – 기기 내 저장, 레벨 자동 조절(85%↑ 업, 60%↓ 다운), 연속일, 오늘의 코스
- `lib/data/passages.dart` – 읽기 게임 지문(직접 작성)
- `lib/games/` – 미니게임 9종, `registry.dart` 에 등록
- `lib/screens/` – 오늘·게임·기록·습관 탭, 게임 진행 화면
