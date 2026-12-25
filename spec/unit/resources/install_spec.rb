# frozen_string_literal: true

require_relative '../spec_helper'

describe 'nexus_install' do
  subject(:chef_run) do
    ChefSpec::SoloRunner.new(platform: 'ubuntu', version: '22.04', step_into: ['nexus_install'])
                        .converge('test::default')
  end

  it 'creates the nexus group' do
    expect(chef_run).to create_group('nexus').with(system: true)
  end

  it 'creates the nexus user' do
    expect(chef_run).to create_user('nexus').with(
      gid: 'nexus',
      shell: '/bin/bash',
      home: '/usr/local/nexus',
      system: true
    )
  end

  it 'installs tar for archive extraction' do
    expect(chef_run).to install_package('tar')
  end

  it 'installs nexus with ark' do
    expect(chef_run).to install_ark('nexus').with(
      path: '/usr/local/nexus-3.91.1-04',
      home_dir: '/usr/local/nexus'
    )
  end

  it 'renders nexus.properties' do
    expect(chef_run).to create_template('/usr/local/nexus/conf/nexus.properties').with(
      owner: 'nexus',
      group: 'nexus',
      mode: '0644'
    )
  end

  it 'creates the owned work directory' do
    expect(chef_run).to create_directory('/usr/local/nexus/work').with(owner: 'nexus', group: 'nexus')
  end

  it 'renders the default listening address' do
    expect(chef_run).to render_file('/usr/local/nexus/conf/nexus.properties').with_content('application-host=0.0.0.0')
  end

  it 'creates the systemd unit' do
    expect(chef_run).to create_systemd_unit('nexus.service')
  end

  it 'enables the service' do
    expect(chef_run).to enable_service('nexus')
  end
  it 'does not enable the unit independently of the service action' do
    expect(chef_run).not_to enable_systemd_unit('nexus.service')
  end

  it 'does not schedule a restart when the action excludes start' do
    resource = chef_run.template('/usr/local/nexus/conf/nexus.properties')
    expect(resource).not_to notify('service[nexus]').to(:restart)
  end

  context 'with a loopback bind and custom data path' do
    subject(:chef_run) do
      ChefSpec::SoloRunner.new(platform: 'ubuntu', version: '22.04', step_into: ['nexus_install']) do |node|
        node.override['nexus_test'] = { 'loopback_only' => true, 'work_dir' => '/var/lib/nexus-test' }
      end.converge('test::default')
    end

    it 'renders loopback and creates the custom work directory' do
      expect(chef_run).to render_file('/usr/local/nexus/conf/nexus.properties').with_content('application-host=127.0.0.1')
      expect(chef_run).to create_directory('/var/lib/nexus-test').with(owner: 'nexus', group: 'nexus')
      expect(chef_run).not_to create_directory('/usr/local/nexus/work')
    end
  end

  context 'with an existing custom data path' do
    subject(:chef_run) do
      ChefSpec::SoloRunner.new(platform: 'ubuntu', version: '22.04', step_into: ['nexus_install']) do |node|
        node.override['nexus_test'] = { 'work_dir' => '/tmp' }
      end.converge('test::default')
    end

    it 'leaves ownership and permissions of the existing directory alone' do
      expect(chef_run).not_to create_directory('/tmp')
      expect(chef_run).to render_file('/usr/local/nexus/conf/nexus.properties').with_content('nexus-work=/tmp')
    end
  end
end
