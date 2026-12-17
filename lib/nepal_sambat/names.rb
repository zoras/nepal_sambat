# frozen_string_literal: true

module NepalSambat
  module Names
    MONTHS_ROMAN = [
      "Kachhalā", "Thinlā", "Pohelā", "Sillā", "Chillā", "Chaulā",
      "Bachhalā", "Tachhalā", "Dillā", "Gunlā", "Yanlā", "Kaulā"
    ].freeze

    MONTHS_DEVANAGARI = %w[
      कछला थिंला पोहेला सिल्ला चिल्ला चौला
      बछला तछला दिल्ला गुंला ञला कौला
    ].freeze

    TITHIS_ROMAN = [
      "Pāru", "Dvitīyā", "Tṛtīyā", "Caturthī", "Pañcamī", "Ṣaṣṭhī",
      "Saptamī", "Aṣṭamī", "Navamī", "Daśamī", "Ekādaśī", "Dvādaśī",
      "Trayodaśī", "Caturdaśī"
    ].freeze

    TITHIS_DEVANAGARI = %w[
      पारु द्वितीया तृतीया चतुर्थी पञ्चमी षष्ठी सप्तमी
      अष्टमी नवमी दशमी एकादशी द्वादशी त्रयोदशी चतुर्दशी
    ].freeze

    ANALA_ROMAN = "Analā"
    ANALA_DEVANAGARI = "अनला"
    PUNHI_ROMAN = "Punhi"
    PUNHI_DEVANAGARI = "पुन्हि"
    AMAI_ROMAN = "Āmai"
    AMAI_DEVANAGARI = "आमै"
    THWA_ROMAN = "Thwa"
    THWA_DEVANAGARI = "थ्व"
    GA_ROMAN = "Gā"
    GA_DEVANAGARI = "गा"
    DEVANAGARI_DIGITS = "०१२३४५६७८९"
    WEEKDAYS = %i[sunday monday tuesday wednesday thursday friday saturday].freeze

    module_function

    def roman_month(index)
      MONTHS_ROMAN.fetch(index - 1)
    end

    def devanagari_month(index)
      MONTHS_DEVANAGARI.fetch(index - 1)
    end

    def tithi_name(paksha, tithi, script: :roman)
      if tithi == 15
        full_moon = paksha == :thwa
        return full_moon ? PUNHI_ROMAN : AMAI_ROMAN if script == :roman

        return full_moon ? PUNHI_DEVANAGARI : AMAI_DEVANAGARI
      end

      list = script == :roman ? TITHIS_ROMAN : TITHIS_DEVANAGARI
      list.fetch(tithi - 1)
    end

    def paksha_name(paksha, script: :roman)
      if script == :roman
        paksha == :thwa ? THWA_ROMAN : GA_ROMAN
      else
        paksha == :thwa ? THWA_DEVANAGARI : GA_DEVANAGARI
      end
    end

    def devanagari_digits(value)
      value.to_s.tr("0-9", DEVANAGARI_DIGITS)
    end
  end
end
