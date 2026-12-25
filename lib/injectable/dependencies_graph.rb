module Injectable
  # Holds the dependency signatures of the service object
  class DependenciesGraph
    attr_reader :dependency_class, :proxy_class
    attr_accessor :namespace

    def initialize(namespace:,
                   parent: nil,
                   proxy_class: ::Injectable::DependenciesProxy,
                   dependency_class: ::Injectable::Dependency)
      @namespace = namespace
      @parent = parent
      @own = {}
      @proxy_class = proxy_class
      @dependency_class = dependency_class
    end

    # The parent's dependencies are looked up every time, instead of copied, since
    # it can declare more after its subclasses exist
    def graph
      parent ? parent.graph.merge(own) : own
    end

    def names
      graph.keys
    end

    # A graph for a subclass: it sees these dependencies, but adds its own apart
    def with_namespace(namespace)
      self.class.new(namespace: namespace, parent: self, proxy_class: proxy_class, dependency_class: dependency_class)
    end

    # Adds the signature of a dependency to the graph
    def add(name:, depends_on:, **kwargs)
      check_for_missing_dependencies!(depends_on)
      own[name] = dependency_class.new(kwargs.merge(name: name, depends_on: depends_on))
    end

    def proxy
      proxy_class.new(graph: graph, namespace: namespace)
    end

    private

    attr_reader :parent, :own

    def check_for_missing_dependencies!(deps)
      missing = deps.reject { |dep| graph.key?(dep) }
      return if missing.empty?

      raise Injectable::MissingDependenciesException, "missing dependencies: #{missing.join(', ')}"
    end
  end
end
