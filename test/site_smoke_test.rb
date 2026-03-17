require "minitest/autorun"
require "capybara/minitest"
require "rack"

class SiteSmokeTest < Minitest::Test
  include Capybara::DSL
  include Capybara::Minitest::Assertions

  PHONE = "5511937749320"
  GENERAL_MESSAGE = "Olá! Encontrei seu site e gostaria de obter mais informações sobre o atendimento psicológico."
  TITLE_FONT_FAMILY = "Playfair+Display"
  TEXT_FONT_FAMILY = "Montserrat"
  HERO_IMAGE = "https://katharinamoraes.com.br/wp-content/uploads/2026/03/AnyConv.com__WhatsApp-Image-2026-03-13-at-18.12.45-scaled.webp"
  PROCESS_IMAGE = "https://katharinamoraes.com.br/wp-content/uploads/2026/03/WhatsApp-Image-2026-03-13-at-18.12.50-1-2.jpeg"
  ABOUT_IMAGE = "https://katharinamoraes.com.br/wp-content/uploads/2026/03/WhatsApp-Image-2026-03-13-at-18.12.47-2-scaled.jpeg"
  CONTACT_IMAGE = "https://katharinamoraes.com.br/wp-content/uploads/2026/03/WhatsApp-Image-2026-03-13-at-18.12.46-1-scaled.jpeg"
  PRESENTIAL_SERVICE_IMAGE = "https://katharinamoraes.com.br/wp-content/uploads/2026/03/WhatsApp-Image-2026-03-13-at-18.12.50-2-2.jpeg"
  ONLINE_SERVICE_IMAGE = "https://katharinamoraes.com.br/wp-content/uploads/2026/03/WhatsApp-Image-2026-03-13-at-18.12.49-2.jpeg"
  BARIATRIC_SERVICE_IMAGE = "https://katharinamoraes.com.br/wp-content/uploads/2026/03/WhatsApp-Image-2026-03-13-at-18.12.46-1-2.jpeg"

  Capybara.app = Rack::Builder.new do
    use Rack::Static, urls: ["/assets"], root: File.expand_path("..", __dir__)
    run Rack::Files.new(File.expand_path("..", __dir__))
  end

  def teardown
    Capybara.reset_sessions!
    Capybara.use_default_driver
  end

  def test_homepage_renders_key_sections_and_ctas
    visit "/index.html"

    assert_text "Psicoterapia para adultos baseada em evidências científicas"
    assert_selector "section#processo"
    assert_selector "section#sobre"
    assert_selector "section#servicos"
    assert_selector "section#duvidas"
    assert_selector "section#contato"

    assert_link "Agendar consulta", href: whatsapp_link(GENERAL_MESSAGE)
    assert_link "Agendar presencial", href: whatsapp_link("Olá! Encontrei seu site e gostaria de obter mais informações sobre a psicoterapia presencial")
    assert_link "Agendar online", href: whatsapp_link("Olá! Encontrei seu site e gostaria de obter mais informações sobre a psicoterapia online")
    assert_link "Agendar bariátrica", href: whatsapp_link("Olá! Encontrei seu site e gostaria de obter mais informações sobre a avaliação psicológica e o acompanhamento para cirurgia bariátrica.")
  end

  def test_faq_and_contact_elements_exist
    visit "/index.html"

    assert_selector "[data-accordion-trigger]", minimum: 8
    assert_selector "iframe[title='Mapa da clínica em Moema']"
    assert_text "Atendimento online"
    assert_text "Atendimento presencial em São Paulo"
    assert_text "Falar pelo WhatsApp"
  end

  def test_page_loads_playfair_display_and_montserrat_from_google_fonts
    visit "/index.html"

    assert_selector "link[href*='family=#{TITLE_FONT_FAMILY}']",
      visible: false
    assert_selector "link[href*='family=#{TEXT_FONT_FAMILY}']",
      visible: false
    assert_no_selector "link[href*='family=Inter']",
      visible: false
    assert_no_selector "link[href*='family=Cormorant+Garamond']",
      visible: false
    assert_no_selector "link[href*='family=Manrope']",
      visible: false
  end

  def test_key_sections_use_real_profile_images
    visit "/index.html"

    assert_selector "img[src='#{HERO_IMAGE}']"
    assert_selector "img[src='#{PROCESS_IMAGE}']"
    assert_selector "img[src='#{ABOUT_IMAGE}']"
    assert_selector "img[src='#{CONTACT_IMAGE}']"
    assert_selector "img[src='#{PRESENTIAL_SERVICE_IMAGE}']"
    assert_selector "img[src='#{ONLINE_SERVICE_IMAGE}']"
    assert_selector "img[src='#{BARIATRIC_SERVICE_IMAGE}']"
  end

  private

  def whatsapp_link(message)
    encoded_message = Rack::Utils.escape(message).gsub("+", "%20")
    "https://api.whatsapp.com/send?phone=#{PHONE}&text=#{encoded_message}"
  end
end
