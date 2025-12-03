module Authenticated
  class BlocksController < BaseController
    before_action :set_block, only: [:show, :edit, :update, :destroy]

    def index
      @blocks = policy_scope(Block).where(creatable: true).order(created_at: :desc)
    end

    def show
      authorize @block
    end

    def new
      @block = Block.new(type: block_type_param)
      authorize @block
    end

    def create
      @block = Block.new(block_params)
      authorize @block

      if @block.save
        flash[:notice] = "#{@block.type.humanize} created successfully."
        redirect_to [:authenticated, @block]
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      authorize @block
    end

    def update
      authorize @block

      if @block.update(block_params)
        flash[:notice] = "Block updated successfully."
        redirect_to [:authenticated, @block]
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      authorize @block
      @block.destroy

      flash[:notice] = "Block deleted successfully."
      redirect_to authenticated_blocks_path
    end

    private

    def set_block
      @block = Block.find(params[:id])
    end

    def block_params
      params.require(:block).permit(:type, :data, :settings, :parent_id)
    end

    def block_type_param
      params[:type] || params.dig(:block, :type) || 'MarkdownBlock'
    end
  end
end
