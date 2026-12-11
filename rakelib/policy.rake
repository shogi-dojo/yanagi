# frozen_string_literal: true

require "yaml"

# The policy rules are written by hand in data/*.yml and compiled into Ruby, so the gem reads
# no files of its own: it works inside a program compiled ahead of time (Spinel), which has no
# gem directory at run time. test/policy_data_test.rb fails when the two differ.
namespace :policy do
  desc "Regenerate lib/yanagi/policy_data.rb from data/*.yml"
  task :generate do
    tables = %w[mora combinatorial exonyms exceptions].map do |name|
      rules = YAML.safe_load_file("data/#{name}.yml", permitted_classes: [Symbol], symbolize_names: true) || {}
      entries = rules.map { |key, value| "      #{value ? "#{key.inspect} => #{value.inspect}" : key.inspect}" }
      open, close = rules.is_a?(Hash) ? %w[{ }] : %w[\[ \]]
      body = entries.empty? ? "#{open}#{close}" : "#{open}\n#{entries.join(",\n")}\n    #{close}"
      "    #{name.upcase} = #{body}.freeze\n"
    end
    File.write("lib/yanagi/policy_data.rb", <<~RUBY)
      # frozen_string_literal: true

      # Generated from data/*.yml by `rake policy:generate`; edit those instead.
      module Yanagi
        module PolicyData
      #{tables.join("\n")}  end
      end
    RUBY
  end
end
