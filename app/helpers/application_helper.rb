module ApplicationHelper
  def money(amount, currency = nil)
    number = number_to_currency(amount || 0, unit: "", separator: ",", delimiter: " ", precision: 2)
    code = currency.respond_to?(:code) ? currency.code : currency.to_s
    code.present? ? "#{number} #{code}" : number
  end

  def ru_date(date)
    return "" unless date
    l(date, format: :default)
  rescue I18n::MissingTranslationData
    date.strftime("%d.%m.%Y")
  end

  def month_name(date)
    return "" unless date
    I18n.l(date, format: "%B %Y")
  rescue I18n::MissingTranslationData
    date.strftime("%m.%Y")
  end

  def nav_link(label, path, icon: nil)
    active = current_page?(path)
    cls = "nav-item#{active ? ' active' : ''}"
    link_to path, class: cls do
      parts = []
      parts << content_tag(:span, icon, class: "nav-icon") if icon
      parts << content_tag(:span, label)
      safe_join(parts)
    end
  end

  def bool_badge(value, true_text: "Да", false_text: "Нет")
    if value
      content_tag(:span, true_text, class: "badge green")
    else
      content_tag(:span, false_text, class: "badge")
    end
  end
end
