.PHONY: validate validate-yaml validate-openapi

SPEC ?= docs/openapi-task-quality.yaml

validate: validate-yaml validate-openapi

validate-yaml:
	@ruby -e 'require "yaml"; YAML.load_file(ARGV[0]); puts "YAML OK: #{ARGV[0]}"' "$(SPEC)"

validate-openapi:
	@ruby -e 'require "yaml"; spec = YAML.load_file(ARGV[0]); abort("missing openapi version") unless spec["openapi"].is_a?(String); abort("expected OpenAPI 3.x") unless spec["openapi"].start_with?("3."); abort("missing info.title") if spec.dig("info", "title").to_s.empty?; abort("missing paths") unless spec["paths"].is_a?(Hash) && !spec["paths"].empty?; abort("missing components.schemas") unless spec.dig("components", "schemas").is_a?(Hash) && !spec.dig("components", "schemas").empty?; http_methods = %w[get put post delete patch options head trace]; spec["paths"].each do |path, path_item|; abort("path #{path.inspect} must start with /") unless path.is_a?(String) && path.start_with?("/"); abort("path item for #{path} must be an object") unless path_item.is_a?(Hash); path_item.each do |method, operation|; next unless http_methods.include?(method); abort("#{method.upcase} #{path} missing operation object") unless operation.is_a?(Hash); abort("#{method.upcase} #{path} missing operationId") if operation["operationId"].to_s.empty?; abort("#{method.upcase} #{path} missing responses") unless operation["responses"].is_a?(Hash) && !operation["responses"].empty?; end; end; puts "OpenAPI shape OK: #{ARGV[0]}"' "$(SPEC)"
