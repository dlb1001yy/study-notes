[#](#awesome-java) Awesome Java
===============================

> 这是Github上关于Java相关的工具，框架等等资源集合. 原文参考: https://github.com/akullpp/awesome-java。 @pdai

* [Awesome Java](#awesome-java)
  + [Bean Mapping](#bean-mapping)
  + [Build](#build)
  + [Bytecode Manipulation](#bytecode-manipulation)
  + [Caching](#caching)
  + [CLI](#cli)
  + [Cluster Management](#cluster-management)
  + [Code Analysis](#code-analysis)
  + [Code Coverage](#code-coverage)
  + [Code Generators](#code-generators)
  + [Compiler-compiler](#compiler-compiler)
  + [Configuration](#configuration)
  + [Constraint Satisfaction Problem Solver](#constraint-satisfaction-problem-solver)
  + [CSV](#csv)
  + [Database](#database)
  + [Data Structures](#data-structures)
  + [Date and Time](#date-and-time)
  + [Dependency Injection](#dependency-injection)
  + [Development](#development)
  + [Distributed Applications](#distributed-applications)
  + [Distributed Transactions](#distributed-transactions)
  + [Distribution](#distribution)
  + [Document Processing](#document-processing)
  + [Formal Verification](#formal-verification)
  + [Functional Programming](#functional-programming)
  + [Game Development](#game-development)
  + [Geospatial](#geospatial)
  + [GUI](#gui)
  + [High Performance](#high-performance)
  + [HTTP Clients](#http-clients)
  + [Hypermedia Types](#hypermedia-types)
  + [IDE](#ide)
  + [Imagery](#imagery)
  + [JSON](#json)
  + [JSON Processing](#json-processing)
  + [JVM and JDK](#jvm-and-jdk)
  + [Logging](#logging)
  + [Machine Learning](#machine-learning)
  + [Messaging](#messaging)
  + [Miscellaneous](#miscellaneous)
  + [Microservice](#microservice)
  + [Monitoring](#monitoring)
  + [Native](#native)
  + [Natural Language Processing](#natural-language-processing)
  + [Networking](#networking)
  + [ORM](#orm)
  + [PaaS](#paas)
  + [PDF](#pdf)
  + [Performance analysis](#performance-analysis)
  + [Platform](#platform)
    - [Apache Commons](#apache-commons)
    - [Other](#other)
  + [Processes](#processes)
  + [Reactive libraries](#reactive-libraries)
  + [REST Frameworks](#rest-frameworks)
  + [Science](#science)
  + [Search](#search)
  + [Security](#security)
  + [Serialization](#serialization)
  + [Server](#server)
  + [Template Engine](#template-engine)
  + [Testing](#testing)
    - [Asynchronous](#asynchronous)
    - [BDD](#bdd)
    - [Fixtures](#fixtures)
    - [Frameworks](#frameworks)
    - [Matchers](#matchers)
    - [Miscellaneous](#miscellaneous-1)
    - [Mocking](#mocking)
    - [Parameterization](#parameterization)
  + [Utility](#utility)
  + [Version Managers](#version-managers)
  + [Web Crawling](#web-crawling)
  + [Web Frameworks](#web-frameworks)
* [Resources](#resources)
  + [Awesome Lists](#awesome-lists)
  + [Communities](#communities)
  + [Frontends](#frontends)
  + [Influential Books](#influential-books)
  + [Podcasts and Screencasts](#podcasts-and-screencasts)
  + [Twitter](#twitter)
  + [Websites](#websites)
* [Contributing](#contributing)

[#](#bean-mapping) Bean Mapping
-------------------------------

*Frameworks that ease bean mapping.*

* [Dozer在新窗口打开](https://github.com/DozerMapper/dozer) - Mapper that copies data from one object to another using annotations and API or XML configuration.
* [JMapper在新窗口打开](https://jmapper-framework.github.io/jmapper-core) - Uses byte code manipulation for lightning-fast mapping. Supports annotations and API or XML configuration.
* [MapStruct在新窗口打开](https://github.com/mapstruct/mapstruct) - Code generator that simplifies mappings between different bean types, based on a convention-over-configuration approach.
* [ModelMapper在新窗口打开](https://github.com/jhalterman/modelmapper) - Intelligent object mapping library that automatically maps objects to each other.
* [Orika在新窗口打开](https://github.com/orika-mapper/orika) - JavaBean-mapping framework that recursively copies (among other capabilities) data from one object to another.
* [Selma在新窗口打开](https://github.com/xebia-france/selma) - Annotation processor-based bean mapper.

[#](#build) Build
-----------------

*Tools that handle the build cycle and dependencies of an application.*

* [Apache Maven在新窗口打开](https://maven.apache.org) - Declarative build and dependency management that favors convention over configuration. It might be preferable to Apache Ant, which uses a rather procedural approach and can be difficult to maintain.
* [Bazel在新窗口打开](https://bazel.io) - Tool from Google that builds code quickly and reliably.
* [Buck在新窗口打开](https://github.com/facebook/buck) - Encourages the creation of small, reusable modules consisting of code and resources.
* [Gradle在新窗口打开](https://gradle.org) - Incremental builds programmed via Groovy instead of declaring XML. Works well with Maven's dependency management.

[#](#bytecode-manipulation) Bytecode Manipulation
-------------------------------------------------

*Libraries to manipulate bytecode programmatically.*

* [ASM在新窗口打开](http://asm.ow2.org) - All-purpose, low-level bytecode manipulation and analysis.
* [Byte Buddy在新窗口打开](http://bytebuddy.net) - Further simplifies bytecode generation with a fluent API.
* [bytecode-viewer在新窗口打开](https://github.com/Konloch/bytecode-viewer) - Java 8 Jar & Android APK reverse engineering suite.
* [Byteman在新窗口打开](https://byteman.jboss.org) - Manipulate bytecode at runtime via DSL (rules); mainly for testing/troubleshooting.
* [cglib在新窗口打开](https://github.com/cglib/cglib) - Bytecode generation library.
* [Javassist在新窗口打开](https://jboss-javassist.github.io/javassist) - Tries to simplify bytecode editing.
* [Mixin在新窗口打开](https://github.com/SpongePowered/Mixin) - Manipulate bytecode at runtime using real Java code.

[#](#caching) Caching
---------------------

*Libraries that provide caching facilities.*

* [Caffeine在新窗口打开](https://github.com/ben-manes/caffeine) - High-performance, near-optimal caching library.
* [Ehcache在新窗口打开](http://www.ehcache.org) - Distributed general-purpose cache.
* [Infinispan在新窗口打开](http://infinispan.org) - Highly concurrent key/value datastore used for caching.

[#](#cli) CLI
-------------

*Libraries for everything related to the CLI.*

* [ASCII Table在新窗口打开](https://github.com/vdmeer/asciitable) - Library to draw tables in ASCII.
* [Airline在新窗口打开](https://github.com/airlift/airline) - Annotation-based framework for parsing Git-like command-line arguments.
* [args4j在新窗口打开](http://args4j.kohsuke.org) - Small library to parse command-line arguments.
* [Jansi在新窗口打开](https://github.com/fusesource/jansi) - ANSI escape codes to format console output.
* [Java ASCII Render在新窗口打开](https://github.com/indvd00m/java-ascii-render) - Graphical primitives for the console.
* [JCommander在新窗口打开](http://jcommander.org) - Command-line argument-parsing framework with custom types and validation via implementing interfaces.
* [JLine在新窗口打开](https://github.com/jline/jline3) - Includes features from modern shells like completion or history.
* [JOpt Simple在新窗口打开](https://pholser.github.io/jopt-simple) - Fluent parser that uses the POSIX#getopt and GNU#getopt\_long syntaxes.
* [picocli在新窗口打开](http://picocli.info) - ANSI colors and styles in usage help with annotation-based POSIX/GNU/any syntax, subcommands, strong typing for both options and positional args.
* [Text-IO在新窗口打开](https://github.com/beryx/text-io) - Aids the creation of full console-based applications.
* [Lanterna在新窗口打开](https://github.com/mabe02/lanterna) - Easy console text-GUI library, similar to curses.

[#](#cluster-management) Cluster Management
-------------------------------------------

*Frameworks that can dynamically manage applications inside of a cluster.*

* [Apache Aurora在新窗口打开](https://aurora.apache.org) - Mesos framework for long-running services and cron jobs.
* [Apache Mesos在新窗口打开](https://mesos.apache.org) - Abstracts CPU, memory, storage, and other compute resources away from machines.
* [Singularity在新窗口打开](http://getsingularity.com) - Mesos framework that makes deployment and operations easy. It supports web services, background workers, scheduled jobs, and one-off tasks.

[#](#code-analysis) Code Analysis
---------------------------------

*Tools that provide metrics and quality measurements.*

* [Checkstyle在新窗口打开](https://github.com/checkstyle/checkstyle) - Static analysis of coding conventions and standards.
* [Error Prone在新窗口打开](https://github.com/google/error-prone) - Catches common programming mistakes as compile-time errors.
* [Infer在新窗口打开](https://github.com/facebook/infer) - Modern static analysis tool for verifying the correctness of code.
* [jQAssistant在新窗口打开](https://jqassistant.org) - Static code analysis with Neo4J-based query language.
* [NullAway在新窗口打开](https://github.com/uber/NullAway) - Eliminates NullPointerExceptions with low build-time overhead.
* [PMD在新窗口打开](https://github.com/pmd/pmd) - Source code analysis for finding bad coding practices.
* [SonarJava在新窗口打开](https://github.com/SonarSource/sonar-java) - Static analyzer for SonarQube & SonarLint.
* [Sourcetrail ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.sourcetrail.com) - Visual source code navigator.
* [Spoon在新窗口打开](https://github.com/INRIA/spoon) - Library for analyzing and transforming Java source code.
* [Spotbugs在新窗口打开](https://github.com/spotbugs/spotbugs) - Static analysis of bytecode to find potential bugs.

[#](#code-coverage) Code Coverage
---------------------------------

*Frameworks and tools that enable code coverage metrics collection for test suites.*

* [Clover ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.atlassian.com/software/clover/overview) - Relies on source-code instrumentation instead of bytecode instrumentation.
* [Cobertura在新窗口打开](https://cobertura.github.io/cobertura) - Relies on offline (or static) bytecode instrumentation and class loading to collect code coverage metrics.
* [JaCoCo在新窗口打开](http://eclemma.org/jacoco) - Framework that enables collection of code coverage metrics, using both offline and runtime bytecode instrumentation.

[#](#code-generators) Code Generators
-------------------------------------

*Tools that generate patterns for repetitive code in order to reduce verbosity and error-proneness.*

* [ADT4J在新窗口打开](https://github.com/sviperll/adt4j) - JSR-269 code generator for algebraic data types.
* [Auto在新窗口打开](https://github.com/google/auto) - Generates factory, service, and value classes.
* [FreeBuilder在新窗口打开](https://github.com/google/FreeBuilder) - Automatically generates the Builder pattern.
* [Immutables在新窗口打开](https://immutables.github.io) - Annotation processors to generate simple, safe and consistent value objects.
* [JavaPoet在新窗口打开](https://github.com/square/javapoet) - API to generate source files.
* [JHipster在新窗口打开](https://github.com/jhipster/generator-jhipster) - Yeoman source code generator for Spring Boot and AngularJS.
* [Joda-Beans在新窗口打开](http://www.joda.org/joda-beans) - Small framework that adds queryable properties to Java, enhancing JavaBeans.
* [Lombok在新窗口打开](https://projectlombok.org) - Code generator that aims to reduce verbosity.

[#](#compiler-compiler) Compiler-compiler
-----------------------------------------

*Frameworks that help to create parsers, interpreters or compilers.*

* [ANTLR在新窗口打开](http://www.antlr.org) - Complex full-featured framework for top-down parsing.
* [JavaCC在新窗口打开](https://javacc.org) - Parser generator that generates top-down parsers. Allows lexical state switching and permits extended BNF specifications.
* [JFlex在新窗口打开](http://jflex.de) - A lexical analyzer generator.

[#](#configuration) Configuration
---------------------------------

*Libraries that provide external configuration.*

* [centraldogma在新窗口打开](https://github.com/line/centraldogma) - Highly-available version-controlled service configuration repository based on Git, ZooKeeper and HTTP/2.
* [cfg4j在新窗口打开](https://github.com/cfg4j/cfg4j) - Modern configuration library for distributed apps written in Java.
* [config在新窗口打开](https://github.com/typesafehub/config) - Configuration library for JVM languages.
* [dotenv在新窗口打开](https://github.com/shyiko/dotenv) - A twelve-factor configuration library for Java.
* [ini4j在新窗口打开](http://ini4j.sourceforge.net) - Provides an API for handling Windows' INI files.
* [KAConf在新窗口打开](https://github.com/mariomac/kaconf) - Annotation-based configuration system for Java and Kotlin.
* [owner在新窗口打开](https://github.com/lviggiano/owner) - Reduces boilerplate of properties.

[#](#constraint-satisfaction-problem-solver) Constraint Satisfaction Problem Solver
-----------------------------------------------------------------------------------

*Libraries that help with implementing optimization and satisfiability problems.*

* [Choco在新窗口打开](http://choco-solver.org) - Off-the-shelf constraint satisfaction problem solver that uses constraint programming techniques.
* [JaCoP在新窗口打开](https://github.com/radsz/jacop) - Includes an interface for the FlatZinc language, enabling it to execute MiniZinc models.
* [OptaPlanner在新窗口打开](https://www.optaplanner.org) - Business planning and resource scheduling optimization solver.

[#](#csv) CSV
-------------

*Frameworks and libraries that simplify reading/writing CSV data.*

* [jackson-dataformat-csv在新窗口打开](https://github.com/FasterXML/jackson-dataformat-csv) - Jackson extension for reading and writing CSV.
* [opencsv在新窗口打开](http://opencsv.sourceforge.net) - Simple CSV parser.
* [Super CSV在新窗口打开](https://super-csv.github.io/super-csv) - Powerful CSV parser with support for Dozer, Joda-Time and Java 8.
* [uniVocity-parsers在新窗口打开](https://github.com/uniVocity/univocity-parsers) - One of the fastest and most feature-complete parsers. Also comes with parsers for TSV and fixed-width records.

[#](#database) Database
-----------------------

*Everything that simplifies interactions with the database.*

* [Apache Phoenix在新窗口打开](https://phoenix.apache.org) - High-performance relational database layer over HBase for low-latency applications.
* [Chronicle Map在新窗口打开](https://github.com/OpenHFT/Chronicle-Map) - Efficient, in-memory (opt. persisted to disk), off-heap key-value store.
* [druid在新窗口打开](http://druid.io) - High-performance, column-oriented, distributed data store.
* [eXist在新窗口打开](https://github.com/eXist-db/exist) - A NoSQL document database and application platform.
* [FlexyPool在新窗口打开](https://github.com/vladmihalcea/flexy-pool) - Brings metrics and failover strategies to the most common connection pooling solutions.
* [Flyway在新窗口打开](https://flywaydb.org) - Simple database migration tool.
* [H2在新窗口打开](https://h2database.com) - Small SQL database notable for its in-memory functionality.
* [HikariCP在新窗口打开](https://github.com/brettwooldridge/HikariCP) - High-performance JDBC connection pool.
* [jasync-sql在新窗口打开](https://github.com/jasync-sql/jasync-sql) - Async DB driver for MySQL and PostgreSQL.
* [JDBI在新窗口打开](http://jdbi.org) - Convenient abstraction of JDBC.
* [Jedis在新窗口打开](https://github.com/xetorthio/jedis) - Small client for interaction with Redis, with methods for commands.
* [Jest在新窗口打开](https://github.com/searchbox-io/Jest) - Client for the Elasticsearch REST API.
* [jetcd在新窗口打开](https://github.com/justinsb/jetcd) - Client library for etcd.
* [Jinq在新窗口打开](https://github.com/my2iu/Jinq) - Typesafe database queries via symbolic execution of Java 8 Lambdas (on top of JPA or jOOQ).
* [jOOQ在新窗口打开](https://www.jooq.org) - Generates typesafe code based on SQL schema.
* [Liquibase在新窗口打开](http://www.liquibase.org) - Database-independent library for tracking, managing and applying database schema changes.
* [MapDB在新窗口打开](http://www.mapdb.org) - Embedded database engine that provides concurrent collections backed on disk or in off-heap memory.
* [MariaDB4j在新窗口打开](https://github.com/vorburger/MariaDB4j) - Launcher for MariaDB that requires no installation or external dependencies.
* [OrientDB在新窗口打开](https://orientdb.com/orientdb) - Embeddable distributed database written on top of Hazelcast.
* [Presto在新窗口打开](https://github.com/prestodb/presto) - Distributed SQL query engine for big data.
* [Querydsl在新窗口打开](http://www.querydsl.com) - Typesafe unified queries.
* [Realm在新窗口打开](https://github.com/realm/realm-java) - Mobile database to run directly inside phones, tablets or wearables.
* [Redisson在新窗口打开](https://github.com/mrniko/redisson) - Allows for distributed and scalable data structures on top of a Redis server.
* [requery在新窗口打开](https://github.com/requery/requery) - A modern, lightweight but powerful object mapping and SQL generator. Easily map to or create databases, or perform queries and updates from any Java-using platform.
* [Speedment在新窗口打开](https://github.com/speedment/speedment) - Database access library that utilizes Java 8's Stream API for querying.
* [sql2o在新窗口打开](https://sql2o.org) - Thin JDBC wrapper that simplifies database access and provides simple mapping of ResultSets to POJOs.
* [Vibur DBCP在新窗口打开](https://www.vibur.org) - JDBC connection pool library with advanced performance monitoring capabilities.
* [Xodus在新窗口打开](https://jetbrains.github.io/xodus) - Highly concurrent transactional schema-less and ACID-compliant embedded database.

[#](#data-structures) Data Structures
-------------------------------------

*Efficient and specific data structures.*

* [Apache Avro在新窗口打开](https://avro.apache.org) - Data interchange format with dynamic typing, untagged data, and absence of manually assigned IDs.
* [Apache Orc在新窗口打开](https://orc.apache.org) - Fast and efficient columnar storage format for Hadoop-based workloads.
* [Apache Parquet在新窗口打开](https://parquet.apache.org) - Columnar storage format based on assembly algorithms from Google's paper on Dremel.
* [Apache Thrift在新窗口打开](https://thrift.apache.org) - Data interchange format that originated at Facebook.
* [Big Queue在新窗口打开](https://github.com/bulldog2011/bigqueue) - A big, fast and persistent queue based on memory-mapped files.
* [Persistent Collection在新窗口打开](https://pcollections.org) - Persistent and immutable analogue of the Java Collections Framework.
* [Protobuf在新窗口打开](https://github.com/google/protobuf) - Google's data interchange format.
* [SBE在新窗口打开](https://github.com/real-logic/simple-binary-encoding) - Simple Binary Encoding, one of the fastest message formats around.
* [Tape在新窗口打开](https://github.com/square/tape) - A lightning-fast, transactional, file-based FIFO.
* [Wire在新窗口打开](https://github.com/square/wire) - Clean, lightweight protocol buffers.

[#](#date-and-time) Date and Time
---------------------------------

*Libraries related to handling date and time.*

* [Almanac Converter在新窗口打开](https://github.com/hypotemoose/almanac-converter) - Simple conversion between different calendar systems.
* [iCal4j在新窗口打开](https://github.com/ical4j/ical4j) - Parse and build iCalendar [RFC 5545在新窗口打开](https://tools.ietf.org/html/rfc5545) data models.
* [ThreeTen-Extra在新窗口打开](https://github.com/ThreeTen/threeten-extra) - Additional date-time classes that complement those in JDK 8.
* [Time4J在新窗口打开](https://github.com/MenoData/Time4J) - Advanced date and time library.

[#](#dependency-injection) Dependency Injection
-----------------------------------------------

*Libraries that help to realize the [Inversion of Control在新窗口打开](https://en.wikipedia.org/wiki/Inversion_of_control) paradigm.*

* [Apache DeltaSpike在新窗口打开](https://deltaspike.apache.org) - CDI extension framework.
* [Dagger2在新窗口打开](https://google.github.io/dagger) - Compile-time injection framework without reflection.
* [Feather在新窗口打开](https://github.com/zsoltherpai/feather) - Ultra-lightweight, JSR-330-compliant dependency injection library.
* [Governator在新窗口打开](https://github.com/Netflix/governator) - Extensions and utilities that enhance Google Guice.
* [Guice在新窗口打开](https://github.com/google/guice) - Lightweight and opinionated framework that completes Dagger.
* [HK2在新窗口打开](https://javaee.github.io/hk2) - Lightweight and dynamic dependency injection framework.

[#](#development) Development
-----------------------------

*Augmentation of the development process at a fundamental level.*

* [AspectJ在新窗口打开](https://eclipse.org/aspectj) - Seamless aspect-oriented programming extension.
* [DCEVM在新窗口打开](https://dcevm.github.io) - JVM modification that allows unlimited redefinition of loaded classes at runtime.
* [Faux Pas在新窗口打开](https://github.com/zalando/faux-pas) - Library that simplifies error handling by circumventing the issue that none of the functional interfaces in the Java Runtime is allowed by default to throw checked exceptions.
* [HotswapAgent在新窗口打开](https://github.com/HotswapProjects/HotswapAgent) - Unlimited runtime class and resource redefinition.
* [JavaParser在新窗口打开](https://github.com/javaparser/javaparser) - Parse, modify and generate Java code.
* [JavaSymbolSolver在新窗口打开](https://github.com/javaparser/javasymbolsolver) - A symbol solver for Java.
* [JRebel ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://zeroturnaround.com/software/jrebel) - Instantly reloads code and configuration changes without redeploys.
* [NoException在新窗口打开](https://noexception.machinezoo.com) - Allows checked exceptions in functional interfaces and converts exceptions to Optional return.

[#](#distributed-applications) Distributed Applications
-------------------------------------------------------

*Libraries and frameworks for writing distributed and fault-tolerant applications.*

* [Apache Geode在新窗口打开](https://geode.apache.org) - In-memory data management system that provides reliable asynchronous event notifications and guaranteed message delivery.
* [Apache Storm在新窗口打开](https://storm.apache.org) - Realtime computation system.
* [Apache ZooKeeper在新窗口打开](https://zookeeper.apache.org) - Coordination service with distributed configuration, synchronization, and naming registry for large distributed systems.
* [Atomix在新窗口打开](http://atomix.io/) - Fault-tolerant distributed coordination framework.
* [Axon Framework在新窗口打开](http://www.axonframework.org) - Framework for creating CQRS applications.
* [Dropwizard Circuit Breaker在新窗口打开](https://github.com/mtakaki/dropwizard-circuitbreaker) - Circuit breaker design pattern for Dropwizard.
* [Failsafe在新窗口打开](https://github.com/jhalterman/failsafe) - Simple failure handling with retries and circuit breakers.
* [Hazelcast ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://hazelcast.org) - Highly scalable in-memory datagrid with a free open-source version.
* [Hystrix在新窗口打开](https://github.com/Netflix/Hystrix) - Provides latency and fault tolerance.
* [JGroups在新窗口打开](http://www.jgroups.org) - Toolkit for reliable messaging and cluster creation.
* [Orbit在新窗口打开](http://www.orbit.cloud) - Virtual actors; adds another level of abstraction to traditional actors.
* [Quasar在新窗口打开](https://www.paralleluniverse.co/quasar) - Lightweight threads and actors for the JVM.
* [resilience4j在新窗口打开](https://github.com/resilience4j/resilience4j) - Functional fault tolerance library.
* [ScaleCube在新窗口打开](https://github.com/scalecube/scalecube) - Embeddable Cluster-Membership library based on SWIM and gossip protocol.
* [Zuul在新窗口打开](https://github.com/Netflix/zuul) - A gateway service that provides dynamic routing, monitoring, resiliency, security, and more.

[#](#distributed-transactions) Distributed Transactions
-------------------------------------------------------

*Distributed transactions provide a mechanism for ensuring consistency of data updates in the presence of concurrent access and partial failures.*

* [Atomikos在新窗口打开](https://www.atomikos.com) - Provides transactions for REST, SOA and microservices with support for JTA and XA.
* [Bitronix在新窗口打开](https://github.com/bitronix/btm) - A simple but complete implementation of the JTA 1.1 API.
* [Narayana在新窗口打开](http://narayana.io) - Provides support for traditional ACID and compensation transactions, also complies with JTA, JTS and other standards.

[#](#distribution) Distribution
-------------------------------

*Tools that handle the distribution of applications in native formats.*

* [Bintray ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://bintray.com) - Version control for binaries that handle publishing. Compatible with Maven or Gradle, with a free plan for open-source software as well as several business plans.
* [Boxfuse在新窗口打开](https://boxfuse.com) - Deployment of JVM applications to AWS using the principles of immutable infrastructure.
* [Capsule在新窗口打开](http://www.capsule.io) - Simple and powerful packaging and deployment. A fat JAR on steroids, or a "Docker for Java" that supports JVM-optimized containers.
* [Central Repository在新窗口打开](https://search.maven.org) - Largest binary component repository available as a free service to the open-source community. Default used by Apache Maven, and available in all other build tools.
* [IzPack在新窗口打开](http://izpack.org) - Setup authoring tool for cross-platform deployments.
* [JitPack在新窗口打开](https://jitpack.io) - Easy-to-use package repository for GitHub. Builds Maven/Gradle projects on demand and publishes ready-to-use packages.
* [Nexus ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.sonatype.com/nexus/solution-overview) - Binary management with proxy and caching capabilities.
* [packr在新窗口打开](https://github.com/libgdx/packr) - Packs JARs, assets and the JVM for native distribution on Windows, Linux and Mac OS X.
* [really-executable-jars-maven-plugin在新窗口打开](https://github.com/brianm/really-executable-jars-maven-plugin) - Maven plugin for making self-executing JARs.

[#](#document-processing) Document Processing
---------------------------------------------

*Libraries that assist with processing office document formats.*

* [Apache POI在新窗口打开](https://poi.apache.org/) - Supports OOXML (XLSX, DOCX, PPTX) as well as OLE2 (XLS, DOC or PPT).
* [documents4j在新窗口打开](http://documents4j.com) - API for document format conversion using third-party converters such as MS Word.
* [docx4j在新窗口打开](https://www.docx4java.org/trac/docx4j) - Create and manipulate Microsoft Open XML files.
* [zerocell在新窗口打开](https://github.com/creditdatamw/zerocell) - Annotation-based API for reading data from Excel sheets into POJOs with focus on reduced overhead.

[#](#formal-verification) Formal Verification
---------------------------------------------

*Formal-methods tools: proof assistants, model checking, symbolic execution, etc.*

* [CATG在新窗口打开](https://github.com/ksen007/janala2) - Concolic unit testing engine. Automatically generates unit tests using formal methods.
* [Checker Framework在新窗口打开](https://types.cs.washington.edu/checker-framework) - Pluggable type systems. Includes nullness types, physical units, immutability types and more.
* [Daikon在新窗口打开](https://plse.cs.washington.edu/daikon) - Detects likely program invariants and generates JML specs based on those invariants.
* [Java Path Finder (JPF)在新窗口打开](https://babelfish.arc.nasa.gov/trac/jpf) - JVM formal verification tool containing a model checker and more. Created by NASA.
* [JMLOK 2.0在新窗口打开](http://massoni.computacao.ufcg.edu.br/home/jmlok) - Detects inconsistencies between code and JML specification through feedback-directed random tests generation, and suggests a likely cause for each nonconformance detected.
* [KeY在新窗口打开](https://key-project.org) - Formal software development tool that aims to integrate design, implementation, formal specification, and formal verification of object-oriented software as seamlessly as possible. Uses JML for specification and symbolic execution for verification.
* [OpenJML在新窗口打开](https://openjml.github.io) - Translates JML specifications into SMT-LIB format and passes the proof problems implied by the program to backend solvers.

[#](#functional-programming) Functional Programming
---------------------------------------------------

*Libraries that facilitate functional programming.*

* [cyclops-react在新窗口打开](https://github.com/aol/cyclops-react) - Monad and stream utilities, comprehensions, pattern matching, functional extensions for all JDK collections, future streams, trampolines and much more.
* [derive4j在新窗口打开](https://github.com/derive4j/derive4j) - Java 8 annotation processor and framework for deriving algebraic data types constructors, pattern-matching and morphisms.
* [Fugue在新窗口打开](https://bitbucket.org/atlassian/fugue) - Functional extensions to Guava.
* [Functional Java在新窗口打开](http://www.functionaljava.org) - Implements numerous basic and advanced programming abstractions that assist composition-oriented development.
* [jOOλ在新窗口打开](https://github.com/jOOQ/jOOL) - Extension to Java 8 that aims to fix gaps in lambda by providing numerous missing types and a rich set of sequential Stream API additions.
* [protonpack在新窗口打开](https://github.com/poetix/protonpack) - Collection of stream utilities.
* [StreamEx在新窗口打开](https://github.com/amaembo/streamex) - Enhances Java 8 Streams.
* [Vavr在新窗口打开](http://www.vavr.io) - Functional component library that provides persistent data types and functional control structures.

[#](#game-development) Game Development
---------------------------------------

*Frameworks that support the development of games.*

* [FXGL在新窗口打开](https://almasb.github.io/FXGL) - JavaFX Game Development Framework.
* [jMonkeyEngine在新窗口打开](http://jmonkeyengine.org) - Game engine for modern 3D development.
* [libGDX在新窗口打开](https://libgdx.badlogicgames.com) - All-round cross-platform, high-level framework.
* [LWJGL在新窗口打开](https://www.lwjgl.org) - Robust framework that abstracts libraries like OpenGL/CL/AL.

[#](#geospatial) Geospatial
---------------------------

*Libraries for working with geospatial data and algorithms.*

* [Apache SIS在新窗口打开](https://sis.apache.org) - Library for developing geospatial applications.
* [Geo在新窗口打开](https://github.com/davidmoten/geo) - GeoHash utilities in Java.
* [Geotoolkit.org在新窗口打开](http://www.geotoolkit.org) - Library for developing geospatial applications. Built on top of the Apache SIS project.
* [GeoTools在新窗口打开](http://geotools.org) - Library that provides tools for geospatial data.
* [GraphHopper在新窗口打开](https://github.com/graphhopper/graphhopper) - Road-routing engine. Used as a Java library or standalone web service.
* [H2GIS在新窗口打开](http://www.h2gis.org) - A spatial extension of the H2 database.
* [Jgeohash在新窗口打开](https://astrapi69.github.io/jgeohash) - Library for using the GeoHash algorithm.
* [Mapsforge在新窗口打开](https://github.com/mapsforge/mapsforge) - Map rendering based on OpenStreetMap data.
* [Spatial4j在新窗口打开](https://github.com/locationtech/spatial4j) - General-purpose spatial/geospatial library.

[#](#gui) GUI
-------------

*Libraries to create modern graphical user interfaces.*

* [JavaFX在新窗口打开](https://www.oracle.com/technetwork/java/javase/overview/javafx-overview-2158620.html) - The successor of Swing.
* [Scene Builder在新窗口打开](https://gluonhq.com/open-source/scene-builder) - Visual layout tool for JavaFX applications.
* [SWT在新窗口打开](https://www.eclipse.org/swt) - The Standard Widget Toolkit, a graphical widget toolkit.

[#](#high-performance) High Performance
---------------------------------------

*Everything about high-performance computation, from collections to specific libraries.*

* [Agrona在新窗口打开](https://github.com/real-logic/Agrona) - Data structures and utility methods that are common in high-performance applications.
* [Disruptor在新窗口打开](https://lmax-exchange.github.io/disruptor) - Inter-thread messaging library.
* [Eclipse Collections在新窗口打开](https://github.com/eclipse/eclipse-collections) - Collections framework inspired by Smalltalk.
* [fastutil在新窗口打开](http://fastutil.di.unimi.it) - Fast and compact type-specific collections.
* [HPPC在新窗口打开](https://labs.carrotsearch.com/hppc.html) - Primitive collections.
* [JCTools在新窗口打开](https://github.com/JCTools/JCTools) - Concurrency tools currently missing from the JDK.
* [Koloboke在新窗口打开](https://github.com/OpenHFT/Koloboke) - Hash sets and hash maps.

[#](#http-clients) HTTP Clients
-------------------------------

*Libraries that assist with creating HTTP requests and/or binding responses.*

* [Async Http Client在新窗口打开](https://github.com/AsyncHttpClient/async-http-client) - Asynchronous HTTP and WebSocket client library.
* [Feign在新窗口打开](https://github.com/Netflix/feign) - HTTP client binder inspired by Retrofit, JAXRS-2.0, and WebSocket.
* [OkHttp在新窗口打开](https://square.github.io/okhttp) - HTTP+SPDY client.
* [Play WS在新窗口打开](https://github.com/playframework/play-ws) - Typesafe client with reactive streams and caching.
* [restQL-core在新窗口打开](https://github.com/B2W-BIT/restQL-core) - Microservice query language that fetches information from multiple services.
* [Retrofit在新窗口打开](https://square.github.io/retrofit) - Typesafe REST client.
* [Ribbon在新窗口打开](https://github.com/Netflix/ribbon) - Client-side IPC library that is battle-tested in cloud.
* [Riptide在新窗口打开](https://github.com/zalando/riptide) - Client-side response routing for Spring's RestTemplate.

[#](#hypermedia-types) Hypermedia Types
---------------------------------------

*Libraries that handle serialization to hypermedia types.*

* [JSON-LD在新窗口打开](https://github.com/jsonld-java/jsonld-java) - JSON-LD implementation.
* [Siren4J在新窗口打开](https://github.com/eserating/siren4j) - Library for the Siren specification.

[#](#ide) IDE
-------------

*Integrated development environments that try to simplify several aspects of development.*

* [Eclipse在新窗口打开](https://www.eclipse.org) - Established open-source project with support for lots of plugins and languages.
* [IntelliJ IDEA ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.jetbrains.com/idea) - Supports many JVM languages and provides good options for Android development. The commercial edition targets the enterprise sector.
* [NetBeans在新窗口打开](https://netbeans.org) - Provides integration for several Java SE and EE features, from database access to HTML5.
* [Visual Studio Code在新窗口打开](https://code.visualstudio.com/docs/languages/java) - Provides Java support for lightweight projects with a simple, modern workflow by using extensions from the internal marketplace.

[#](#imagery) Imagery
---------------------

*Libraries that assist with the creation, evaluation or manipulation of graphical images.*

* [Imgscalr在新窗口打开](https://github.com/thebuzzmedia/imgscalr) - Simple, efficient and hardware-accelerated image-scaling library implemented in pure Java 2D.
* [Tess4J在新窗口打开](https://github.com/nguyenq/tess4j) - A JNA wrapper for Tesseract OCR API.
* [Thumbnailator在新窗口打开](https://github.com/coobird/thumbnailator) - High-quality thumbnail generation library.
* [TwelveMonkeys在新窗口打开](https://github.com/haraldk/TwelveMonkeys) - Collection of plugins that extend the number of supported image file formats.
* [ZXing在新窗口打开](https://github.com/zxing/zxing) - Multi-format 1D/2D barcode image processing library.

[#](#json) JSON
---------------

*Libraries for serializing and deserializing JSON to and from Java objects.*

* [DSL-JSON在新窗口打开](https://github.com/ngs-doo/dsl-json) - JSON library with advanced compile time databinding.
* [Genson在新窗口打开](https://owlike.github.io/genson) - Powerful and easy-to-use Java-to-JSON conversion library.
* [Gson在新窗口打开](https://github.com/google/gson) - Serializes objects to JSON and vice versa. Good performance with on-the-fly usage.
* [HikariJSON在新窗口打开](https://github.com/brettwooldridge/HikariJSON) - High-performance JSON parser, 2x faster than Jackson.
* [jackson-modules-java8在新窗口打开](https://github.com/FasterXML/jackson-modules-java8) - Set of Jackson modules for Java 8 datatypes and features.
* [Jackson-datatype-money在新窗口打开](https://github.com/zalando/jackson-datatype-money) - Open-source Jackson module to support JSON serialization and deserialization of JavaMoney data types.
* [Jackson在新窗口打开](https://github.com/FasterXML/jackson) - Similar to GSON, but offers performance gains if you need to instantiate the library more often.
* [JSON-io在新窗口打开](https://github.com/jdereg/json-io) - Convert Java to JSON. Convert JSON to Java. Pretty print JSON. Java JSON serializer.
* [jsoniter在新窗口打开](http://jsoniter.com) - Fast and flexible library with iterator and lazy parsing API.
* [LoganSquare在新窗口打开](https://github.com/bluelinelabs/LoganSquare) - JSON parsing and serializing library based on Jackson's streaming API. Outperforms GSON & Jackson's library.
* [Moshi在新窗口打开](https://github.com/square/moshi) - Modern JSON library, less opinionated and uses built-in types like List and Map.
* [Yasson在新窗口打开](https://github.com/eclipse/yasson) - Binding layer between classes and JSON documents similar to JAXB.

[#](#json-processing) JSON Processing
-------------------------------------

*Libraries for processing data in JSON format.*

* [fastjson在新窗口打开](https://github.com/alibaba/fastjson) - Very fast processor with no additional dependencies and full data binding.
* [Jolt在新窗口打开](https://github.com/bazaarvoice/jolt) - JSON to JSON transformation tool.
* [JsonPath在新窗口打开](https://github.com/jayway/JsonPath) - Extract data from JSON using XPATH-like syntax.
* [JsonSurfer在新窗口打开](https://github.com/jsurfer/JsonSurfer) - Streaming JsonPath processor dedicated to processing big and complicated JSON data.

[#](#jvm-and-jdk) JVM and JDK
-----------------------------

*Current implementations of the JVM/JDK.*

* [Avian在新窗口打开](https://github.com/ReadyTalk/avian) - JVM with both JIT and AOT modes. Includes an iOS port.
* [Graal在新窗口打开](https://github.com/oracle/graal) - Polyglot virtual machine which can be embedded.
* [OpenJ9在新窗口打开](https://github.com/eclipse/openj9) - High performance, enterprise calibre, flexibly licensed, openly governed cross platform Java Virtual Machine extending and augmenting the runtime technology components from the Eclipse OMR and OpenJDK project.
* [OpenJDK在新窗口打开](http://openjdk.java.net) - Open-source implementation for Linux.
* [ParparVM在新窗口打开](https://github.com/codenameone/CodenameOne/tree/master/vm) - VM with non-blocking, concurrent GC for iOS.
* [Zulu在新窗口打开](https://www.azul.com/downloads/zulu) - OpenJDK builds for Windows, Linux, and Mac OS X.

[#](#logging) Logging
---------------------

*Libraries that log the behavior of an application.*

* [Apache Log4j 2在新窗口打开](https://logging.apache.org/log4j) - Complete rewrite with a powerful plugin and configuration architecture.
* [Graylog在新窗口打开](https://www.graylog.org) - Open-source aggregator suited for extended role and permission management.
* [Kibana在新窗口打开](https://www.elastic.co/products/kibana) - Analyzes and visualizes log files. Some features require payment.
* [Logback在新窗口打开](https://logback.qos.ch) - Robust logging library with interesting configuration options via Groovy.
* [Logbook在新窗口打开](https://github.com/zalando/logbook) - Extensible, open-source library for HTTP request and response logging.
* [Logstash在新窗口打开](https://www.elastic.co/products/logstash) - Tool for managing log files.
* [SLF4J在新窗口打开](https://www.slf4j.org) - Abstraction layer/simple logging facade.
* [tinylog在新窗口打开](http://www.tinylog.org) - Lightweight logging framework with static logger class.
* [Tracer在新窗口打开](https://github.com/zalando/tracer) - Call tracing and log correlation in distributed systems.

[#](#machine-learning) Machine Learning
---------------------------------------

*Tools that provide specific statistical algorithms for learning from data.*

* [Apache Flink在新窗口打开](https://flink.apache.org) - Fast, reliable, large-scale data processing engine.
* [Apache Mahout在新窗口打开](https://mahout.apache.org) - Scalable algorithms focused on collaborative filtering, clustering and classification.
* [Apache Spark在新窗口打开](https://spark.apache.org) - Data analytics cluster-computing framework.
* [DatumBox在新窗口打开](http://www.datumbox.com) - Provides several algorithms and pre-trained models for natural language processing.
* [DeepDive在新窗口打开](http://deepdive.stanford.edu) - Creates structured information from unstructured data and integrates it into an existing database.
* [Deeplearning4j在新窗口打开](https://deeplearning4j.org) - Distributed and multi-threaded deep learning library.
* [H2O在新窗口打开](https://www.h2o.ai) - Analytics engine for statistics over big data.
* [JSAT在新窗口打开](https://github.com/EdwardRaff/JSAT) - Algorithms for pre-processing, classification, regression, and clustering with support for multi-threaded execution.
* [Oryx 2在新窗口打开](https://github.com/OryxProject/oryx) - Framework for building real-time, large-scale machine learning applications. Includes end-to-end applications for collaborative filtering, classification, regression, and clustering.
* [Smile在新窗口打开](https://haifengl.github.io/smile) - The Statistical Machine Intelligence and Learning Engine provides a set of machine learning algorithms and a visualization library.
* [Weka在新窗口打开](https://www.cs.waikato.ac.nz/ml/weka) - Collection of algorithms for data mining tasks ranging from pre-processing to visualization.

[#](#messaging) Messaging
-------------------------

*Tools that help send messages between clients to ensure protocol independency.*

* [Aeron在新窗口打开](https://github.com/real-logic/Aeron) - Efficient, reliable, unicast and multicast message transport.
* [Apache ActiveMQ在新窗口打开](https://activemq.apache.org) - Message broker that implements JMS and converts synchronous to asynchronous communication.
* [Apache Camel在新窗口打开](https://camel.apache.org) - Glues together different transport APIs via Enterprise Integration Patterns.
* [Apache Kafka在新窗口打开](https://kafka.apache.org) - High-throughput distributed messaging system.
* [Apache Pulsar在新窗口打开](https://pulsar.apache.org) - Distributed pub/sub-messaging system.
* [Apache RocketMQ在新窗口打开](https://rocketmq.apache.org/) - A fast, reliable, and scalable distributed messaging platform.
* [EventBus在新窗口打开](https://github.com/greenrobot/EventBus) - Simple publish/subscribe event bus.
* [Hermes在新窗口打开](http://hermes.allegro.tech) - Fast and reliable message broker built on top of Kafka.
* [JeroMQ在新窗口打开](https://github.com/zeromq/jeromq) - Implementation of ZeroMQ.
* [Nakadi在新窗口打开](https://github.com/zalando/nakadi) - Provides a RESTful API on top of Kafka.
* [Smack在新窗口打开](https://github.com/igniterealtime/Smack) - Cross-platform XMPP client library.

[#](#miscellaneous) Miscellaneous
---------------------------------

*Everything else.*

* [Codename One在新窗口打开](https://www.codenameone.com) - Cross-platform solution for writing native mobile apps.
* [CQEngine在新窗口打开](https://github.com/npgall/cqengine) - Ultra-fast, SQL-like queries on Java collections.
* [Design Patterns在新窗口打开](https://github.com/iluwatar/java-design-patterns) - Implementation and explanation of the most common design patterns.
* [Failsafe在新窗口打开](https://github.com/jhalterman/failsafe) - Simple failure handling with retries and circuit breakers.
* [FF4J在新窗口打开](http://www.ff4j.org) - Feature Flags for Java.
* [FizzBuzz Enterprise Edition在新窗口打开](https://github.com/EnterpriseQualityCoding/FizzBuzzEnterpriseEdition) - No-nonsense implementation of FizzBuzz made by serious businessmen for serious business purposes.
* [J2ObjC在新窗口打开](https://github.com/google/j2objc) - Java-to-Objective-C translator for porting Android libraries to iOS.
* [JavaX在新窗口打开](http://javax.ai1.lol) - Reinventing and extending Java with a focus on simplicity.
* [JBake在新窗口打开](http://jbake.org) - Static website generator.
* [JBot在新窗口打开](https://github.com/ramswaroop/jbot) - Framework for building chatbots.
* [Jimfs在新窗口打开](https://github.com/google/jimfs) - In-memory file system.
* [Joda-Money在新窗口打开](http://www.joda.org/joda-money) - Basic currency and money classes and algorithms not provided by the JDK.
* [JPad在新窗口打开](http://jpad.io) - Snippet runner.
* [LightAdmin在新窗口打开](http://lightadmin.org) - Pluggable CRUD UI library for rapid application development.
* [Maven Wrapper在新窗口打开](https://github.com/takari/maven-wrapper) - Analogue of Gradle Wrapper for Maven, allows building projects without installing maven.
* [Membrane Service Proxy在新窗口打开](https://github.com/membrane/service-proxy) - An open-source, reverse-proxy framework written in Java.
* [MinimalFTP在新窗口打开](https://github.com/Guichaguri/MinimalFTP) - Lightweight, small and customizable FTP server.
* [Modern Java - A Guide to Java 8在新窗口打开](https://github.com/winterbe/java8-tutorial) - Popular Java 8 guide.
* [Modernizer在新窗口打开](https://github.com/andrewgaul/modernizer-maven-plugin) - Detect uses of legacy Java APIs.
* [Multi-OS Engine在新窗口打开](https://software.intel.com/en-us/multi-os-engine) - An open-source, cross-platform engine to develop native mobile (iOS, Android, etc.) apps.
* [OpenRefine在新窗口打开](http://openrefine.org) - Tool for working with messy data: cleaning, transforming, extending it with web services and linking it to databases.
* [Polyglot for Maven在新窗口打开](https://github.com/takari/polyglot-maven) - Extensions for Maven 3.3.1+ that allows writing the POM model in dialects other than XML.
* [Smooks在新窗口打开](https://github.com/smooks/smooks) - Extensible framework for building applications that process data which means bindings, transformations, message processing and enrichment.
* [Togglz在新窗口打开](https://www.togglz.org) - Implementation of the Feature Toggles pattern.
* [TypeTools在新窗口打开](https://github.com/jhalterman/typetools) - Tools for resolving generic types.
* [XMLBeam在新窗口打开](https://github.com/SvenEwald/xmlbeam) - Processes XML by using annotations or XPath within code.
* [OctoLinker在新窗口打开](https://github.com/OctoLinker/browser-extension) - Browser extension which allows to navigate through code on GitHub more efficiently.

[#](#microservice) Microservice
-------------------------------

*Tools for creating and managing microservices.*

* [Apollo在新窗口打开](https://spotify.github.io/apollo) - Libraries for writing composable microservices.
* [consul-api在新窗口打开](https://github.com/Ecwid/consul-api) - Client for the [Consul在新窗口打开](https://www.consul.io) API: a distributed, highly available and datacenter-aware registry/discovery service.
* [Eureka在新窗口打开](https://github.com/Netflix/eureka) - REST-based service registry for resilient load balancing and failover.
* [Lagom在新窗口打开](https://www.lightbend.com/lagom) - Framework for creating microservice-based systems.
* [Micronaut在新窗口打开](http://micronaut.io) - Modern full-stack framework with focus on modularity, minimal memory footprint and startup time.

[#](#monitoring) Monitoring
---------------------------

*Tools that monitor applications in production.*

* [AppDynamics ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.appdynamics.com) - Performance monitor.
* [Automon在新窗口打开](https://github.com/stevensouza/automon) - Combines the power of AOP with monitoring and/or logging tools.
* [BugSnag ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.bugsnag.com) - Exception and error monitoring with an integration of several third party tools for a better workflow and a free hobbyist tier.
* [LeakCanary在新窗口打开](https://github.com/square/leakcanary) - Memory leak detection.
* [Failsafe Actuator在新窗口打开](https://github.com/zalando-incubator/failsafe-actuator) - Out of the box monitoring of Failsafe Circuit Breaker in Spring-Boot environment.
* [Glowroot在新窗口打开](https://glowroot.org) - Open-source Java APM.
* [inspectIT在新窗口打开](http://www.inspectit.rocks) - Captures detailed run-time information via hooks that can be changed on the fly. It supports tracing over multiple systems via the OpenTracing API and can correlate the data with end user monitoring.
* [Instrumental ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://instrumentalapp.com) - Real-time Java application performance monitoring. A commercial service with free development accounts.
* [JavaMelody在新窗口打开](https://github.com/javamelody/javamelody) - Performance monitoring and profiling.
* [jmxtrans在新窗口打开](https://github.com/jmxtrans/jmxtrans) - Connect to multiple JVMs and query them for their attributes via JMX. Its query language is based on JSON, which allows non-Java programmers to access the JVM attributes. Supports different output writes, including Graphite, Ganglia, and StatsD.
* [Jolokia在新窗口打开](https://jolokia.org) - JMX over REST.
* [Kamon在新窗口打开](http://www.kamon.io) - Tool for monitoring applications running on the JVM.
* [Metrics在新窗口打开](http://metrics.dropwizard.io) - Expose metrics via JMX or HTTP and send them to a database.
* [New Relic ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://newrelic.com) - Performance monitor.
* [nudge4j在新窗口打开](https://github.com/lorenzoongithub/nudge4j) - Remote developer console from the browser for Java 8 via bytecode injection.
* [OverOps ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.overops.com) - In-production error monitoring and debugging.
* [Pinpoint在新窗口打开](https://github.com/naver/pinpoint) - Open-source APM tool.
* [Prometheus在新窗口打开](https://prometheus.io) - Provides a multi-dimensional data model, DSL, autonomous server nodes and much more.
* [SPM ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://sematext.com/spm) - Performance monitor with distributing transaction tracing for JVM apps.
* [Stagemonitor在新窗口打开](https://github.com/stagemonitor/stagemonitor) - Open-source performance monitoring and transaction tracing for JVM apps.
* [Sysmon在新窗口打开](https://github.com/palantir/Sysmon) - Lightweight platform monitoring tool for Java VMs.
* [zipkin在新窗口打开](https://zipkin.io) - Distributed tracing system which gathers timing data needed to troubleshoot latency problems in microservice architectures.

[#](#native) Native
-------------------

*For working with platform-specific native libraries.*

* [JavaCPP在新窗口打开](https://github.com/bytedeco/javacpp) - Provides efficient and easy access to native C++.
* [JNA在新窗口打开](https://github.com/java-native-access/jna) - Work with native libraries without writing JNI. Also provides interfaces to common system libraries.
* [JNR在新窗口打开](https://github.com/jnr/jnr-ffi) - Work with native libraries without writing JNI. Also provides interfaces to common system libraries. Same goals as JNA, but faster, and serves as the basis for the upcoming [Project Panama在新窗口打开](http://openjdk.java.net/projects/panama).

[#](#natural-language-processing) Natural Language Processing
-------------------------------------------------------------

*Libraries that specialize in processing text.*

* [CogCompNLP在新窗口打开](https://github.com/CogComp/cogcomp-nlp) - Provides common annotators for plain text input.
* [CoreNLP在新窗口打开](https://nlp.stanford.edu/software/corenlp.shtml) - Provides a set of fundamental tools for tasks like tagging, named entity recognition, and sentiment analysis.
* [DKPro在新窗口打开](https://dkpro.github.io) - Collection of reusable NLP tools for linguistic pre-processing, machine learning, lexical resources, etc.
* [LingPipe在新窗口打开](http://alias-i.com/lingpipe) - Toolkit for tasks ranging from POS tagging to sentiment analysis.

[#](#networking) Networking
---------------------------

*Libraries for building network servers.*

* [Comsat在新窗口打开](https://github.com/puniverse/comsat) - Integrates standard Java web-related APIs with Quasar fibers and actors.
* [Dubbo在新窗口打开](https://github.com/alibaba/dubbo) - High-performance RPC framework.
* [Finagle在新窗口打开](https://github.com/twitter/finagle) - Extensible RPC system for constructing high-concurrency servers. It implements uniform client and server APIs for several protocols, and is protocol-agnostic to simplify implementation of new protocols.
* [Grizzly在新窗口打开](https://javaee.github.io/grizzly) - NIO framework. Used as a network layer in Glassfish.
* [gRPC在新窗口打开](https://github.com/grpc/grpc-java) - RPC framework based on protobuf and HTTP/2.
* [KryoNet在新窗口打开](https://github.com/EsotericSoftware/kryonet) - Provides a clean and simple API for efficient TCP and UDP client/server network communication using NIO and Kryo.
* [MINA在新窗口打开](https://mina.apache.org) - Abstract, event-driven async I/O API for network operations over TCP/IP and UDP/IP via Java NIO.
* [Netty在新窗口打开](https://netty.io) - Framework for building high-performance network applications.
* [Nifty在新窗口打开](https://github.com/facebook/nifty) - Implementation of Thrift clients and servers on Netty.
* [sshj在新窗口打开](https://github.com/hierynomus/sshj) - Programatically use SSH, SCP or SFTP.
* [TLS Channel在新窗口打开](https://github.com/marianobarrios/tls-channel) - Implements a ByteChannel interface over SSLEngine, enabling easy-to-use (socket-like) TLS.
* [Undertow在新窗口打开](http://undertow.io) - Web server providing both blocking and non-blocking APIs based on NIO. Used as a network layer in WildFly.
* [urnlib在新窗口打开](https://github.com/slub/urnlib) - Represent, parse and encode URNs, as in RFC 2141.

[#](#orm) ORM
-------------

*APIs that handle the persistence of objects.*

* [Apache Cayenne在新窗口打开](https://cayenne.apache.org) - Provides a clean, static API for data access. Also includes a GUI Modeler for working with database mappings, and DB reverse engineering and generation.
* [Ebean在新窗口打开](https://ebean-orm.github.io) - Provides simple and fast data access.
* [EclipseLink在新窗口打开](https://www.eclipse.org/eclipselink) - Supports a number of persistence standards: JPA, JAXB, JCA and SDO.
* [Hibernate在新窗口打开](http://hibernate.org/orm) - Robust and widely used, with an active community.
* [MyBatis在新窗口打开](http://www.mybatis.org/mybatis-3) - Couples objects with stored procedures or SQL statements.
* [SimpleFlatMapper在新窗口打开](https://github.com/arnaudroger/SimpleFlatMapper) - Simple database and CSV mapper.

[#](#paas) PaaS
---------------

*Java platform as a service.*

* [AWS Elastic Beanstalk ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://aws.amazon.com/elasticbeanstalk) - AWS-based, with support for Tomcat and Jetty.
* [AWS Lambda ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://aws.amazon.com/lambda) - Serverless computation.
* [Google App Engine ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://cloud.google.com) - PaaS on Google's infrastructure.
* [Heroku ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.heroku.com) - Abstract computing environments.
* [Jelastic ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://jelastic.com) - Supports Tomcat, Jetty, GlassFish, JBoss, TomEE and WildFly.
* [OpenShift Enterprise ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.openshift.com) - On-premise solution.

[#](#pdf) PDF
-------------

*Tools to help with PDF file creation.*

* [Apache FOP在新窗口打开](https://xmlgraphics.apache.org/fop) - Creates PDFs from XSL-FO.
* [Apache PDFBox在新窗口打开](https://pdfbox.apache.org) - Toolbox for creating and manipulating PDFs.
* [Dynamic Jasper在新窗口打开](http://dynamicjasper.com) - Abstraction layer to JasperReports.
* [DynamicReports在新窗口打开](http://dynamicreports.org) - Simplifies JasperReports.
* [flyingsaucer在新窗口打开](https://github.com/flyingsaucerproject/flyingsaucer) - XML/XHTML and CSS 2.1 renderer.
* [iText ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://itextpdf.com) - Creates PDF files programmatically.
* [JasperReports在新窗口打开](https://community.jaspersoft.com/project/jasperreports-library) - Complex reporting engine.

[#](#performance-analysis) Performance analysis
-----------------------------------------------

*Tools for performance analysis, profiling and benchmarking.*

* [fastThread ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](http://fastthread.io) - Analyze and visualize thread dumps with a free cloud-based upload interface.
* [GCeasy ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](http://gceasy.io) - Tool to analyze and visualize GC logs. It provides a free cloud-based upload interface.
* [honest-profiler在新窗口打开](https://github.com/RichardWarburton/honest-profiler) - A low-overhead, bias-free sampling profiler.
* [jHiccup在新窗口打开](https://github.com/giltene/jHiccup) - Logs and records platform JVM stalls.
* [JITWatch在新窗口打开](https://github.com/AdoptOpenJDK/jitwatch) - Analyze the JIT compiler optimisations made by the HotSpot JVM.
* [JMH在新窗口打开](http://openjdk.java.net/projects/code-tools/jmh) - a Java harness for building, running, and analysing nano/micro/milli/macro benchmarks written in Java and other languages targeting the JVM.
* [JProfiler ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.ej-technologies.com/products/jprofiler/overview.html) - Database profiling for JDBC, JPA and NoSQL, with JEE support.
* [LatencyUtils在新窗口打开](https://github.com/LatencyUtils/LatencyUtils) - Utilities for latency measurement and reporting.
* [XRebel ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://zeroturnaround.com/software/xrebel) - Real-time profiling for web applications, with an in-browser widget.
* [YourKit Java Profiler ![c](https://cdn.rawgit.com/akullpp/23246ca832bda82bb505230bf3538e2a/raw/d9bcdb769bf025292f9c6bc1290f01f1fcd1f864/commercial.svg)在新窗口打开](https://www.yourkit.com/features) - Profiler for any application running on the JVM.

[#](#platform) Platform
-----------------------

*Frameworks that are suites of multiple libraries encompassing several categories.*

### [#](#apache-commons) Apache Commons

* [Pool在新窗口打开](http://commons.apache.org/proper/commons-pool) - Generic object pooling component.
* [BCEL在新窗口打开](http://commons.apache.org/proper/commons-bcel) - Byte Code Engineering Library - analyze, create, and manipulate Java class files.
* [Codec在新窗口打开](http://commons.apache.org/proper/commons-codec) - General encoding/decoding algorithms (for example phonetic, base64, URL).
* [Compress在新窗口打开](http://commons.apache.org/proper/commons-compress) - Defines an API for working with tar, zip and bzip2 files.
* [IO在新窗口打开](http://commons.apache.org/proper/commons-io) - Collection of I/O utilities.
* [Configuration在新窗口打开](http://commons.apache.org/proper/commons-configuration) - Reading of configuration/preferences files in various formats.
* [VFS在新窗口打开](http://commons.apache.org/proper/commons-vfs) - Virtual File System component for treating files, FTP, SMB, ZIP and such like as a single logical file system.
* [Jelly在新窗口打开](http://commons.apache.org/proper/commons-jelly) - XML based scripting and processing engine.
* [CSV在新窗口打开](http://commons.apache.org/proper/commons-csv) - Component for reading and writing comma separated value files.
* [JCS在新窗口打开](http://commons.apache.org/proper/commons-jcs) - Java Caching System.
* [Email在新窗口打开](http://commons.apache.org/proper/commons-email) - Library for sending e-mail from Java.
* [DbUtils在新窗口打开](http://commons.apache.org/proper/commons-dbutils) - JDBC helper library.
* [FileUpload在新窗口打开](http://commons.apache.org/proper/commons-fileupload) - File upload capability for your servlets and web applications.
* [Lang在新窗口打开](http://commons.apache.org/proper/commons-lang) - Provides extra functionality for classes in java.lang.
* [Jexl在新窗口打开](http://commons.apache.org/proper/commons-jexl) - Expression language which extends the Expression Language of the JSTL.
* [CLI在新窗口打开](http://commons.apache.org/proper/commons-cli) - Command-line arguments parser.
* [Validator在新窗口打开](http://commons.apache.org/proper/commons-validator) - Framework to define validators and validation rules in an xml file.
* [Net在新窗口打开](http://commons.apache.org/proper/commons-net) - Collection of network utilities and protocol implementations.
* [RNG在新窗口打开](https://commons.apache.org/proper/commons-rng) - Commons Rng provides implementations of pseudo-random numbers generators.
* [RDF在新窗口打开](https://commons.apache.org/proper/commons-rdf) - Common implementation of RDF 1.1 that could be implemented by systems on the JVM.
* [Weaver在新窗口打开](http://commons.apache.org/proper/commons-weaver) - Provides an easy way to enhance (weave) compiled bytecode.
* [BeanUtils在新窗口打开](http://commons.apache.org/proper/commons-beanutils) - Easy-to-use wrappers around the Java reflection and introspection APIs.
* [Collections在新窗口打开](http://commons.apache.org/proper/commons-collections) - Extends or augments the Java Collections Framework.
* [DBCP在新窗口打开](http://commons.apache.org/proper/commons-dbcp) - Database connection pooling services.
* [Math在新窗口打开](http://commons.apache.org/proper/commons-math) - Lightweight, self-contained mathematics and statistics components.
* [Exec在新窗口打开](http://commons.apache.org/proper/commons-exec) - API for dealing with external process execution and environment management in Java.
* [Logging在新窗口打开](https://en.wikipedia.org/wiki/Apache_Commons_Logging) Wrapper around a variety of logging API implementations.
* [OGNL在新窗口打开](http://commons.apache.org/proper/commons-ognl) - An Object-Graph Navigation Language.
* [JCI在新窗口打开](http://commons.apache.org/proper/commons-jci) - Java Compiler Interface.
* [Daemon在新窗口打开](http://commons.apache.org/proper/commons-daemon) - Alternative invocation mechanism for unix-daemon-like java code.
* [Functor在新窗口打开](http://commons.apache.org/proper/commons-functor) - A functor is a function that can be manipulated as an object, or an object representing a single, generic function.
* [Digester在新窗口打开](http://commons.apache.org/proper/commons-digester) - XML-to-Java-object mapping utility.
* [BSF在新窗口打开](http://commons.apache.org/proper/commons-bsf) - Bean Scripting Framework - interface to scripting languages, including JSR-223.
* [Imaging在新窗口打开](http://commons.apache.org/proper/commons-imaging) - A pure-Java image library.
* [SCXML在新窗口打开](http://commons.apache.org/proper/commons-scxml) - An implementation of the State Chart XML specification aimed at creating and maintaining a Java SCXML engine.
* [JXPath在新窗口打开](http://commons.apache.org/proper/commons-jxpath) - Utilities for manipulating Java Beans using the XPath syntax.
* [Chain在新窗口打开](http://commons.apache.org/proper/commons-chain) - Chain of Responsibility pattern implementation.
* [Proxy在新窗口打开](http://commons.apache.org/proper/commons-proxy) - Library for creating dynamic proxies.
* [BeanUtils2在新窗口打开](http://commons.apache.org/sandbox/commons-beanutils2) - Redesign of Commons BeanUtils.
* [ClassScan在新窗口打开](http://commons.apache.org/sandbox/commons-classscan) - Find Class interfaces, methods, fields, and annotations without loading.
* [CLI2在新窗口打开](http://commons.apache.org/sandbox/commons-cli2) Redesign of Commons CLI.
* [Convert在新窗口打开](http://commons.apache.org/sandbox/commons-convert) - Commons-Convert aims to provide a single library dedicated to the task of converting an object of one type to another.
* [Finder在新窗口打开](http://commons.apache.org/sandbox/commons-finder) - Java library inspired by the UNIX find command.
* [Flatfile在新窗口打开](http://commons.apache.org/sandbox/commons-flatfile) - Java library for working with flat data structures.
* [Graph在新窗口打开](http://commons.apache.org/sandbox/commons-graph) - A general purpose Graph APIs and algorithms.
* [I18n在新窗口打开](http://commons.apache.org/sandbox/commons-i18n) - Adds the feature of localized message bundles that consist of one or many localized texts that belong together.
* [Id在新窗口打开](http://commons.apache.org/sandbox/commons-id) - Id is a component used to generate identifiers.
* [Javaflow在新窗口打开](http://commons.apache.org/sandbox/commons-javaflow) - Continuation implementation to capture the state of the application.
* [JNet在新窗口打开](http://commons.apache.org/sandbox/commons-jnet) - JNet allows to use dynamically register url stream handlers through the java.net API.
* [Monitoring在新窗口打开](http://commons.apache.org/sandbox/commons-monitoring) - Monitoring aims to provide a simple but extensible monitoring solution for Java applications.
* [Nabla在新窗口打开](http://commons.apache.org/sandbox/commons-nabla) - Nabla provides automatic differentiation classes that can generate derivative of any function implemented in the Java language.
* [OpenPGP在新窗口打开](http://commons.apache.org/sandbox/commons-openpgp) - Interface to signing and verifying data using OpenPGP.
* [Performance在新窗口打开](http://commons.apache.org/sandbox/commons-performance) - A small framework for microbenchmark clients, with implementations for Commons DBCP and Pool.
* [Pipeline在新窗口打开](http://commons.apache.org/sandbox/commons-pipeline) - Provides a set of pipeline utilities designed around work queues that run in parallel to sequentially process data objects.

### [#](#other) Other

* [CUBA Platform在新窗口打开](https://cuba-platform.com) - High-level framework for developing enterprise applications with a rich web interface, based on Spring, EclipseLink and Vaadin.
* [Light-Java在新窗口打开](https://github.com/networknt/light-java) - A fast, lightweight and productive microservices framework with built-in [security在新窗口打开](https://github.com/networknt/light-oauth2).
* [Orienteer在新窗口打开](https://github.com/OrienteerBAP/Orienteer) - Open-source business application platform for rapid configuration/development of CRM, ERP, LMS and other applications.
* [Spring在新窗口打开](https://spring.io/projects) - Provides many packages for dependency injection, aspect-oriented programming, security, etc.

[#](#processes) Processes
-------------------------

*Libraries that help the management of operating system processes.*

* [ch.vorburger.exec在新窗口打开](https://github.com/vorburger/ch.vorburger.exec) - Convenient API around Apache Commons Exec.
* [zt-exec在新窗口打开](https://github.com/zeroturnaround/zt-exec) - Provides a unified API to Apache Commons Exec and ProcessBuilder.
* [zt-process-killer在新窗口打开](https://github.com/zeroturnaround/zt-process-killer) - Stops processes started from Java or the system processes via PID.

[#](#reactive-libraries) Reactive libraries
-------------------------------------------

*Libraries for developing reactive applications.*

* [Akka在新窗口打开](https://akka.io) - Toolkit and runtime for building concurrent, distributed, fault-tolerant and event-driven applications.
* [Reactive Streams在新窗口打开](https://github.com/reactive-streams/reactive-streams-jvm) - Provides a standard for asynchronous stream processing with non-blocking backpressure.
* [Reactor在新窗口打开](https://projectreactor.io) - Library for building reactive fast-data applications.
* [RxJava在新窗口打开](https://github.com/ReactiveX/RxJava) - Allows for composing asynchronous and event-based programs using observable sequences.
* [vert.x在新窗口打开](http://vertx.io) - Polyglot event-driven application framework.

[#](#rest-frameworks) REST Frameworks
-------------------------------------

*Frameworks specifically for creating RESTful services.*

* [Dropwizard在新窗口打开](https://dropwizard.github.io/dropwizard) - Opinionated framework for setting up modern web applications with Jetty, Jackson, Jersey and Metrics.
* [Jersey在新窗口打开](https://jersey.github.io) - JAX-RS reference implementation.
* [Microserver在新窗口打开](https://github.com/aol/micro-server) — A convenient, extensible microservices plugin system for Spring & Spring Boot. With more than 30 plugins and growing, it supports both micro-monolith and pure microservices styles.
* [Rapidoid在新窗口打开](https://www.rapidoid.org) - A simple, secure and extremely fast framework consisting of an embedded HTTP server, GUI components and dependency injection.
* [rest.li在新窗口打开](https://github.com/linkedin/rest.li) - Framework for building robust, scalable RESTful architectures using typesafe bindings and asynchronous, non-blocking IO with an end-to-end developer workflow that promotes clean practices, uniform interface design and consistent data modeling.
* [RESTEasy在新窗口打开](https://resteasy.jboss.org) - Fully certified and portable implementation of the JAX-RS specification.
* [RestExpress在新窗口打开](https://github.com/RestExpress/RestExpress) - Thin wrapper on the JBoss Netty HTTP stack that provides scaling and performance.
* [Restlet Framework在新窗口打开](https://github.com/restlet/restlet-framework-java) - Pioneering framework with powerful routing and filtering capabilities, and a unified client and server API.
* [Spark在新窗口打开](http://sparkjava.com) - Sinatra inspired framework.
* [Crnk在新窗口打开](http://www.crnk.io) - Implementation of the JSON API specification to build resource-oriented REST endpoints with sorting, filtering, paging, linking, object graphs, type-safety, bulk updates, integrations and more.
* [Swagger在新窗口打开](https://swagger.io) - Standard, language-agnostic interface to REST APIs.

[#](#science) Science
---------------------

*Libraries for scientific computing, analysis and visualization.*

* [DataMelt在新窗口打开](http://jwork.org/dmelt) - Environment for scientific computation, data analysis and data visualization.
* [Erdos在新窗口打开](https://github.com/Erdos-Graph-Framework/Erdos) - Modular, light and easy graph framework for theoretic algorithms.
* [GraphStream在新窗口打开](http://graphstream-project.org) - Library for modeling and analyzing dynamic graphs.
* [JFreeChart在新窗口打开](http://www.jfree.org/jfreechart) - 2D chart library for Swing, JavaFX and server-side applications.
* [JGraphT在新窗口打开](https://github.com/jgrapht/jgrapht) - Graph library that provides mathematical graph-theory objects and algorithms.
* [JGraphX在新窗口打开](https://github.com/jgraph/jgraphx) - Library for visualizing (mainly Swing) and interacting with node-edge graphs.
* [Mines Java Toolkit在新窗口打开](https://github.com/MinesJTK/jtk) - Library for geophysical scientific computation, visualization and digital signal analysis.
* [Morpheus在新窗口打开](http://www.zavtech.com/morpheus/docs) - Provides a versatile two-dimensional memory efficient tabular data structure called a DataFrame to enable efficient in-memory analytics for scientific computing on the JVM.
* [Tablesaw在新窗口打开](https://github.com/lwhite1/tablesaw) - Includes a data-frame, an embedded column store, and hundreds of methods to transform, summarize, or filter data.

[#](#search) Search
-------------------

*Engines that index documents for search and analysis.*

* [Apache Lucene在新窗口打开](https://lucene.apache.org) - High-performance, full-featured, cross-platform, text search engine library.
* [Apache Solr在新窗口打开](https://lucene.apache.org/solr) - Enterprise search engine optimized for high-volume traffic.
* [Elasticsearch在新窗口打开](https://www.elastic.co) - Distributed, multitenant-capable, full-text search engine with a RESTful web interface and schema-free JSON documents.

[#](#security) Security
-----------------------

*Libraries that handle security, authentication, authorization or session management.*

* [Apache Shiro在新窗口打开](https://shiro.apache.org) - Performs authentication, authorization, cryptography and session management.
* [Bouncy Castle在新窗口打开](https://www.bouncycastle.org/java.html) - All-purpose cryptographic library and JCA provider offering a wide range of functions, from basic helpers to PGP/SMIME operations.
* [Cryptomator在新窗口打开](https://cryptomator.org) - Multiplatform, transparent, client-side encryption of files in the cloud.
* [Hdiv在新窗口打开](https://github.com/hdiv/hdiv) - Runtime application that repels application security risks included in the OWASP Top 10, including SQL injection, cross-site scripting, cross-site request forgery, data tampering, and brute force attacks.
* [jjwt在新窗口打开](https://github.com/jwtk/jjwt) - JSON web token for Java and Android.
* [Jwks RSA在新窗口打开](https://github.com/auth0/jwks-rsa-java) - JSON Web Key Set parser.
* [Keycloak在新窗口打开](https://keycloak.jboss.org) - Integrated SSO and IDM for browser apps and RESTful web services.
* [Keyczar在新窗口打开](https://github.com/google/keyczar) - Easy-to-use, safe encryption framework with key versioning.
* [Keywhiz在新窗口打开](https://github.com/square/keywhiz) - System for distributing and managing secrets.
* [Nbvcxz在新窗口打开](https://github.com/GoSimpleLLC/nbvcxz) - Advanced password strength estimation.
* [OACC在新窗口打开](http://oaccframework.org) - Provides permission-based authorization services.
* [pac4j在新窗口打开](https://github.com/pac4j/pac4j) - Security engine.
* [PicketLink在新窗口打开](http://picketlink.org) - Umbrella project for security and identity management.
* [SecurityBuilder在新窗口打开](https://github.com/tersesystems/securitybuilder) - Fluent Builder API for JCA and JSSE classes and especially X.509 certificates.
* [Themis在新窗口打开](https://github.com/cossacklabs/themis) - Multi-platform high-level cryptographic library provides easy-to-use encryption for protecting sensitive data: secure messaging with forward secrecy, secure data storage (AES256GCM); suits for building end-to-end encrypted applications.
* [Tink在新窗口打开](http://github.com/google/tink) - Provides a simple and misuse-proof API for common cryptographic tasks.
* [Vault在新窗口打开](https://www.vaultproject.io) - Secures, stores, and tightly controls access to tokens, passwords, certificates, API keys, and other secrets. It handles leasing, key revocation, key rolling, and auditing. Through a unified API, users can access an encrypted Key/Value store and network encryption-as-a-service, or generate AWS IAM/STS credentials, SQL/NoSQL databases, X.509 certificates, SSH credentials, and more.

[#](#serialization) Serialization
---------------------------------

*Libraries that handle serialization with high efficiency.*

* [FlatBuffers在新窗口打开](https://github.com/google/flatbuffers) - Memory-efficient serialization library that can access serialized data without unpacking and parsing it.
* [FST在新窗口打开](https://github.com/RuedigerMoeller/fast-serialization) - JDK-compatible, high-performance object graph serialization.
* [Kryo在新窗口打开](https://github.com/EsotericSoftware/kryo) - Fast and efficient object graph serialization framework.
* [MessagePack在新窗口打开](https://github.com/msgpack/msgpack-java) - Efficient binary serialization format.
* [PHP Serializer在新窗口打开](https://github.com/marcospassos/java-php-serializer) - Serializing objects in the PHP serialization format.

[#](#server) Server
-------------------

*Servers specifically used to deploy applications.*

* [Apache Tomcat在新窗口打开](https://tomcat.apache.org) - Robust, all-round server for Servlet and JSP.
* [Apache TomEE在新窗口打开](https://tomee.apache.org) - Tomcat plus Java EE.
* [Jetty在新窗口打开](https://www.eclipse.org/jetty) - Provides a Web server and javax.servlet container, plus support for HTTP/2, WebSocket, OSGi, JMX, JNDI, JAAS and many other integrations.
* [nanohttpd在新窗口打开](https://github.com/NanoHttpd/nanohttpd) - Tiny, easily embeddable HTTP server.
* [WebSphere Liberty在新窗口打开](https://developer.ibm.com/wasdev) - Lightweight, modular server developed by IBM.
* [WildFly在新窗口打开](http://www.wildfly.org) - Formerly known as JBoss and developed by Red Hat with extensive Java EE support.

[#](#template-engine) Template Engine
-------------------------------------

*Tools that substitute expressions in a template.*

* [Handlebars.java在新窗口打开](https://jknack.github.io/handlebars.java) - Logicless and semantic Mustache templates.
* [Jade4J在新窗口打开](https://github.com/neuland/jade4j) - Implementation of Pug (formerly known as Jade).
* [Jtwig在新窗口打开](http://jtwig.org) - Modular, configurable and fully tested template engine.
* [Pebble在新窗口打开](http://www.mitchellbosecke.com/pebble/home) - Inspired by Twig and separates itself with its inheritance feature and its easy-to-read syntax. It ships with built-in autoescaping for security and it includes integrated support for internationalization.
* [Thymeleaf在新窗口打开](http://www.thymeleaf.org) - Aims to be a substitute for JSP and works for XML files.

[#](#testing) Testing
---------------------

*Tools that test from model to the view.*

### [#](#asynchronous) Asynchronous

*Tools that simplify testing asynchronous services.*

* [Awaitility在新窗口打开](https://github.com/jayway/awaitility) - DSL for synchronizing asynchronous operations.
* [ConcurrentUnit在新窗口打开](https://github.com/jhalterman/concurrentunit) - Toolkit for testing multi-threaded and asynchronous applications.
* [GreenMail在新窗口打开](http://www.icegreen.com/greenmail) - In-memory email server for integration testing. Supports SMTP, POP3 and IMAP including SSL.
* [Hoverfly Java在新窗口打开](https://github.com/SpectoLabs/hoverfly-java) - Native bindings for Hoverfly, a proxy which allows you to simulate HTTP services.
* [REST Assured在新窗口打开](https://github.com/jayway/rest-assured) - DSL for easy testing of REST/HTTP services.

### [#](#bdd) BDD

*Testing for the software development process that emerged from TDD and was heavily influenced by DDD and OOAD.*

* [Cucumber在新窗口打开](https://github.com/cucumber/cucumber-jvm) - Provides a way to describe features in a plain language which customers can understand.
* [Cukes-REST在新窗口打开](https://github.com/ctco/cukes-rest) - A collection of Gherkin steps for REST-service testing using Cucumber.
* [J8Spec在新窗口打开](https://github.com/j8spec/j8spec) - Follows a Jasmine-like syntax.
* [JBehave在新窗口打开](http://jbehave.org) - Extensively configurable framework that describes stories.
* [JGiven在新窗口打开](http://jgiven.org) - Provides a fluent API which allows for simpler composition.
* [Lamdba Behave在新窗口打开](https://github.com/RichardWarburton/lambda-behave) - Aims to provide a fluent API to write tests in long and descriptive sentences that read like plain English.

### [#](#fixtures) Fixtures

*Everything related to the creation and handling of random data.*

* [Beanmother在新窗口打开](https://github.com/keepcosmos/beanmother) - Sets up beans from YAML fixtures.
* [Fixture Factory在新窗口打开](https://github.com/six2six/fixture-factory) - Generates fake objects from a template.
* [JFairy在新窗口打开](https://github.com/Codearte/jfairy) - Fake data generator.
* [Randomized Testing在新窗口打开](https://github.com/randomizedtesting/randomizedtesting) - JUnit test runner and plugins for running JUnit tests with pseudo-randomness.
* [Java Faker在新窗口打开](https://github.com/DiUS/java-faker) - A port of Ruby's fake data generator.

### [#](#frameworks) Frameworks

*Provide environments to run tests for a specific use case.*

* [ArchUnit在新窗口打开](https://github.com/TNG/ArchUnit) - Test library for specifying and asserting architecture rules.
* [Apache JMeter在新窗口打开](http://jmeter.apache.org) - Functional testing and performance measurements.
* [Arquillian在新窗口打开](http://arquillian.org) - Integration and functional testing platform for Java EE containers.
* [Citrus在新窗口打开](https://citrusframework.org) - Integration testing framework that focuses on both client- and server-side messaging.
* [Gatling在新窗口打开](https://gatling.io) - Load testing tool designed for ease of use, maintainability and high performance.
* [JUnit在新窗口打开](http://junit.org) - Common testing framework.
* [Pact JVM在新窗口打开](https://github.com/DiUS/pact-jvm) - Consumer-driven contract testing.
* [PIT在新窗口打开](http://pitest.org) - Fast mutation-testing framework for evaluating fault-detection abilities of existing JUnit or TestNG test suites.

### [#](#matchers) Matchers

*Libraries that provide custom matchers.*

* [AssertJ在新窗口打开](https://joel-costigliola.github.io/assertj) - Fluent assertions that improve readability.
* [JSONAssert在新窗口打开](http://jsonassert.skyscreamer.org) - Simplifies testing JSON strings.
* [Truth在新窗口打开](https://github.com/google/truth) - Google's assertion and proposition framework.

### [#](#miscellaneous-1) Miscellaneous

*Other stuff related to testing.*

* [Mutability Detector在新窗口打开](https://github.com/MutabilityDetector/MutabilityDetector) - Reports whether instances of a given class are immutable.
* [raml-tester在新窗口打开](https://github.com/nidi3/raml-tester) - Tests if a request/response matches a given RAML definition.
* [TestContainers在新窗口打开](https://github.com/testcontainers/testcontainers-java) - Provides throwaway instances of common databases, Selenium web browsers, or anything else that can run in a Docker container.
* [pojo-tester在新窗口打开](http://www.pojo.pl) - Automatically performs tests on basic POJO methods.

### [#](#mocking) Mocking

*Tools which mock collaborators to help testing single, isolated units.*

* [JMockit在新窗口打开](http://jmockit.github.io) - Integration testing, API mocking and faking, and code coverage.
* [Mockito在新窗口打开](https://github.com/mockito/mockito) - Mocking framework that lets you write tests with a clean and simple API.
* [MockServer在新窗口打开](https://www.mock-server.com) - Allows mocking of systems integrated with HTTPS.
* [Moco在新窗口打开](https://github.com/dreamhead/moco) - Concise web services for stubs and mocks.
* [PowerMock在新窗口打开](https://github.com/jayway/powermock) - Mocks static methods, constructors, final classes and methods, private methods, and removal of static initializers.
* [WireMock在新窗口打开](http://wiremock.org) - Stubs and mocks web services.

### [#](#parameterization) Parameterization

*Simplifies the writing of parameterized tests.*

* [Burst在新窗口打开](https://github.com/square/burst) - A unit testing library for varying test data.
* [junit-dataprovider在新窗口打开](https://github.com/TNG/junit-dataprovider) - A TestNG-like data provider/runner for JUnit.
* [JUnitParams在新窗口打开](https://pragmatists.github.io/JUnitParams) - Creates readable and maintainable parametrised tests.

[#](#utility) Utility
---------------------

*Libraries which provide general utility functions.*

* [bucket4j在新窗口打开](https://github.com/vladimir-bukhtoyarov/bucket4j) - Rate limiting library based on token-bucket algorithm.
* [cactoos在新窗口打开](http://www.cactoos.org) - Collection of object-oriented primitives.
* [CRaSH在新窗口打开](http://www.crashub.org) - Provides a shell into a JVM that's running CRaSH. Used by Spring Boot and others.
* [Dex在新窗口打开](https://github.com/PatMartin/Dex) - Java/JavaFX tool capable of powerful ETL and data visualization.
* [Embulk在新窗口打开](http://www.embulk.org) - Bulk data loader that helps data transfer between various databases, storages, file formats, and cloud services.
* [fswatch在新窗口打开](https://github.com/vorburger/ch.vorburger.fswatch) - Micro library to watch for directory file system changes, simplifying java.nio.file.WatchService
* [Gephi在新窗口打开](https://github.com/gephi/gephi) - Cross-platform for visualizing and manipulating large graph networks.
* [Guava在新窗口打开](https://github.com/google/guava) - Collections, caching, primitives support, concurrency libraries, common annotations, string processing, I/O, and more.
* [JADE在新窗口打开](http://jade.tilab.com) - Framework and environment for building and debugging multi-agent systems.
* [JavaVerbalExpressions在新窗口打开](https://github.com/VerbalExpressions/JavaVerbalExpressions) - Library that helps with constructing difficult regular expressions.
* [JGit在新窗口打开](https://eclipse.org/jgit) - A lightweight, pure Java library implementing the Git version control system.
* [minio-java在新窗口打开](https://github.com/minio/minio-java) - Provides simple APIs to access any Amazon S3-compatible object storage server.
* [Protégé在新窗口打开](https://protege.stanford.edu) - Provides an ontology editor and a framework to build knowledge-based systems.
* [Underscore-java在新窗口打开](https://github.com/javadev/underscore-java) - Port of Underscore.js functions.

[#](#version-managers) Version Managers
---------------------------------------

*Utilities that help create the development shell environment and switch between different Java versions.*

* [jabba在新窗口打开](https://github.com/shyiko/jabba) - Java Version Manager inspired by nvm. Supports Mac OS X, Linux and Windows.
* [jenv在新窗口打开](https://github.com/gcuisinier/jenv) - Java Version Manager inspired by rbenv. Can configure globally or per project. Tested on Debian and Mac OS X.
* [SDKMan在新窗口打开](https://github.com/sdkman/sdkman-cli) - Java Version Manager inspired by RVM and rbenv. Supports UNIX-based platforms and Windows.

[#](#web-crawling) Web Crawling
-------------------------------

*Libraries that analyze the content of websites.*

* [Apache Nutch在新窗口打开](https://nutch.apache.org) - Highly extensible, highly scalable web crawler for production environments.
* [Crawler4j在新窗口打开](https://github.com/yasserg/crawler4j) - Simple and lightweight web crawler.
* [jsoup在新窗口打开](https://jsoup.org) - Scrapes, parses, manipulates and cleans HTML.
* [StormCrawler在新窗口打开](http://stormcrawler.net) - SDK for building low-latency and scalable web crawlers.
* [webmagic在新窗口打开](https://github.com/code4craft/webmagic) - Scalable crawler with downloading, url management, content extraction and persistent.

[#](#web-frameworks) Web Frameworks
-----------------------------------

*Frameworks that handle the communication between the layers of a web application.*

* [Apache Tapestry在新窗口打开](https://tapestry.apache.org) - Component-oriented framework for creating dynamic, robust, highly scalable web applications.
* [Apache Wicket在新窗口打开](https://wicket.apache.org) - Component-based web application framework similar to Tapestry, with a stateful GUI.
* [Blade在新窗口打开](https://github.com/biezhi/blade) - Lightweight, modular framework that aims to be elegant and simple.
* [Bootique在新窗口打开](http://bootique.io) - Minimally opinionated framework for runnable apps.
* [Firefly在新窗口打开](http://www.fireflysource.com) - Asynchronous framework for rapid development of high-performance web application.
* [Grails在新窗口打开](https://grails.org) - Groovy framework that provides a highly productive environment by favoring convention over configuration, no XML and support for mixins.
* [Jooby在新窗口打开](http://jooby.org) - Scalable, fast and modular micro-framework that offers multiple programming models.
* [Ninja在新窗口打开](http://www.ninjaframework.org) - Full-stack web framework.
* [Pippo在新窗口打开](http://www.pippo.ro) - Small, highly modularized, Sinatra-like framework.
* [Play在新窗口打开](https://www.playframework.com) - Built on Akka, it provides predictable and minimal resource consumption (CPU, memory, threads) for highly-scalable applications in Java and Scala.
* [PrimeFaces在新窗口打开](https://primefaces.org) - JSF framework with both free and commercial/support versions and frontend components.
* [Ratpack在新窗口打开](https://ratpack.io) - Set of libraries that facilitate fast, efficient, evolvable and well-tested HTTP applications.
* [Takes在新窗口打开](https://github.com/yegor256/takes) - Opinionated web framework which is built around the concepts of True Object-Oriented Programming and immutability.
* [Vaadin在新窗口打开](https://vaadin.com/home) - Event-driven framework built on top of GWT. Uses server-side architecture with Ajax on the client side.

[#](#resources) Resources
=========================

[#](#awesome-lists) Awesome Lists
---------------------------------

*Awesome lists related to the Java & JVM ecosystem.*

* [Awesome Gradle Plugins在新窗口打开](https://github.com/ksoichiro/awesome-gradle)
* [AwesomeJavaFX在新窗口打开](https://github.com/mhrimaz/AwesomeJavaFX)
* [Awesome JVM在新窗口打开](https://github.com/deephacks/awesome-jvm)
* [Awesome Microservices在新窗口打开](https://github.com/mfornos/awesome-microservices)
* [Awesome REST在新窗口打开](https://github.com/marmelab/awesome-rest)
* [Awesome Selenium在新窗口打开](https://github.com/christian-bromann/awesome-selenium)
* [ciandcd在新窗口打开](https://github.com/ciandcd/awesome-ciandcd)
* [Useful Java Links在新窗口打开](https://github.com/Vedenin/useful-java-links)

[#](#communities) Communities
-----------------------------

*Active discussions.*

* [r/java在新窗口打开](https://www.reddit.com/r/java) - Subreddit for the Java community.
* [stackoverflow在新窗口打开](https://stackoverflow.com/questions/tagged/java) - Question/answer platform.
* [VirtualJUG在新窗口打开](https://virtualjug.com) - Virtual Java User Group.

[#](#frontends) Frontends
-------------------------

*Websites that provide a frontend for this list. Please note, there won't be an official website. We don't associate with a particular website and everybody is allowed to create one.*

* [java.libhunt.com在新窗口打开](https://java.libhunt.com)

[#](#influential-books) Influential Books
-----------------------------------------

*Books that made a big impact and are still worth reading.*

* [Core Java Volume I--Fundamentals在新窗口打开](https://www.amazon.com/Core-Java-I-Fundamentals-10th/dp/0134177304)
* [Core Java, Volume II--Advanced Features在新窗口打开](https://www.amazon.com/Core-Java-II-Advanced-Features-10th/dp/0134177290)
* [Effective Java (3rd Edition)在新窗口打开](https://www.amazon.com/Effective-Java-3rd-Joshua-Bloch/dp/0134685997)
* [Java Concurrency in Practice在新窗口打开](https://www.amazon.com/Java-Concurrency-Practice-Brian-Goetz/dp/0321349601)
* [Thinking in Java在新窗口打开](https://www.amazon.com/Thinking-Java-Edition-Bruce-Eckel/dp/0131872486)

[#](#podcasts-and-screencasts) Podcasts and Screencasts
-------------------------------------------------------

*Something to look at or listen to while programming.*

* [Java Off Heap在新窗口打开](http://www.javaoffheap.com)
* [Marco Behler's Screencasts在新窗口打开](https://www.marcobehler.com/series) - Screencasts about modern Java development.
* [The Java Council在新窗口打开](https://virtualjug.com/podcast)
* [The Java Posse在新窗口打开](http://www.javaposse.com) - Discontinued as of 02/2015.

[#](#twitter) Twitter
---------------------

*Active accounts to follow. Descriptions from Twitter.*

* [Adam Bien在新窗口打开](https://twitter.com/AdamBien) - Freelance author, JavaOne Rockstar speaker, consultant, Java Champion.
* [Aleksey Shipilëv在新窗口打开](https://twitter.com/shipilev) - Performance geek, benchmarking czar, concurrency bug hunter.
* [Antonio Goncalves在新窗口打开](https://twitter.com/agoncal) - Java Champion, JUG Leader, Devoxx France, Java EE 6/7, JCP, Author.
* [Arun Gupta在新窗口打开](https://twitter.com/arungupta) - Java Champion, JavaOne Rockstar, JUG Leader, Devoxx4Kids-er, VP of Developer Advocacy at Couchbase.
* [Brian Goetz在新窗口打开](https://twitter.com/BrianGoetz) - Java Language Architect at Oracle.
* [Bruno Borges在新窗口打开](https://twitter.com/brunoborges) - Product Manager/Java Jock at Oracle.
* [Chris Richardson在新窗口打开](https://twitter.com/crichardson) - Software architect, consultant, and serial entrepreneur, Java Champion, JavaOne Rock Star, \*POJOs in Action- author.
* [Ed Burns在新窗口打开](https://twitter.com/edburns) - Consulting Member of the Technical Staff at Oracle.
* [Eugen Paraschiv在新窗口打开](https://twitter.com/baeldung) - Author of the Spring Security Course.
* [Heinz Kabutz在新窗口打开](https://twitter.com/heinzkabutz) - Java Champion, speaker, author of The Java Specialists' Newsletter, concurrency performance expert.
* [Holly Cummins在新窗口打开](https://twitter.com/holly_cummins) - Technical Lead of IBM London's Bluemix Garage, Java Champion, developer, author, JavaOne rockstar.
* [James Weaver在新窗口打开](https://twitter.com/JavaFXpert) - Java/JavaFX/IoT developer, author and speaker.
* [Java EE在新窗口打开](https://twitter.com/Java_EE) - Official Java EE Twitter account.
* [Java Magazine在新窗口打开](https://twitter.com/Oraclejavamag) - Official Java Magazine account.
* [Java在新窗口打开](https://twitter.com/java) - Official Java Twitter account.
* [Javin Paul在新窗口打开](https://twitter.com/javinpaul) - Well-known Java blogger.
* [Josh Long在新窗口打开](https://twitter.com/starbuxman) - Spring Advocate at Pivotal, author of O'Reilly's Cloud Native Java- and Building Microservices with Spring Boot, JavaOne Rock Star.
* [Lukas Eder在新窗口打开](https://twitter.com/lukaseder) - Java Champion, speaker, JUG.ch co-leader, Founder and CEO Data Geekery (jOOQ).
* [Mario Fusco在新窗口打开](https://twitter.com/mariofusco) - RedHatter, JUG coordinator, frequent speaker and author.
* [Mark Heckler在新窗口打开](https://twitter.com/MkHeck) - Pivotal Principal Technologist and Developer Advocate, conference speaker, published author, and Java Champion, focusing on Internet of Things and the cloud.
* [Mark Reinhold在新窗口打开](https://twitter.com/mreinhold) - Chief Architect, Java Platform Group, Oracle.
* [Markus Eisele在新窗口打开](https://twitter.com/myfear) - Java EE evangelist, Red Hat.
* [Martijn Verburg在新窗口打开](https://twitter.com/karianna) - London JUG co-leader, speaker, author, Java Champion and much more.
* [Martin Thompson在新窗口打开](https://twitter.com/mjpt777) - Pasty faced performance gangster.
* [Monica Beckwith在新窗口打开](https://twitter.com/mon_beck) - Performance consultant, JavaOne Rock Star.
* [OpenJDK在新窗口打开](https://twitter.com/OpenJDK) - Official OpenJDK account.
* [Peter Lawrey在新窗口打开](https://twitter.com/PeterLawrey) - Peter Lawrey, Java performance expert.
* [Randy Shoup在新窗口打开](https://twitter.com/randyshoup) - Stitch Fix VP Engineering, speaker, JavaOne Rock Star.
* [Reza Rahman在新窗口打开](https://twitter.com/reza_rahman) - Java EE/GlassFish/WebLogic evangelist, author, speaker, open source hacker.
* [Simon Maple在新窗口打开](https://twitter.com/sjmaple) - Java Champion, VirtualJUG founder, LJC leader, RebelLabs author.
* [Stephen Colebourne在新窗口打开](https://twitter.com/jodastephen) - Java Champion, speaker.
* [Trisha Gee在新窗口打开](https://twitter.com/trisha_gee) - Java Champion and speaker.
* [Venkat Subramaniam在新窗口打开](https://twitter.com/venkat_s) - Author, University of Houston professor, MicroSoft MVP award recipient, JavaOne Rock Star, Java Champion.

[#](#websites) Websites
-----------------------

*Sites to read.*

* [Google Java Style在新窗口打开](https://google.github.io/styleguide/javaguide.html)
* [InfoQ在新窗口打开](https://www.infoq.com)
* [Java Algorithms and Clients在新窗口打开](https://algs4.cs.princeton.edu/code)
* [Java, SQL, and jOOQ在新窗口打开](https://blog.jooq.org)
* [Java.net在新窗口打开](https://community.oracle.com/community/java)
* [Javalobby在新窗口打开](https://dzone.com/java-jdk-development-tutorials-tools-news)
* [JavaWorld在新窗口打开](https://www.javaworld.com)
* [JAXenter在新窗口打开](https://jaxenter.com)
* [RebelLabs在新窗口打开](https://zeroturnaround.com/rebellabs)
* [The Takipi Blog在新窗口打开](http://blog.takipi.com)
* [TheServerSide.com在新窗口打开](http://www.theserverside.com)
* [Vanilla Java在新窗口打开](https://vanilla-java.github.io)
* [Voxxed在新窗口打开](https://www.voxxed.com)

[#](#contributing) Contributing
===============================

Contributions are very welcome!

Please have a look at the [CONTRIBUTING在新窗口打开](https://github.com/akullpp/awesome-java/blob/master/CONTRIBUTING.md) guidelines.