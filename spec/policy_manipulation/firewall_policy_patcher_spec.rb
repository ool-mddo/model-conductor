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

  it 'merges top-level flags of the old form into the top-level' do
    patched = patch(attr_key => { 'firewall' => {} }, 'flag' => ['firewall'])

    expect(patched['flag']).to eq ['firewall']
    expect(patched[attr_key]['flag']).to eq ['region=a']
  end
end
