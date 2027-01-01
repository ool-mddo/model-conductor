# frozen_string_literal: true

require_relative '../../lib/policy_manipulation/firewall_policy_patcher'

RSpec.describe ModelConductor::FirewallPolicyPatcher do
  let(:attr_key) { 'mddo-topology:l3-node-attributes' }
  let(:node) { { 'node-id' => 'fw1', attr_key => { 'node-type' => 'node', 'flag' => ['region=a'] } } }
  let(:topology_data) do
    { 'ietf-network:networks' => { 'network' => [{ 'network-id' => 'layer3', 'node' => [node] }] } }
  end

  def patch(node_patch)
    described_class.new(topology_data).patch_nodes('layer3', [node_patch.merge('node-id' => 'fw1')])
    node
  end

  it 'merges flags in the node attribute without removing existing flags' do
    patched = patch(attr_key => { 'firewall' => {}, 'flag' => ['firewall'] })

    expect(patched[attr_key]['flag']).to eq %w[region=a firewall]
    expect(patched[attr_key]['firewall']).to eq({})
    expect(patched).not_to have_key('flag')
  end

  context 'when the target node has no flag' do
    let(:node) { { 'node-id' => 'fw1', attr_key => { 'node-type' => 'node' } } }

    it 'adds flags of the patch' do
      expect(patch(attr_key => { 'flag' => ['firewall'] })[attr_key]['flag']).to eq ['firewall']
    end
  end

  it 'warns a patch which has no flag in the node attribute' do
    allow(ModelConductor.logger).to receive(:warn)
    patched = patch(attr_key => { 'firewall' => {} }, 'flag' => ['firewall'])

    expect(ModelConductor.logger).to have_received(:warn).with(/No flag in node attribute.*fw1/)
    expect(patched[attr_key]['flag']).to eq ['region=a']
  end
end
