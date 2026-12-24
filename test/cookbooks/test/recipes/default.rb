# frozen_string_literal: true

nexus_install 'default' do
  service_actions [:enable]
  wait_for_service false
  loopback_only true if node.dig('nexus_test', 'loopback_only')
  work_dir node.dig('nexus_test', 'work_dir') if node.dig('nexus_test', 'work_dir')
end
