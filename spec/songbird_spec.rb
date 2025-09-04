# frozen_string_literal: true

RSpec.describe Songbird do
  it "has a version number" do
    expect(Songbird::VERSION).not_to be nil
  end

  it "provides SQL generation functionality" do
    expect(Songbird).to respond_to(:generate_sql)
  end

end
