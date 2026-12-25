# frozen_string_literal: true

require_relative '../spec_helper'
require_relative '../../../libraries/helpers'

describe 'Nexus artifact redirects' do
  subject(:helper) { Object.new.extend(NexusCookbook::Helpers) }

  let(:http) { instance_double(Net::HTTP) }
  let(:response) { instance_double(Net::HTTPResponse, code: '302') }

  before do
    allow(Net::HTTP).to receive(:new).with('nexus.example.invalid', 443).and_return(http)
    allow(http).to receive(:use_ssl=).with(true)
    allow(http).to receive(:open_timeout=).with(10)
    allow(http).to receive(:read_timeout=).with(30)
  end

  it 'encodes Maven coordinates and resolves relative redirects under a custom context' do
    allow(response).to receive(:[]).with('location').and_return('/download/file.jar')
    expect(http).to receive(:request) do |request|
      path, query = request.path.split('?')
      expect(path).to eq('/custom/service/local/artifact/maven/redirect')
      expect(URI.decode_www_form(query).to_h).to include('v' => 'a+b & c')
      response
    end
    expect(helper.nexus_artifact_url(server: 'https://nexus.example.invalid/custom',
                                     repository: 'public', group_id: 'test', artifact_id: 'example',
                                     version: 'a+b & c', extension: 'jar')).to eq('https://nexus.example.invalid/download/file.jar')
  end

  it 'preserves correctly encoded credentials on same-origin redirects' do
    allow(response).to receive(:[]).with('location').and_return('/archive')
    expect(http).to receive(:request) do |request|
      expect(request['authorization']).to eq("Basic #{Base64.strict_encode64('fixture:local:example')}")
      response
    end
    expect(helper.full_url_after_redirect(URI('https://nexus.example.invalid/find'), ['fixture', 'local:example']))
      .to eq('https://fixture:local%3Aexample@nexus.example.invalid/archive')
  end

  it 'removes credentials from cross-origin redirects' do
    allow(response).to receive(:[]).with('location').and_return('https://user:passwd@other.example.invalid/archive')
    allow(http).to receive(:request).and_return(response)
    expect(helper.full_url_after_redirect(URI('https://fixture:example@nexus.example.invalid/find')))
      .to eq('https://other.example.invalid/archive')
  end

  it 'rejects insecure redirects' do
    allow(response).to receive(:[]).with('location').and_return('http://nexus.example.invalid/archive')
    allow(http).to receive(:request).and_return(response)
    expect { helper.full_url_after_redirect(URI('https://nexus.example.invalid/find')) }.to raise_error(/downgrade/)
  end

  it 'provides a clear error for responses with no redirect' do
    allow(http).to receive(:request).and_return(instance_double(Net::HTTPResponse, code: '404', :[] => nil))
    expect { helper.full_url_after_redirect(URI('https://nexus.example.invalid/find')) }.to raise_error(/HTTP 404/)
  end
end
