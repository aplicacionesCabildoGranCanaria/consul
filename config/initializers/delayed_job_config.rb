if Rails.env.local?
  Delayed::Worker.delay_jobs = false
elsif Rails.application.secrets.delay_jobs.nil?
  Delayed::Worker.delay_jobs = true
else
  Delayed::Worker.delay_jobs = Rails.application.secrets.delay_jobs
end

Delayed::Worker.destroy_failed_jobs = false
Delayed::Worker.sleep_delay = 2
Delayed::Worker.max_attempts = 3
Delayed::Worker.max_run_time = 1500.minutes
Delayed::Worker.read_ahead = 10
Delayed::Worker.default_queue_name = "default"
Delayed::Worker.raise_signal_exceptions = :term
# Delayed Job logs to STDOUT and a daily rotating file.
delayed_stdout_logger = ActiveSupport::Logger.new($stdout)
delayed_stdout_logger.formatter = Logger::Formatter.new

delayed_file_logger = ActiveSupport::Logger.new(
  Rails.root.join("log", "delayed_job.log").to_s,
  "daily"
)
delayed_file_logger.formatter = Logger::Formatter.new

Delayed::Worker.logger = ActiveSupport::BroadcastLogger.new(
  delayed_stdout_logger,
  delayed_file_logger
)

Delayed::Worker.logger.level = ENV.fetch("RAILS_LOG_LEVEL", "warn").downcase.to_sym

class ApartmentDelayedJobPlugin < Delayed::Plugin
  callbacks do |lifecycle|
    lifecycle.before(:enqueue) { |job| job.tenant = Tenant.current_schema }

    lifecycle.around(:perform) do |worker, job, *args, &block|
      Tenant.switch(job.tenant) { block.call(worker, job, *args) }
    end
  end
end

Delayed::Worker.plugins << ApartmentDelayedJobPlugin
