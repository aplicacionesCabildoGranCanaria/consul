class ContactController < ApplicationController
    invisible_captcha only: [:create], honeypot: :spam_bot

    skip_authorization_check

    def new
    end
  
    def create
      email = params[:email].to_s.strip
      subject = params[:subject].to_s.strip.gsub(/[\r\n]/, ' ')
      body = params[:summary].to_s

      unless email.match?(URI::MailTo::EMAIL_REGEXP)
        flash.now[:alert] = t("contact.form.invalid_email")
        return render :new
      end

      if email.present? && subject.present? && body.present?
        ContactMailerJob.perform_later(email, subject, body, I18n.locale)
        redirect_to new_contact_path, notice: t("contact.success")
      else
        flash.now[:alert] = t("contact.errors.missing_fields")
        render :new
      end
    end

    def create
      @email = params[:email].to_s.strip
      @subject = params[:subject].to_s.strip.gsub(/[\r\n]/, " ")
      @summary = params[:summary].to_s

      @contact_errors = {}

      unless @email.match?(URI::MailTo::EMAIL_REGEXP)
        @contact_errors[:email] = if @email.blank?
                                    t("contact.errors.missing_fields")
                                  else
                                    t("contact.form.invalid_email")
                                  end
      end

      if @subject.blank?
        @contact_errors[:subject] = t("contact.errors.missing_fields")
      end

      if @summary.blank?
        @contact_errors[:summary] = t("contact.errors.missing_fields")
      end

      if @contact_errors.any?
        flash.now[:alert] = @contact_errors[:email] ||
                            t("contact.errors.missing_fields")

        return render :new, status: :unprocessable_entity
      end

      ContactMailerJob.perform_later(
        @email,
        @subject,
        @summary,
        I18n.locale
      )

      redirect_to new_contact_path, notice: t("contact.success")
    end
end
