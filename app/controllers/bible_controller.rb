class BibleController < ApplicationController
  def index
    @versions = BibleVersion.joins(:bible_verses).distinct.order(:name)
    preferred_version = current_user.reading_progresses.joins(:bible_version)
                                               .group("bible_versions.id")
                                               .order(Arel.sql("COUNT(*) DESC"))
                                               .select("bible_versions.*")
                                               .first
    @default_version = preferred_version if preferred_version&.bible_verses&.exists?
    @default_version ||= @versions.first

    @version = BibleVersion.find_by(id: params[:version_id]) || @default_version
    @version = @default_version unless @version&.bible_verses&.exists?

    if @version
      @books = BibleVerse.where(bible_version: @version)
                          .select(:book_code)
                          .distinct
                          .pluck(:book_code)
      @books = @books.sort_by { |book| book.to_i }
      @book_options = @books.map { |book| [BibleVerse::BOOK_NAMES.fetch(book, "책 #{book}"), book] }
      @selected_book = @books.include?(params[:book]) ? params[:book] : @books.first
      chapters = BibleVerse.where(bible_version: @version, book_code: @selected_book).distinct.order(:chapter).pluck(:chapter)
      @chapters = chapters
      requested_chapter = params[:chapter].present? ? params[:chapter].to_i : nil
      @selected_chapter = chapters.include?(requested_chapter) ? requested_chapter : chapters.first

      if @selected_book
        @verses = BibleVerse.where(bible_version: @version, book_code: @selected_book, chapter: @selected_chapter)
                            .order(:verse)
      end
    end

    @verses ||= BibleVerse.none
  end

  def record_reading
    @version = BibleVersion.find(params[:version_id])
    @book = params[:book].to_s
    @chapter = params[:chapter].to_i
    @verse = params[:verse].to_i

    verses = BibleVerse.where(bible_version: @version, book_code: @book, chapter: @chapter).order(:verse)
    if verses.empty?
      redirect_to bible_path(version_id: @version.id, book: @book, chapter: @chapter), alert: "존재하는 성경 구절만 기록할 수 있습니다."
      return
    end

    verses.find_each do |verse|
      ReadingProgress.find_or_create_by!(
        user: current_user,
        bible_version: @version,
        book: verse.book_code,
        chapter: verse.chapter,
        verse: verse.verse
      ) do |progress|
        progress.read_at = Time.current
      end
    end

    redirect_to bible_path(version_id: @version.id, book: @book, chapter: @chapter), notice: "읽기 기록이 저장되었습니다."
  end

  def statistics
    @version = BibleVersion.find_by(id: params[:version_id]) || BibleVersion.first
    @progresses = current_user.reading_progresses.where(bible_version: @version)

    @today_count = @progresses.today.count
    @week_count = @progresses.this_week.count
    @month_count = @progresses.this_month.count

    @total_verses = BibleVerse.where(bible_version: @version).count
    @read_verses = @progresses.select(:book, :chapter, :verse).distinct.count

    @daily_avg = @progresses.where("read_at >= ?", 30.days.ago).group("DATE(read_at)").count.values.sum / 30.0 rescue 0
    @weekly_avg = @daily_avg * 7
    @monthly_avg = @daily_avg * 30

    if @daily_avg > 0
      days_to_complete = (@total_verses - @read_verses) / @daily_avg
      @eta = days_to_complete.days.from_now
      @daily_required = @total_verses / 365.0
    end
  end
end
