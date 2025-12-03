module Authenticated
  class CommentsController < BaseController
    before_action :set_comment, only: [:destroy]

    # Moderators can delete any comment (spam, abuse, etc.)
    def destroy
      authorize @comment
      @comment.destroy

      flash[:notice] = "Comment deleted by moderator."
      redirect_back(fallback_location: authenticated_documents_path)
    end

    private

    def set_comment
      @comment = Comment.find(params[:id])
    end
  end
end
