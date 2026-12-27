module Injectable
  module InstanceMethods
    # Initialize the service with the dependencies injected
    def initialize(args = {})
      check_missing_arguments!(self.class.required_initialize_arguments, args)
      check_unknown_arguments!(self.class.initialize_arguments.keys + self.class.dependencies.names, args)
      variables_for!(self.class.initialize_arguments, args)
      variables_from_dependencies!(args)
      super()
    end

    # Entry point of the service.
    # Arguments for this method should be declared explicitly with '.argument'
    # and declare this method without arguments
    def call(args = {})
      check_call_definition!
      check_missing_arguments!(self.class.required_call_arguments, args)
      check_unknown_arguments!(self.class.call_arguments.keys, args)
      variables_for!(self.class.call_arguments, args)
      super()
    end

    private

    def check_call_definition!
      return if (self.class.ancestors - [Injectable::InstanceMethods]).any? do |ancestor|
        ancestor.method_defined?(:call, false)
      end

      raise NoMethodError, "A #call method with zero arity must be defined in #{self.class}"
    end

    def check_missing_arguments!(expected, args)
      missing = expected - args.keys
      return if missing.empty?

      raise ArgumentError, "missing keywords: #{missing.join(',')}"
    end

    def check_unknown_arguments!(allowed, args)
      unknown = args.keys.reject { |key| allowed.include?(key) || indifferent_key?(key, allowed, args) }
      return if unknown.empty?

      raise ArgumentError, "unknown keywords: #{unknown.join(',')}"
    end

    # Rails' HashWithIndifferentAccess has string keys, but finds them by symbol too
    def indifferent_key?(key, allowed, args)
      key.is_a?(String) && allowed.include?(key.to_sym) && args.key?(key.to_sym)
    end

    def variables_for!(subject, args)
      subject.each do |arg, options|
        instance_variable_set("@#{arg}", args.fetch(arg) { options[:default] })
      end
    end

    def variables_from_dependencies!(args)
      self.class.dependencies.names.each do |name|
        next if self.class.initialize_arguments.key?(name)

        instance_variable_set("@#{name}", args[name]) if args.key?(name)
      end
    end

    def dependencies_proxy
      @dependencies_proxy ||= self.class.dependencies.proxy
    end
  end
end
