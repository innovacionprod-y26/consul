load Rails.root.join("app", "models", "concerns", "verification.rb")

module Verification
  # Malaga does not use SMS, email or letter verification: these checks are always satisfied.
  def verification_email_sent?
    true
  end

  def verification_sms_sent?
    true
  end

  def verification_letter_sent?
    true
  end

  def sms_verified?
    true
  end
end
