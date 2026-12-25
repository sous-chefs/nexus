# frozen_string_literal: true

require 'base64'
require 'net/https'
require 'uri'

module NexusCookbook
  module Helpers
    def default_nexus_url(port: 8080, context_path: '/nexus', host: 'localhost')
      URI::HTTP.build(host: host, port: port, path: context_path).to_s
    end

    def nexus_config(config = {})
      Mash.new(
        url: default_nexus_url,
        username: 'admin',
        password: 'admin123',
        retries: 10,
        retry_delay: 10,
        ssl_verify: true
      ).merge(config)
    end

    def nexus_client(config = {})
      require 'nexus_cli'

      connection_config = {
        'url' => config['url'],
        'repository' => config['repository'],
        'username' => config['username'],
        'password' => config['password'],
      }.compact

      NexusCli::RemoteFactory.create(connection_config, config['ssl_verify'])
    end

    def nexus_anonymous_client(config = {})
      require 'nexus_cli'

      NexusCli::RemoteFactory.create({ 'url' => config['url'] }, config['ssl_verify'])
    end

    def nexus_service_available?(config = {})
      retries = config.fetch('retries', 10)
      retry_delay = config.fetch('retry_delay', 10)
      if !retries.is_a?(Integer) || retries.negative?
        raise ArgumentError, 'Nexus readiness retries must be a non-negative integer'
      end
      if !retry_delay.is_a?(Numeric) || !retry_delay.finite? || retry_delay.negative?
        raise ArgumentError, 'Nexus readiness retry_delay must be a non-negative finite number'
      end

      (retries + 1).times do |attempt|
        return true if nexus_started?(config)
        break if attempt == retries

        Chef::Log.info "Nexus is not ready (#{retries - attempt} retries left)"
        sleep retry_delay
      end

      false
    end

    def nexus_started?(config)
      nexus_anonymous_client(config).status['state'] == 'STARTED'
    rescue Errno::ECONNREFUSED, Errno::ECONNRESET, Net::OpenTimeout, Net::ReadTimeout,
           NexusCli::CouldNotConnectToNexusException, NexusCli::UnexpectedStatusCodeException
      false
    end

    def ensure_nexus_service_available(config = {})
      return if config['skip_service_check']

      return if nexus_service_available?(config)

      raise 'Could not connect to Nexus. Please ensure Nexus is running.'
    end

    def nexus_identifier(value)
      value.tr(' ', '_').downcase
    end

    def decoded_value(value)
      Base64.decode64(value)
    end

    def nexus_artifact_url(args = {})
      args = Mash.new.merge(args)
      check_required_artifact_args!(args)

      endpoint = URI.parse(args['server'])
      validate_artifact_uri!(endpoint)
      endpoint.path = endpoint.path.sub(%r{/\z}, '')
      endpoint.path = '/nexus' if endpoint.path.empty?
      endpoint.path += '/service/local/artifact/maven/redirect'
      endpoint.query = URI.encode_www_form(
        {
          r: args['repository'], g: args['group_id'], a: args['artifact_id'],
          v: args['version'], c: args['package_type'], e: args['extension']
        }.compact
      )
      endpoint.fragment = nil
      credentials = [args['username'], args['password']] if args['username']
      full_url_after_redirect(endpoint, credentials)
    rescue URI::InvalidURIError
      raise ArgumentError, 'Invalid Nexus artifact URL'
    end

    def full_url_after_redirect(uri, credentials = nil)
      validate_artifact_uri!(uri)
      credentials ||= uri.userinfo&.split(':', 2)&.map { |part| URI::DEFAULT_PARSER.unescape(part) }
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == 'https'
      http.open_timeout = 10
      http.read_timeout = 30

      request = Net::HTTP::Get.new(uri.request_uri)
      request.basic_auth(credentials.first, credentials[1].to_s) if credentials

      result = http.request(request)
      location = result['location']
      unless %w(301 302 303 307 308).include?(result.code) && location && !location.empty?
        raise "Expected Nexus artifact redirect, received HTTP #{result.code}"
      end

      redirected_uri = URI.join(uri, location)
      validate_artifact_uri!(redirected_uri)
      if uri.scheme == 'https' && redirected_uri.scheme == 'http'
        raise 'Nexus artifact redirect would downgrade HTTPS'
      end

      # Preserve credentials only on redirects within the original origin.
      redirected_uri.password = nil
      redirected_uri.user = nil
      if credentials && [uri.scheme, uri.host, uri.port] == [redirected_uri.scheme, redirected_uri.host, redirected_uri.port]
        escaped = credentials.map { |value| URI.encode_www_form_component(value.to_s).gsub('+', '%20') }
        redirected_uri.userinfo = escaped.join(':')
      end
      redirected_uri.to_s
    rescue URI::InvalidURIError
      raise ArgumentError, 'Invalid Nexus artifact URL'
    end

    def validate_artifact_uri!(uri)
      return if uri.is_a?(URI::HTTP) && uri.host && !uri.host.empty?

      raise ArgumentError, 'Nexus artifact URLs must use HTTP or HTTPS'
    end

    def check_required_artifact_args!(args)
      %i(server repository group_id artifact_id version).each do |key|
        next if args[key]

        raise "Nexus URL Error: Required argument is missing or unset: #{key}"
      end

      return if args.include?(:extension) || args.include?(:package_type)

      raise 'Nexus URL Error: you must specify either an extension or package type'
    end
  end
end

Chef::DSL::Universal.include NexusCookbook::Helpers
