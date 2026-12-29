# frozen_string_literal: true

require 'spec_helper'

RSpec.describe 'Tree counter cache', type: :model do
  context 'with counter_cache: true' do
    let(:parent) { NodeWithCounterCache.create! }
    let!(:child) { parent.children.create! }

    it 'stores a count of direct children in children_count' do
      NodeWithCounterCache.create!(parent: child)

      expect([parent.reload.children_count, child.reload.children_count]).to eq([1, 1])
    end

    it 'decrements the count when a child is destroyed' do
      expect { child.destroy! }.to change { parent.reload.children_count }.from(1).to(0)
    end

    it 'updates both parents when a child moves' do
      new_parent = NodeWithCounterCache.create!
      child.update!(parent: new_parent)

      expect([parent.reload.children_count, new_parent.reload.children_count]).to eq([0, 1])
    end
  end

  context 'with a custom counter column' do
    let(:parent) { NodeWithCustomCounterCache.create! }

    before { parent.children.create! }

    it 'stores the count in the configured column' do
      expect(parent.reload).to have_attributes(direct_children_count: 1, children_count: 0)
    end

    it 'uses the cached count for children.size without querying the database' do
      children = parent.reload.children
      queries = []
      subscriber = ->(*args) { queries << args.last.fetch(:sql) }
      size = ActiveSupport::Notifications.subscribed(subscriber, 'sql.active_record') { children.size }
      expect(size: size, queries: queries).to eq(size: 1, queries: [])
    end
  end
end
