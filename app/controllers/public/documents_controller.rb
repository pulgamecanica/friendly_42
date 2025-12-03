module Public
  class DocumentsController < BaseController
    def index
      @documents = Document.published.roots.order(created_at: :desc)
    end

    def show
      @document = Document.friendly.find(params[:id])

      unless @document.published?
        flash[:alert] = "This document is not available."
        redirect_to documents_path
      end
    end
  end
end
