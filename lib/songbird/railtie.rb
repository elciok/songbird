# frozen_string_literal: true

require 'rails/railtie'

module Songbird
  class Railtie < Rails::Railtie
    rake_tasks do
      load File.expand_path('../tasks/songbird.rake', __dir__)
    end
  end
end