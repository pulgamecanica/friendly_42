module Public
  class CommentsController < BaseController
    before_action :set_commentable

    def index
      @comments = @commentable.comments.order(created_at: :desc)
    end

    def create
      @comment = @commentable.comments.build(comment_params)
      @comment.user = current_or_anonymous_user
      @comment.anonymous = current_user.nil?

      if @comment.save
        # Track anonymous comments in session for deletion capability
        if @comment.anonymous?
          session[:anonymous_comment_ids] ||= []
          session[:anonymous_comment_ids] << @comment.id
        end

        flash[:notice] = "Comment added successfully."
      else
        flash[:alert] = "Failed to add comment: #{@comment.errors.full_messages.join(', ')}"
      end

      redirect_back(fallback_location: documents_path)
    end

    def destroy
      @comment = @commentable.comments.find(params[:id])

      # Allow deletion if: user owns the comment OR comment is anonymous and user confirms
      if can_delete_comment?(@comment)
        @comment.destroy
        flash[:notice] = "Comment deleted successfully."
      else
        flash[:alert] = "You cannot delete this comment."
      end

      redirect_back(fallback_location: documents_path)
    end

    private

    def set_commentable
      if params[:document_id]
        @commentable = Document.friendly.find(params[:document_id])
      elsif params[:block_id]
        @commentable = Block.find(params[:block_id])
      end
    end

    def comment_params
      params.require(:comment).permit(:content)
    end

    def can_delete_comment?(comment)
      # Authenticated user owns the comment
      return true if current_user && comment.user_id == current_user.id

      # Anonymous comment - allow deletion with session verification
      # (In practice, you'd verify via session token stored when comment was created)
      comment.anonymous? && session[:anonymous_comment_ids]&.include?(comment.id)
    end
  end
end
