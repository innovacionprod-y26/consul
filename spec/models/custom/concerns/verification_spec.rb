require "rails_helper"

describe Verification do
  describe "#verification_email_sent?" do
    it "is always true, even without email_verification_token" do
      expect(build(:user, email_verification_token: nil).verification_email_sent?).to be true
    end
  end

  describe "#verification_sms_sent?" do
    it "is always true, even without unconfirmed_phone and sms_confirmation_code" do
      user = build(:user, unconfirmed_phone: nil, sms_confirmation_code: nil)

      expect(user.verification_sms_sent?).to be true
    end
  end

  describe "#verification_letter_sent?" do
    it "is always true, even without letter_requested_at and letter_verification_code" do
      user = build(:user, letter_requested_at: nil, letter_verification_code: nil)

      expect(user.verification_letter_sent?).to be true
    end
  end

  describe "#sms_verified?" do
    it "is always true, even without confirmed_phone" do
      expect(build(:user, confirmed_phone: nil).sms_verified?).to be true
    end
  end

  describe "#level_two_verified?" do
    it "is true if manually set" do
      expect(build(:user, level_two_verified_at: Time.current).level_two_verified?).to be true
    end

    it "is true if residence_verified_at is present, even without confirmed_phone" do
      user = build(:user, residence_verified_at: Time.current, confirmed_phone: nil)

      expect(user.level_two_verified?).to be true
    end

    it "is false without residence_verified_at nor level_two_verified_at" do
      user = build(:user, residence_verified_at: nil, level_two_verified_at: nil)

      expect(user.level_two_verified?).to be false
    end
  end
end
