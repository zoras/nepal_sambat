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

    # Unicode Newa (Prachalit), the encoded Newar script.
    MONTHS_RANJANA = %w[
      𑐎𑐕𑐮𑐵 𑐠𑐶𑑄𑐮𑐵 𑐥𑑂𑐰𑑃𑐴𑐾𑐮𑐵 𑐳𑐶𑐮𑐵 𑐔𑐶𑐮𑐵 𑐔𑑁𑐮𑐵
      𑐧𑐕𑐮𑐵 𑐟𑐕𑐮𑐵 𑐡𑐶𑐮𑐵 𑐐𑐸𑑄𑐮𑐵 𑐫𑑄𑐮𑐵 𑐎𑑁𑐮𑐵
    ].freeze

    TITHIS_RANJANA = %w[
      𑐥𑐵𑐬𑐸 𑐡𑑂𑐰𑐶𑐟𑐷𑐫𑐵 𑐟𑐺𑐟𑐷𑐫𑐵 𑐔𑐟𑐸𑐬𑑂𑐠𑐷 𑐥𑐘𑑂𑐔𑐩𑐷 𑐲𑐲𑑂𑐛𑐷 𑐳𑐥𑑂𑐟𑐩𑐷
      𑐀𑐲𑑂𑐚𑐩𑐷 𑐣𑐰𑐩𑐷 𑐡𑐱𑐩𑐷 𑐊𑐎𑐵𑐡𑐱𑐷 𑐡𑑂𑐰𑐵𑐡𑐱𑐷 𑐟𑑂𑐬𑐫𑑀𑐡𑐱𑐷 𑐔𑐟𑐸𑐬𑑂𑐡𑐱𑐷
    ].freeze

    ANALA_ROMAN = "Analā"
    ANALA_DEVANAGARI = "अनला"
    ANALA_RANJANA = "𑐀𑐣𑐮𑐵"
    PUNHI_ROMAN = "Punhi"
    PUNHI_DEVANAGARI = "पुन्हि"
    PUNHI_RANJANA = "𑐥𑐸𑐣𑑂𑐴𑐶"
    AMAI_ROMAN = "Āmai"
    AMAI_DEVANAGARI = "आमै"
    AMAI_RANJANA = "𑐁𑐩𑐿"
    THWA_ROMAN = "Thwa"
    THWA_DEVANAGARI = "थ्व"
    THWA_RANJANA = "𑐠𑑂𑐰𑑅"
    GA_ROMAN = "Gā"
    GA_DEVANAGARI = "गा"
    GA_RANJANA = "𑐐𑐵𑑅"
    ERA_DEVANAGARI = "ने.सं."
    ERA_RANJANA = "𑐣𑐾.𑐳𑑄"
    DEVANAGARI_DIGITS = "०१२३४५६७८९"
    RANJANA_DIGITS = "𑑐𑑑𑑒𑑓𑑔𑑕𑑖𑑗𑑘𑑙"
    WEEKDAYS = %i[sunday monday tuesday wednesday thursday friday saturday].freeze

    module_function

    def month(index, script)
      list(script, MONTHS_ROMAN, MONTHS_DEVANAGARI, MONTHS_RANJANA).fetch(index - 1)
    end

    def anala(script)
      list(script, ANALA_ROMAN, ANALA_DEVANAGARI, ANALA_RANJANA)
    end

    def tithi_name(paksha, tithi, script: :roman)
      if tithi == 15
        roman, devanagari, ranjana = if paksha == :thwa
          [PUNHI_ROMAN, PUNHI_DEVANAGARI, PUNHI_RANJANA]
        else
          [AMAI_ROMAN, AMAI_DEVANAGARI, AMAI_RANJANA]
        end
        return list(script, roman, devanagari, ranjana)
      end

      list(script, TITHIS_ROMAN, TITHIS_DEVANAGARI, TITHIS_RANJANA).fetch(tithi - 1)
    end

    def paksha_name(paksha, script: :roman)
      roman, devanagari, ranjana = if paksha == :thwa
        [THWA_ROMAN, THWA_DEVANAGARI, THWA_RANJANA]
      else
        [GA_ROMAN, GA_DEVANAGARI, GA_RANJANA]
      end
      list(script, roman, devanagari, ranjana)
    end

    def digits(value, script)
      alphabet = script == :ranjana ? RANJANA_DIGITS : DEVANAGARI_DIGITS
      fail ArgumentError, "unknown script #{script.inspect}" unless script == :devanagari || script == :ranjana

      value.to_s.tr("0-9", alphabet)
    end

    def devanagari_digits(value)
      digits(value, :devanagari)
    end

    def list(script, roman, devanagari, ranjana)
      case script
      when :roman then roman
      when :devanagari then devanagari
      when :ranjana then ranjana
      else fail ArgumentError, "unknown script #{script.inspect}"
      end
    end
    private_class_method :list
  end
end
