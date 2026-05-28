# frozen_string_literal: true

require "rails/engine"

module Bulletin
  class Engine < ::Rails::Engine
    isolate_namespace Bulletin

    # Run after Bullet has inserted its own middleware so Bullet::Rack exists in
    # the stack; insert_after places us inside it. If Bullet isn't loaded (e.g.
    # production, where it's typically a dev-only dependency), we no-op.
    initializer "bulletin.middleware", after: "bullet.add_middleware" do |app|
      app.middleware.insert_after Bullet::Rack, Bulletin::Middleware if defined?(Bullet::Rack)
    end

    # Let the host pick up the engine's migrations with a plain `rails db:migrate`,
    # without copying them. (A consumer can still run the install generator.)
    initializer "bulletin.migrations" do |app|
      next if app.root.to_s == root.to_s

      config.paths["db/migrate"].expanded.each do |expanded_path|
        app.config.paths["db/migrate"] << expanded_path
        ::ActiveRecord::Migrator.migrations_paths << expanded_path if defined?(::ActiveRecord::Migrator)
      end
    end
  end
end
