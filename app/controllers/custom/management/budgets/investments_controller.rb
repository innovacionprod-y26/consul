load Rails.root.join("app", "controllers", "management", "budgets", "investments_controller.rb")

class Management::Budgets::InvestmentsController
  private

    def allowed_params
      attributes = [:external_url, :heading_id, :tag_list, :organization_name, :category, :location,
                    image_attributes: image_attributes,
                    documents_attributes: document_attributes,
                    map_location_attributes: map_location_attributes]

      [*attributes, translation_params(Budget::Investment)]
    end
end
