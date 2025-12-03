module Authenticated
  class DocumentsController < BaseController
    before_action :set_document, only: [:show, :edit, :update, :destroy, :publish, :unpublish]

    def index
      @documents = policy_scope(Document).roots.order(created_at: :desc)
    end

    def show
      authorize @document
    end

    def new
      @document = Document.new(type: document_type_param)
      authorize @document
    end

    def create
      @document = current_user.documents.build(document_params)
      authorize @document

      if @document.save
        flash[:notice] = "#{@document.type.humanize} created successfully."
        redirect_to [:authenticated, @document]
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      authorize @document
    end

    def update
      authorize @document

      if @document.update(document_params)
        flash[:notice] = "Document updated successfully."
        redirect_to [:authenticated, @document]
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      authorize @document
      @document.destroy

      flash[:notice] = "Document deleted successfully."
      redirect_to authenticated_documents_path
    end

    def publish
      authorize @document, :publish?

      if @document.publish!
        flash[:notice] = "Document published successfully."
      else
        flash[:alert] = "Failed to publish document."
      end

      redirect_to [:authenticated, @document]
    end

    def unpublish
      authorize @document, :publish?

      if @document.unpublish!
        flash[:notice] = "Document unpublished successfully."
      else
        flash[:alert] = "Failed to unpublish document."
      end

      redirect_to [:authenticated, @document]
    end

    private

    def set_document
      @document = Document.friendly.find(params[:id])
    end

    def document_params
      params.require(:document).permit(:type, :title, :description, :published, :parent_id, :tag_list)
    end

    def document_type_param
      params[:type] || params.dig(:document, :type) || 'PageDocument'
    end
  end
end
