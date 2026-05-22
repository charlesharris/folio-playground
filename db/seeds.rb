return unless Rails.env.development?

puts "Seeding hotels, suppliers, invoices, line items, payments..."

Payment.delete_all
LineItem.delete_all
Invoice.delete_all
Supplier.delete_all
Hotel.delete_all

hotels = [
  { name: "The Grand Meridian",   code: "GMR-NYC", city: "New York",      country: "US", timezone: "America/New_York" },
  { name: "Seabreeze Resort",     code: "SBR-MIA", city: "Miami",         country: "US", timezone: "America/New_York" },
  { name: "Alpine Lodge",         code: "ALP-DEN", city: "Denver",        country: "US", timezone: "America/Denver" },
  { name: "Harborlight Inn",      code: "HRB-SFO", city: "San Francisco", country: "US", timezone: "America/Los_Angeles" }
].map { |attrs| Hotel.create!(attrs) }

suppliers = [
  { name: "Fresh Harvest Foods",   tax_id: "TX-1001", email: "ap@freshharvest.example",    category: "food_beverage" },
  { name: "Crisp Linen Co.",       tax_id: "TX-1002", email: "billing@crisplinen.example", category: "linens" },
  { name: "BrightFix Maintenance", tax_id: "TX-1003", email: "invoices@brightfix.example", category: "maintenance" },
  { name: "Metro Utilities",       tax_id: "TX-1004", email: "ar@metroutil.example",       category: "utilities" },
  { name: "Sparkle Laundry",       tax_id: "TX-1005", email: "ap@sparkle.example",          category: "laundry" },
  { name: "Bliss Amenities",       tax_id: "TX-1006", email: "billing@blissamen.example",   category: "amenities", active: false },
  { name: "Psych Beverages",       tax_id: "TX-1007", email: "shawn@psych.example",   category: "food_beverage" },
  { name: "Psych Amenities",       tax_id: "TX-1008", email: "gus@psych.example",   category: "amenities" },
  { name: "Psych Laundry",         tax_id: "TX-1009", email: "henry@psych.example",   category: "laundry" }
].map { |attrs| Supplier.create!(attrs) }

CATALOG = {
  "food_beverage" => [
    ["Bulk produce delivery",    3_200, 0.08],
    ["Dairy weekly order",       1_850, 0.06],
    ["Beverage restock",         2_400, 0.10]
  ],
  "linens" => [
    ["King sheet sets (50)",     4_500, 0.075],
    ["Bath towel bundles (100)", 3_100, 0.075]
  ],
  "maintenance" => [
    ["HVAC service call",       18_500, 0.05],
    ["Plumbing repair",          9_200, 0.05]
  ],
  "utilities" => [
    ["Electricity (monthly)",  125_000, 0.0],
    ["Water (monthly)",         42_000, 0.0]
  ],
  "laundry" => [
    ["Daily linen service",      6_400, 0.05]
  ],
  "amenities" => [
    ["Toiletry restock",         2_750, 0.08]
  ]
}.freeze

invoice_counter = 0
hotels.each do |hotel|
  suppliers.sample(4).each do |supplier|
    2.times do
      invoice_counter += 1
      issued = rand(1..90).days.ago.to_date
      due = issued + rand(14..45).days

      invoice = Invoice.new(
        hotel: hotel,
        supplier: supplier,
        number: "INV-2026-#{invoice_counter.to_s.rjust(5, '0')}",
        status: "sent",
        currency: "USD",
        issue_date: issued,
        due_date: due,
        notes: "Auto-seeded sample invoice"
      )

      CATALOG.fetch(supplier.category, []).sample(rand(1..3)).each do |desc, unit_cents, tax_rate|
        invoice.line_items.build(
          description: desc,
          quantity: rand(1..6),
          unit_price_cents: unit_cents,
          tax_rate_bps: (tax_rate * 10_000).to_i
        )
      end

      next if invoice.line_items.empty?
      invoice.save!

      if rand < 0.4
        invoice.payments.create!(
          amount_cents: invoice.total_cents,
          paid_at: due - rand(0..10).days,
          payment_method: %w[ach wire card check].sample,
          reference: "PAY-#{SecureRandom.hex(4).upcase}"
        )
      end
    end
  end
end

puts "Done."
puts "  Hotels:    #{Hotel.count}"
puts "  Suppliers: #{Supplier.count}"
puts "  Invoices:  #{Invoice.count} (#{Invoice.paid.count} paid, #{Invoice.overdue.count} overdue)"
puts "  Payments:  #{Payment.count}"
