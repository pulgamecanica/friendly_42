module Public
  class LikesController < BaseController
    before_action :set_likeable

    def create
      @like = @likeable.likes.build(user: current_or_anonymous_user)

      if @like.save
        # Track anonymous likes in session for unlike capability
        if current_user.nil?
          session[:anonymous_like_ids] ||= []
          session[:anonymous_like_ids] << @like.id
        end

        flash[:notice] = "Liked successfully."
      else
        flash[:alert] = "You have already liked this."
      end

      redirect_back(fallback_location: documents_path)
    end

    def destroy
      @like = @likeable.likes.find(params[:id])

      # Allow deletion if: user owns the like OR like is anonymous and user confirms
      if can_delete_like?(@like)
        @like.destroy
        flash[:notice] = "Unliked successfully."
      else
        flash[:alert] = "You cannot unlike this."
      end

      redirect_back(fallback_location: documents_path)
    end

    private

    def set_likeable
      if params[:document_id]
        @likeable = Document.friendly.find(params[:document_id])
      elsif params[:block_id]
        @likeable = Block.find(params[:block_id])
      end
    end

    def can_delete_like?(like)
      # Authenticated user owns the like
      return true if current_user && like.user_id == current_user.id

      # Anonymous like - allow deletion with session verification
      current_user.nil? && session[:anonymous_like_ids]&.include?(like.id)
    end
  end
end
