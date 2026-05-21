module ApplicationHelper
  def money(cents, currency = "USD")
    return "—" if cents.nil?
    sign = cents.negative? ? "-" : ""
    dollars = cents.abs / 100.0
    "#{sign}#{currency} #{format('%.2f', dollars)}"
  end

  def status_badge(status)
    color = {
      "draft"   => "#888",
      "sent"    => "#2563eb",
      "paid"    => "#16a34a",
      "overdue" => "#dc2626",
      "void"    => "#6b7280"
    }.fetch(status, "#444")
    tag.span(status, style: "background:#{color};color:white;padding:2px 8px;border-radius:999px;font-size:11px;text-transform:uppercase;letter-spacing:0.05em;")
  end

  def flash_messages
    safe_join(flash.map { |type, msg| tag.div(msg, class: "flash flash-#{type}") })
  end
end
