ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # If you're using Mongoid instead of ActiveRecord, do not use transactional tests.
    self.use_transactional_tests = false

    # Add more helper methods to be used by all tests here...
  end
end
