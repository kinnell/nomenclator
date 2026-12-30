# frozen_string_literal: true

require "active_record"

ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")
ActiveRecord::Schema.verbose = false

ActiveRecord::Schema.define do
  create_table :people do |table|
    table.string :first_name
    table.string :middle_name
    table.string :last_name
    table.string :name_suffix
  end

  create_table :accounts do |table|
    table.string :owner_fname
    table.string :owner_lname
    table.string :owner_suffix
    table.string :billing_first
    table.string :billing_last
  end
end
