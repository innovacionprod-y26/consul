require "rails_helper"

describe "Subscriptions (Málaga)" do
  let(:user) { create(:user, subscriptions_token: SecureRandom.base58(32)) }

  scenario "Render content in the user's preferred locale" do
    user.update!(locale: "es")
    visit edit_subscriptions_path(token: user.subscriptions_token)

    expect(page).to have_content "Notificaciones"
    expect(page).to have_field "Recibir un email cuando alguien comenta en mis Iniciativas Populares " \
                               "o Propuestas Ciudadanas", type: :checkbox
    expect(page).to have_field "Recibir un email cuando alguien contesta a mis comentarios", type: :checkbox
    expect(page).to have_field "Recibir emails con información interesante sobre la web", type: :checkbox
    expect(page).to have_field "Recibir resumen de notificaciones sobre Iniciativas Populares",
                               type: :checkbox
    expect(page).to have_field "Recibir emails con mensajes privados", type: :checkbox
    expect(page).to have_button "Guardar cambios"
  end
end
