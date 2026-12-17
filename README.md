# 내 가계부

지출과 수입을 기록하고, 이번 달 쓴 돈과 남은 예산, 분류별 지출, 하루 지출 달력, 여행 저축을 보는 웹앱이에요.
아이폰 Safari에서 "홈 화면에 추가"하면 앱처럼 전체 화면으로 열려요. 기록은 Supabase에 저장돼서 여러 기기에서 같은 내용이 보여요.

## 처음 설정 (한 번만)

1. https://supabase.com 에서 무료 계정을 만들고 **New project**를 만들어요. 지역은 Northeast Asia (Seoul)가 빨라요.
2. 왼쪽 **SQL Editor**에서 `schema.sql` 내용을 붙여 넣고 **Run**을 눌러요.
3. **Project Settings → API**에서 `Project URL`과 `anon public` 키를 복사해 `config.js`에 넣어요.
   anon 키는 공개되어도 되는 키예요. 기록은 로그인한 본인만 읽고 쓸 수 있도록 DB 규칙(RLS)으로 막혀 있어요.
4. **Authentication → URL Configuration**의 Site URL을 `https://yuk2771-prog.github.io/budget-app/` 로 바꿔요. 가입 확인 메일의 링크가 이 주소로 열려요.

## 파일

- `index.html` 앱 전체 화면과 동작
- `config.js` Supabase 연결 정보
- `schema.sql` 데이터베이스 표와 보안 규칙
- `manifest.webmanifest`, `sw.js`, `icon-*.png` 홈 화면 앱 설정, 오프라인 화면 캐시, 아이콘
