# lib/tasks/import_bibles.rake
# Bible data 폴더의 .bdf 파일을 읽어서 bible_verses 테이블에 임포트합니다.
# BDF 파일은 CP949(EUC-KR) 인코딩의 텍스트 파일입니다.
#
# 사용법:
#   # 단일 파일 임포트
#   bin/rails bible:import["Bible data/koreasy1.bdf","쉬운성경","ko"]
#
#   # Bible data 폴더의 모든 BDF 파일 자동 임포트
#   bin/rails bible:import_all
#
namespace :bible do
  VERSION_METADATA = {
    "kornkrv" => { name: "개역한글 성경", abbreviation: "KRV", language: "ko" },
    "kornrsv" => { name: "개역개정 성경", abbreviation: "NRSV", language: "ko" },
    "korklb" => { name: "우리말 성경", abbreviation: "KLB", language: "ko" },
    "korkkjv" => { name: "한글 킹제임스 성경", abbreviation: "KKJV", language: "ko" },
    "korhrv" => { name: "현대인의 성경", abbreviation: "HRV", language: "ko" },
    "korhkjv" => { name: "한글 흠정역", abbreviation: "HKJV", language: "ko" },
    "koreasy" => { name: "쉬운성경", abbreviation: "EASY", language: "ko" },
    "kordob" => { name: "두란노 성경", abbreviation: "DOB", language: "ko" },
    "korcath" => { name: "가톨릭 성경", abbreviation: "CATH", language: "ko" },
    "korktv" => { name: "KTV 성경", abbreviation: "KTV", language: "ko" },
    "kchnkrv" => { name: "중국어 성경", abbreviation: "CNKRV", language: "zh" },
    "engesv" => { name: "English Standard Version", abbreviation: "ESV", language: "en" },
    "enggnt" => { name: "Good News Translation", abbreviation: "GNT", language: "en" }
  }.freeze

  desc "단일 BDF 파일 임포트 (usage: rails bible:import[file_path,version_name,language])"
  task :import, [:file_path, :version_name, :language] => :environment do |t, args|
    file_path = args[:file_path]
    version_name = args[:version_name]
    language = args[:language] || "ko"

    if file_path.blank? || version_name.blank?
      puts "Usage: rails bible:import['path','name','lang']"
      next
    end

    unless File.exist?(file_path)
      puts "[ERR] File not found: #{file_path}"
      next
    end

    version = BibleVersion.find_or_create_by!(abbreviation: version_name.downcase) do |bv|
      bv.name = version_name
      bv.language = language
    end

    verses = parse_bdf_file(file_path)
    insert_verses(version, verses)
    puts "[OK] #{version_name} (#{File.basename(file_path)}) -> #{verses.size} verses"
  end

  desc "Import all .bdf files from Bible data folder"
  task import_all: :environment do
    bible_data_dir = Rails.root.join("Bible data")
    unless Dir.exist?(bible_data_dir)
      puts "[ERR] Directory not found: #{bible_data_dir}"
      next
    end

    files = Dir.glob(bible_data_dir.join("*.bdf")).sort
    if files.empty?
      puts "[ERR] No .bdf files found."
      next
    end

    puts "[INFO] Found #{files.size} BDF files."

    # Group by version prefix+code
    grouped = files.group_by do |f|
      basename = File.basename(f, ".bdf")
      # Patterns: kor{version}{num}, kch{version}{num}, eng{version}{num}
      if basename =~ /^(kor|kch|eng)([a-zA-Z]+)(\d+)$/
        { lang_prefix: $1, version_code: $2 }
      else
        { lang_prefix: "unk", version_code: basename }
      end
    end

    total = 0

    grouped.each do |meta, file_list|
      version_code = meta[:version_code]
      lang_prefix  = meta[:lang_prefix]

      language = case lang_prefix
                 when "kor" then "ko"
                 when "kch" then "zh"
                 when "eng" then "en"
                 else "ko"
                 end

      file_key = "#{lang_prefix}#{version_code}".downcase
      metadata = VERSION_METADATA[file_key] || {
        name: version_code,
        abbreviation: file_key.upcase,
        language: language
      }
      version_name = metadata[:name]
      abbreviation = metadata[:abbreviation]

      puts "\n[INFO] Version: #{version_name} (#{abbreviation}, #{language}) | #{file_list.size} file(s)"

      version = BibleVersion.find_or_initialize_by(abbreviation: abbreviation)
      version.update!(name: version_name, language: metadata[:language])

      all_verses = []
      file_list.sort.each do |file|
        verses = parse_bdf_file(file)
        all_verses.concat(verses)
      end

      # Replace the complete version only after every shard has parsed.
      BibleVerse.transaction do
        BibleVerse.where(bible_version: version).delete_all
        insert_verses(version, all_verses)
      end
      total += all_verses.size
      puts "[OK] #{version_name} -> #{all_verses.size} verses"
    end

    puts "\n[DONE] Total imported: #{total} verses"
  end

  private

  def parse_bdf_file(file_path)
    raw = File.binread(file_path)
    text = raw.encode("UTF-8", "CP949", invalid: :replace, undef: :replace)
    lines = text.lines

    current_book = nil
    verses = []
    errors = 0

    lines.each_with_index do |raw_line, idx|
      line = raw_line.strip
      next if line.empty?

      # Book change line, e.g. "01", "05", "44"
      if line =~ /^\d{2}$/
        current_book = line
        next
      end

      # Verse line: "01창 1:1 <...> content"
      if line =~ /^(\d{2})\S*\s+(\d+):(\d+)\s+(.+)/
        book_code = $1
        chapter   = $2.to_i
        verse     = $3.to_i
        text      = $4.strip

        if current_book && book_code != current_book
          puts "  [WARN] line #{idx + 1}: book mismatch (#{current_book} vs #{book_code})" if errors < 3
          errors += 1
        end

        verses << {
          bible_version_id: nil, # filled later
          book_code: book_code,
          chapter: chapter,
          verse: verse,
          text: text
        }
      else
        if errors < 3
          preview = line.length > 60 ? "#{line[0, 60]}..." : line
          puts "  [WARN] parse fail line #{idx + 1}: #{preview}"
        end
        errors += 1
      end
    end

    puts "  [OK] #{File.basename(file_path)} parsed: #{verses.size} verses (#{errors} errors)"
    verses
  rescue StandardError => e
    puts "  [ERR] #{File.basename(file_path)}: #{e.message}"
    []
  end

  def insert_verses(version, verses)
    return if verses.empty?

    now = Time.current
    batches = verses.each_slice(1000)

    batches.each do |batch|
      records = batch.map do |v|
        {
          bible_version_id: version.id,
          book_code: v[:book_code],
          chapter: v[:chapter],
          verse: v[:verse],
          text: v[:text],
          created_at: now,
          updated_at: now
        }
      end

      BibleVerse.insert_all(records)
    end
  end
end
