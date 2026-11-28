# frozen_string_literal: true

require_relative "test_helper"

class EthiopianDateTest < Minitest::Test
  include EthiopianDate

  # Independent reference: Ethiopic date from a Julian Day Number.
  # 1 Meskerem 1 (Amete Mihret) is JDN 1724221.
  EPOCH = 1_724_221

  def reference_ethiopic(jdn)
    year = (4 * (jdn - EPOCH) + 1463).div(1461)
    day_of_year = jdn - (EPOCH + 365 * (year - 1) + year.div(4))
    [year, day_of_year / 30 + 1, day_of_year % 30 + 1]
  end

  def to_ethiopic_array(date)
    fromGregorianToEthiopic(date.year, date.month, date.day)
      .match(/\A(-?\d+)-(\d+)-(\d+)\z/).captures.map(&:to_i)
  end

  def test_version
    refute_nil EthiopianDate::VERSION
  end

  def test_known_dates
    assert_equal "2012-1-1", fromGregorianToEthiopic(2019, 9, 12)   # Enkutatash after Ethiopic leap year
    assert_equal "2017-1-1", fromGregorianToEthiopic(2024, 9, 11)
    assert_equal "2016-13-5", fromGregorianToEthiopic(2024, 9, 10)  # last day of Pagume
    assert_equal "2015-13-6", fromGregorianToEthiopic(2023, 9, 11)  # 6th Pagume in leap year
    assert_equal "2012-5-11", fromGregorianToEthiopic(2020, 1, 20)  # Timket
    assert_equal Date.new(2026, 11, 28), fromEthiopicToGregorian(2019, 3, 19)
    assert_equal Date.new(2000, 1, 1), fromEthiopicToGregorian(1992, 4, 22)
  end

  def test_gregorian_to_ethiopic_matches_reference
    (Date.new(1600, 1, 1)..Date.new(2400, 12, 31)).each do |g|
      assert_equal reference_ethiopic(g.jd), to_ethiopic_array(g), "for #{g}"
    end
  end

  def test_round_trip_every_day_1600_to_2400
    (Date.new(1600, 1, 1)..Date.new(2400, 12, 31)).each do |g|
      assert_equal g, fromEthiopicToGregorian(*to_ethiopic_array(g)), "for #{g}"
    end
  end

  def test_century_non_leap_years_first_of_month
    [1700, 1800, 1900, 2100].each do |year|
      (3..12).each do |month|
        g = Date.new(year, month, 1)
        assert_equal g, fromEthiopicToGregorian(*to_ethiopic_array(g)), "for #{g}"
      end
    end
  end

  def test_last_day_of_400_year_cycle
    [Date.new(1600, 12, 31), Date.new(2000, 12, 31), Date.new(2400, 12, 31)].each do |g|
      assert_equal g, fromEthiopicToGregorian(*to_ethiopic_array(g))
    end
  end

  def test_round_trip_before_the_era
    g = Date.new(1, 1, 1, Date::GREGORIAN)
    (g...(g + 3000)).each do |d|
      eth = to_ethiopic_array(d)
      assert_equal reference_ethiopic(d.jd), eth, "for #{d}"
      assert_equal d, fromEthiopicToGregorian(*eth), "for #{d}"
    end
  end

  def test_year_zero_is_the_year_before_year_one
    assert_equal fromEthiopicToGregorian(1, 1, 1) - 365, fromEthiopicToGregorian(0, 1, 1)
  end

  def test_to_gregorian_parses_day_month_year
    assert_equal Date.new(2026, 11, 28), to_gregorian("19/3/2019")
    assert_equal Date.new(2026, 11, 28), to_gregorian("19/03/2019")
  end

  def test_to_gregorian_blank_input
    assert_nil to_gregorian(nil)
    assert_nil to_gregorian("")
    assert_nil to_gregorian("  ")
  end

  def test_ethiopic_date_format
    assert_equal "ህዳር 09, 2019", ethiopic_date_format("2019-3-9")
    assert_equal "ህዳር 09, 2019", ethiopic_date_format("2019-03-09")
    assert_equal "ጳጉሜ 05, 2016", ethiopic_date_format("2016-13-5")
    assert_equal "ጥር 21, 2004", ethiopic_date_format("2004-5-21")
  end

  def test_ethiopic_date_format_does_not_modify_frozen_input
    input = "2019-3-9".freeze
    ethiopic_date_format(input)
    assert_equal "2019-3-9", input
  end

  def test_format_of_conversion_output
    assert_equal "ህዳር 19, 2019", ethiopic_date_format(fromGregorianToEthiopic(2026, 11, 28))
  end

  def test_month_days_constant_not_mutated
    before = EthiopianDate::MonthDays.dup
    fromEthiopicToGregorian(2016, 6, 21) # in Gregorian leap year 2024
    fromEthiopicToGregorian(2015, 6, 21)
    assert_equal before, EthiopianDate::MonthDays
  end
end
