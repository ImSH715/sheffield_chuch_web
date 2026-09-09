# Sheffield Church Web

셰필드 교회 구성원을 위한 Rails 8 프로토타입입니다. 성경 읽기, 읽기 통계,
조별 기도제목, 공지사항, 활동 체크와 관리자 기능을 제공합니다.

## 실행 환경

- Ruby 3.4.5 (`.ruby-version`)
- Rails 8.0
- PostgreSQL 14 이상
- Bundler

PostgreSQL이 실행 중이고 현재 OS 사용자로 `church_app_development`와
`church_app_test` 데이터베이스를 생성할 수 있어야 합니다. 별도 계정을 사용할
경우 `DATABASE_URL` 또는 `config/database.yml` 환경을 설정하세요.

## 시작하기

```sh
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

기본 데모 계정은 `db/seeds.rb`에 정의되어 있습니다. 운영 환경에서는 기본
비밀번호를 사용하지 말고 시드 실행 후 즉시 변경하세요.

`db:seed` 실행 시 `Bible data` 폴더의 본문도 자동으로 가져옵니다. 이미
모든 버전의 본문이 등록되어 있으면 다시 가져오지 않습니다. 수동으로 다시
가져오려면 아래 명령을 사용하세요.

```sh
bin/rails bible:import_all
```

## 검증

```sh
bin/rails test
bundle exec rubocop
```

로그인하지 않은 요청은 로그인 화면으로 이동하며, 가입한 계정은 관리자의
승인 후 서비스를 이용할 수 있습니다. 관리자는 `/admin`에서 사용자 승인,
조와 활동, 공지를 관리할 수 있습니다.
