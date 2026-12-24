# frozen_string_literal: true

require_relative '../spec_helper'
require_relative '../../../libraries/helpers'

describe 'Nexus readiness' do
  subject(:helper) { Object.new.extend(NexusCookbook::Helpers) }

  let(:client) { double('anonymous status client') }
  let(:config) { { 'retries' => 2, 'retry_delay' => 0.25 } }

  before do
    allow(helper).to receive(:nexus_anonymous_client).with(config).and_return(client)
    allow(helper).to receive(:sleep)
  end

  it 'retries until a reachable server reports STARTED' do
    expect(client).to receive(:status).twice.and_return({ 'state' => 'STARTING' }, { 'state' => 'STARTED' })
    expect(helper).to receive(:sleep).with(0.25).once
    expect(helper.nexus_service_available?(config)).to be true
  end

  it 'treats connection resets as transient and bounds attempts' do
    expect(client).to receive(:status).exactly(3).times.and_raise(Errno::ECONNRESET)
    expect(helper).to receive(:sleep).with(0.25).twice
    expect(helper.nexus_service_available?(config)).to be false
  end

  it 'handles a request timeout without logging the exception content' do
    expect(client).to receive(:status).exactly(3).times.and_raise(Net::ReadTimeout, 'test-only-token')
    expect(Chef::Log).not_to receive(:info).with(/test-only-token/)
    expect(helper.nexus_service_available?(config)).to be false
  end

  it 'fails early for invalid retries or delays' do
    expect { helper.nexus_service_available?(config.merge('retries' => -1)) }.to raise_error(ArgumentError, /retries/)
    expect { helper.nexus_service_available?(config.merge('retry_delay' => Float::INFINITY)) }.to raise_error(ArgumentError, /retry_delay/)
  end

  it 'does not connect if the caller already manages readiness' do
    expect(helper).not_to receive(:nexus_anonymous_client)
    expect(helper.ensure_nexus_service_available(config.merge('skip_service_check' => true))).to be_nil
  end
end
