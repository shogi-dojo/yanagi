# frozen_string_literal: true

require_relative "test_helper"
require "yaml"

# The compiled rules are exactly what data/*.yml says.
class PolicyDataTest < Minitest::Test
  %w[mora combinatorial exonyms exceptions].each do |name|
    define_method("test_#{name}_matches_its_yaml") do
      path = File.expand_path("../data/#{name}.yml", __dir__)
      rules = YAML.safe_load_file(path, permitted_classes: [Symbol], symbolize_names: true)
      assert_equal rules, Yanagi::PolicyData.const_get(name.upcase), "run `rake policy:generate`"
    end
  end
end
