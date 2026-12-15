require "rails_helper"
require "cancan/matchers"

describe Abilities::Administrator do
  subject(:ability) { Ability.new(administrator.user) }

  let(:administrator) { create(:administrator) }
  let(:other_user) { create(:user) }
  let(:proposal) { create(:proposal, author: administrator.user) }
  let(:other_user_proposal) { create(:proposal, author: other_user) }
  let(:legislation_proposal) { create(:legislation_proposal, author: administrator.user) }
  let(:current_poll) { create(:poll) }

  it "cannot hide its own proposal (custom behavior)", :consul do
    should_not be_able_to(:hide, proposal)
  end

  describe "Legislation::Proposal flag/unflag (custom: admin can manage)" do
    it { should be_able_to(:flag, legislation_proposal) }
    it { should be_able_to(:unflag, legislation_proposal) }
    it { should be_able_to(:manage, legislation_proposal) }
  end

  describe "comment_as_administrator on Poll (custom: not allowed)" do
    it { should_not be_able_to(:comment_as_administrator, current_poll) }
    it { should_not be_able_to(:comment_as_moderator, current_poll) }
  end
end