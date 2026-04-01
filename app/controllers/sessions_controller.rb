class SessionsController < ApplicationController
  def new
  end

  def create
    user = User.find_by(email: params[:email])
    if user&.authenticate(params[:password])
      session[:user_id] = user.id
      redirect_to root_path, notice: t("flash.signed_in")
    else
      flash.now[:alert] = t("sessions.errors.invalid")
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session.delete(:user_id)
    redirect_to sign_in_path, notice: t("flash.signed_out")
  end
end
