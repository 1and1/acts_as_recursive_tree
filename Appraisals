# frozen_string_literal: true

appraise 'ar-80' do
  gem 'activerecord', '~> 8.0'
  gem 'activesupport', '~> 8.0'
end

appraise 'ar-81' do
  gem 'activerecord', '~> 8.1'
  gem 'activesupport', '~> 8.1'
end

appraise 'ar-next' do
  git 'https://github.com/rails/rails.git', branch: 'main' do
    gem 'activerecord'
    gem 'activesupport'
  end
end
