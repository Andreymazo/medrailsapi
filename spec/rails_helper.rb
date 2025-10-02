# require 'spec_helper'
# ENV['RAILS_ENV'] ||= 'test'
# require_relative '../config/environment'
# abort("The Rails environment is running in production mode!") if Rails.env.production?

# require 'rspec/rails'

# begin
#   ActiveRecord::Migration.maintain_test_schema!
# rescue ActiveRecord::PendingMigrationError => e
#   abort(e.to_s.strip)
# end

# RSpec.configure do |config|
#   config.include FactoryBot::Syntax::Methods

#   # Use transactional fixtures for faster tests
#   config.use_transactional_fixtures = true

#   # DatabaseCleaner strategy: use transactions to maintain a clean test environment
#   config.before(:suite) do
#     DatabaseCleaner.strategy = :transaction
#     DatabaseCleaner.clean_with(:truncation)
#   end

#   # Clean the database between each example (test)
#   config.around(:each) do |example|
#     DatabaseCleaner.cleaning do
#       example.run
#     end
#   end

#   # Filter lines from Rails and FactoryBot gems in backtraces.
#   config.filter_rails_from_backtrace!
#   config.filter_gems_from_backtrace('factory_bot_rails')

#   # Options to ignore certain files or directories when running tests.
#   # config.ignore_leading_underscore = true # Remove this line
# end






 require 'spec_helper'
   ENV['RAILS_ENV'] ||= 'test'
   require_relative '../config/environment'
   abort("The Rails environment is running in production mode!") if Rails.env.production?

   require 'rspec/rails'

   begin
     ActiveRecord::Migration.maintain_test_schema!
   rescue ActiveRecord::PendingMigrationError => e
     abort(e.to_s.strip)
   end

   RSpec.configure do |config|
     config.include FactoryBot::Syntax::Methods

     # Use transactional fixtures for faster tests
     config.use_transactional_fixtures = true

     # DatabaseCleaner strategy: use transactions to maintain a clean test environment
     config.before(:suite) do
       DatabaseCleaner.strategy = :transaction
       DatabaseCleaner.clean_with(:truncation)
     end

     # Clean the database between each example (test)
     config.around(:each) do |example|
       DatabaseCleaner.cleaning do
         example.run
       end
     end

     # Filter lines from Rails and FactoryBot gems in backtraces.
     config.filter_rails_from_backtrace!
     config.filter_gems_from_backtrace('factory_bot_rails')
   end










# require 'spec_helper'
#    ENV['RAILS_ENV'] ||= 'test'
#    require_relative '../config/environment'

#    # Prevent database truncation if the environment is production
#    abort("The Rails environment is running in production mode!") if Rails.env.production?
   
#    require 'rspec/rails'
#    require 'factory_bot_rails'

#    # Add additional requires below this line. Rails is not loaded until this point!

#    # Requires supporting ruby files with custom matchers and macros, etc,
#    # in spec/support/ and its subdirectories.
#    Dir[Rails.root.join('spec', 'support', '**', '*.rb')].sort.each { |f| require f }

#    RSpec.configure do |config|
#      # Remove this line if you're not using ActiveRecord or ActiveRecord fixtures
#      config.fixture_path = "#{::Rails.root}/spec/fixtures"

#      # If you're not using ActiveRecord, or you'd prefer not to run each of your
#      # examples within a transaction, remove the following line or assign false
#      # instead of true.
#      config.use_transactional_fixtures = true

#      # See https://github.com/rails/rails/blob/master railties/lib/rails/test_help.rb
#      config.infer_spec_type_from_file_location!

#      # Filter lines from Rails gems in backtraces.
#      config.filter_rails_from_backtrace!
#      # arbitrary gems may also be filtered via:
#      # config.filter_gems_from_backtrace("gem name")

#      # Include FactoryBot for RSpec
#      config.include FactoryBot::Syntax::Methods

#      # Configure FactoryBot to use transactional fixtures
#      config.before(:each, type: :feature) do
#        driven_by :rack_test
#      end

#      config.before(:each, type: :system, js: true) do
#        driven_by :selenium, using: :chrome
#      end

#      # Configure FactoryBot to use transactional fixtures for system tests
#      config.before(:each, type: :system) do
#        DatabaseCleaner.clean_with(:truncation)
#      end

#      config.before(:each) do
#        DatabaseCleaner.strategy = :transaction
#      end

#       config.before(:each, js: true) do
#        DatabaseCleaner.strategy = :truncation
#      end

#       config.before(:each) do
#        DatabaseCleaner.start
#      end

#       config.after(:each) do
#        DatabaseCleaner.clean
#      end
#    end


# require 'spec_helper'
# ENV['RAILS_ENV'] ||= 'test'
# require_relative '../config/environment'

# # Prevent database truncation if the environment is production
# abort("The Rails environment is running in production mode!") if Rails.env.production?
# require 'rspec/rails'
# require 'capybara/rspec'

# RSpec.configure do |config|
#   config.fixture_path = "spec/fixtures"
#   config.use_transactional_fixtures = true

#   # Remove or comment out the following line if it exists
#   # config.action_controller.render_views = false

#   config.infer_spec_type_from_file_location!
  
#   config.include FactoryBot::Syntax::Methods

#   config.before(:each) do
#     DatabaseCleaner.strategy = :transaction
#   end

#   config.before(:each, js: true) do
#     DatabaseCleaner.strategy = :truncation
#   end

#   config.before(:each) do
#     DatabaseCleaner.start
#   end

#   config.after(:each) do
#     DatabaseCleaner.clean
#   end
# end
