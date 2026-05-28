# frozen_string_literal: true

module Bulletin
  class ApplicationRecord < ::ActiveRecord::Base
    self.abstract_class = true
  end
end
