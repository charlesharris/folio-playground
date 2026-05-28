# frozen_string_literal: true

class CreateBulletinTables < ActiveRecord::Migration[7.1]
  def change
    create_table :bulletin_issues do |t|
      t.string   :fingerprint, null: false
      t.string   :kind
      t.string   :base_class
      t.text     :associations
      t.string   :controller
      t.string   :action
      t.text     :advice
      t.integer  :status, null: false, default: 0
      t.datetime :resolved_at
      t.datetime :muted_until
      t.integer  :occurrence_count, null: false, default: 0
      t.datetime :first_seen_at
      t.datetime :last_seen_at
      t.timestamps
    end
    add_index :bulletin_issues, :fingerprint, unique: true
    add_index :bulletin_issues, :last_seen_at
    add_index :bulletin_issues, :status

    create_table :bulletin_occurrences do |t|
      t.references :bulletin_issue, null: false, foreign_key: true, index: false
      t.string   :controller
      t.string   :action
      t.string   :path
      t.string   :request_id
      t.text     :backtrace
      t.datetime :created_at, null: false
    end
    add_index :bulletin_occurrences, %i[bulletin_issue_id created_at]
  end
end
