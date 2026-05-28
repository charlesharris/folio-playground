# frozen_string_literal: true

module Bulletin
  class IssuesController < ApplicationController
    before_action :set_issue, only: %i[show resolve mute reopen]

    def index
      @issues = Issue.recent
      @issues = @issues.where(kind: params[:kind]) if params[:kind].present?
      @issues = @issues.where(status: params[:status]) if params[:status].present?
      @kinds  = Issue.distinct.pluck(:kind).compact.sort
    end

    def show
      @occurrences = @issue.occurrences.order(created_at: :desc).limit(Bulletin.config.occurrence_cap)
    end

    def resolve
      @issue.resolve!
      redirect_back fallback_location: issues_path, notice: "Issue resolved."
    end

    def mute
      @issue.mute!
      redirect_back fallback_location: issues_path, notice: "Issue muted."
    end

    def reopen
      @issue.reopen!
      redirect_back fallback_location: issues_path, notice: "Issue reopened."
    end

    private

    def set_issue
      @issue = Issue.find(params[:id])
    end
  end
end
