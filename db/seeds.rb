# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# ─── 기본 관리자 계정 ───
admin = User.find_or_create_by!(email: "admin@sheffieldchurch.org") do |user|
  user.password = "Password1234!"
  user.last_name = "관리"
  user.first_name = "자"
  user.role = "admin"
  user.approved = true
end
puts "관리자 계정 생성: #{admin.email}"

# ─── 기본 성경 버전 ───
bible_versions = [
  { name: "개역한글 성경", language: "ko", abbreviation: "KRV" },
  { name: "개역개정 성경", language: "ko", abbreviation: "NRSV" },
  { name: "우리말 성경", language: "ko", abbreviation: "KLB" },
  { name: "한글 킹제임스 성경", language: "ko", abbreviation: "KKJV" },
  { name: "현대인의 성경", language: "ko", abbreviation: "HRV" },
  { name: "한글 흠정역", language: "ko", abbreviation: "HKJV" },
  { name: "쉬운성경", language: "ko", abbreviation: "EASY" },
  { name: "두란노 성경", language: "ko", abbreviation: "DOB" },
  { name: "가톨릭 성경", language: "ko", abbreviation: "CATH" },
  { name: "KTV 성경", language: "ko", abbreviation: "KTV" },
  { name: "중국어 성경", language: "zh", abbreviation: "CNKRV" },
  { name: "English Standard Version", language: "en", abbreviation: "ESV" },
  { name: "Good News Translation", language: "en", abbreviation: "GNT" }
]

bible_versions.each do |attrs|
  BibleVersion.find_or_create_by!(abbreviation: attrs[:abbreviation]) do |bv|
    bv.name = attrs[:name]
    bv.language = attrs[:language]
  end
end
puts "성경 버전 #{bible_versions.size}개 생성 완료"

# The version records alone do not contain Bible text. Import bundled BDF files
# on a fresh setup so the Bible page is usable immediately after seeding.
if BibleVersion.where.not(id: BibleVerse.select(:bible_version_id)).exists?
  Rake::Task["bible:import_all"].invoke
end

# ─── 기본 조 (1조 ~ 6조) ───
(1..6).each do |n|
  Group.find_or_create_by!(name: "#{n}조") do |g|
    g.description = "셰필드 교회 #{n}조"
  end
end
puts "조 6개 생성 완료"

# ─── 테스트 사용자들 ───
test_users = [
  { email: "manager1@sheffieldchurch.org", role: "manager", group_name: "1조", last_name: "김", first_name: "조장" },
  { email: "user1@sheffieldchurch.org", role: "user", group_name: "1조", last_name: "이", first_name: "민수" },
  { email: "user2@sheffieldchurch.org", role: "user", group_name: "2조", last_name: "박", first_name: "지민" }
]

test_users.each do |u|
  group = Group.find_by(name: u[:group_name])
  user = User.find_or_create_by!(email: u[:email]) do |user|
    user.password = "Password1234!"
    user.last_name = u[:last_name]
    user.first_name = u[:first_name]
    user.role = u[:role]
    user.approved = true
    user.group = group
  end
  user.update!(group: group, role: u[:role], approved: true, last_name: u[:last_name], first_name: u[:first_name])
  puts "사용자 생성: #{user.email} (#{user.role}) - #{group&.name || '미배정'}"
end

# Re-running seeds repairs the demo accounts instead of leaving stale roles or approvals.
admin.update!(role: :admin, approved: true, last_name: "관리", first_name: "자")

# ─── 샘플 공지사항 ───
if Notice.count == 0
  Notice.create!(
    title: "환영합니다! 셰필드 교회 앱이 오픈되었습니다.",
    body: "안녕하세요. 셰필드 교회의 새로운 웹 앱에 오신 것을 환영합니다.\n\n이 앱에서는 다음 기능을 사용하실 수 있습니다:\n- 성경 읽기 및 읽기 통계\n- 조별 기도제목 공유\n- 교회 활동 완수 체크\n- 공지사항 확인\n\n많은 이용 부탁드립니다.",
    audience: :church,
    user: admin
  )
  puts "샘플 공지사항 생성 완료"
end

# ─── 샘플 활동 ───
if Task.count == 0
  task = Task.create!(
    title: "요한복음 1장 읽기",
    description: "요한복음 1장을 읽고 묵상해보세요.",
    scope: :church_scope,
    start_date: Date.today,
    end_date: Date.today + 7.days,
    created_by: admin
  )

  # 모든 승인된 사용자에게 자동 배정
  User.where(approved: true).find_each do |user|
    TaskAssignment.find_or_create_by!(task: task, user: user) do |ta|
      ta.group = user.group
    end
  end
  puts "샘플 활동 및 배정 생성 완료"
end

puts "\n✅ 시드 데이터 로드 완료!"
puts "   - 관리자 로그인: admin@sheffieldchurch.org / Password1234!"
puts "   - 조장 로그인:   manager1@sheffieldchurch.org / Password1234!"
puts "   - 일반 로그인:   user1@sheffieldchurch.org / Password1234!"
