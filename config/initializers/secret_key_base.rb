# For production deploys (e.g. Cloud.ru) we rely on SECRET_KEY_BASE env.
# This avoids requiring Rails credentials/master key in container.
Rails.application.config.require_master_key = false if ENV["SECRET_KEY_BASE"].present?
