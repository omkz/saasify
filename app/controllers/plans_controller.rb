class PlansController < ApplicationController
  def index
    @plans = Plan.all.order(:amount)
  end
end
