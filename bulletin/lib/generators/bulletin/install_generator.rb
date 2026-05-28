# frozen_string_literal: true

require "rails/generators"

module Bulletin
  module Generators
    class InstallGenerator < Rails::Generators::Base
      source_root File.expand_path("templates", __dir__)

      desc "Creates a Bulletin initializer in the host application."

      def copy_initializer
        template "bulletin.rb", "config/initializers/bulletin.rb"
      end

      def show_post_install
        say ""
        say "Bulletin installed.", :green
        say "  1. Run `bin/rails db:migrate` to create its tables."
        say "  2. Mount it in config/routes.rb:  mount Bulletin::Engine => \"/bulletin\""
      end
    end
  end
end
