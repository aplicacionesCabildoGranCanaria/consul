if Object.const_defined?('NewGoogleRecaptcha')
  NewGoogleRecaptcha.setup do |config|
    config.site_key   = "***REMOVED***"
    config.secret_key = "***REMOVED***"
    config.minimum_score = 0.5
  end
end
