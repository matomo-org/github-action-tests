### Matomo GitHub Action Tests

This action is able to run certain test suites for Matomo or any Matomo plugin.

### Inputs

  * **test-type**

    Specifies the test types to run. This can be any of the following:

    - UI
    - PluginTests
    - JS
    - Client
    - UnitTests
    - SystemTestsPlugins
    - SystemTestsCore
    - IntegrationTestsCore
    - IntegrationTestsPlugins


  * **plugin-name**

    Needs to be provided when running tests for a certain plugin only. If not provided tests will run for Matomo itself.


  * **matomo-test-branch**

    When running tests for a plugin, this option defines which version of Matomo should be used for running the tests.

    It can either be a specific branch or tag name (like `4.x-dev` or `4.13.1`) or one of this magic keywords:

    - **minimum_required_matomo**

      This will automatically try to determine the minimum required Matomo version for your plugin. This is done by looking at the version requirement in `plugin.json`

      If a version is defined in `plugin.json` this version will be tried to check out. If e.g. `>=4.0.0-b1,<5.0.0-b1` is defined it will try to check out `4.0.0-b1`.

      In case the defined version can not be found. e.g. the tag `4.0.0-b1` is not available, it will first try to check out the stable version (if beta provided). e.g. `4.0.0` in this example. If that would also fail it falls back to the development branch of that major version. If that branch does not exist either, it falls back to `5.x-dev`.

    - **maximum_supported_matomo**

      This will automatically try to identify the maximum supported Matomo version for your plugin. This is also done by looking at the version requirement in `plugin.json`

      If a specific version is defined in `plugin.json` this version will be tried to check out. If e.g. `>=4.0.0-b1,<4.7.0` is defined it will try to check out `4.7.0` if a newer version has already been released. If no newer version is available it falls back using the development branch like below.

      In case the upper bound defines that the plugin is compatible with a full major version, e.g. `>=4.0.0-b1,<5.0.0-b1`, tests will automatically run against the development branch of the supported major version. In this case it would be `4.x-dev`.

      Should the defined limits of a plugin contain more than one major releases, e.g. `>=4.4.0,<6.0.0-b1`, the development branch of the latest support Matomo version will be used. `5.x-dev` in that case.


  * **php-version**

    Defines the PHP version to set up for testing. (Not needed for Client tests)

    Use `matomo5_min_php`/`matomo5_max_php` (Matomo 5) or `matomo6_min_php`/`matomo6_max_php` (Matomo 6) to resolve to the centrally managed minimum or maximum PHP versions supported by Matomo tests. The alias table is `scripts/bash/resolve_php_version.sh`, so anything else needing these versions can resolve the same table instead of copying it.

    The action uses `shivammathur/setup-php` to set up PHP. You can find supported PHP versions here: https://github.com/shivammathur/setup-php#tada-php-support


  * **node-version**

    Defines the Node version to set up for testing. (Not needed for PHP tests)


  * **redis-service**

    Defines if a redis master and sentinel server should be set up before testing.


  * **mysql-service**

    Defines if a MySQL server should be set up before testing. If so a MySQL 5.7 server using tmpfs will be set up.


  * **runner-mysql**

    With this input set to `true` (default), a job that asks for the MySQL version the runner ships (8.0 on `ubuntu-24.04`) starts that MySQL on tmpfs, with the same settings as the container, instead of pulling one. Other versions, MariaDB, TiDB and a non-UTC `mysql-timezone` use the container. So does a job where starting the runner's MySQL fails. Set it to `false` to always use the container.


  * **service-image-cache**

    The database and redis images are pulled with up to 3 attempts. With this input set to `true` (default), the action loads them from the repository's Actions cache when pulling keeps failing. Push and scheduled runs store one copy per image there when it has none yet, which pull requests then read from their base branch or the default branch. A stored copy is not refreshed, so for a moving tag like `mariadb:10.6` it can be older than the latest release. Set it to `false` to skip the cache.


  * **mysql-driver**

    Defines which Mysql adapter Matomo should use to connect to the database. Can be set to `PDO_MYSQL` (default) or `MYSQLI`.


  * **mysql-timezone**

    Timezone for the database container, e.g. `Pacific/Auckland`. Defaults to `UTC`, which is what CI has always run, so leaving it unset changes nothing.

    Matomo stores datetimes in `log_visit` and elsewhere in UTC, but SQL that reads a date back out of those columns can depend on the server's timezone. Because CI runs UTC, that class of bug passes here and only shows up for users whose database server is not on UTC. Setting a non-UTC value makes the server report that zone via `@@system_time_zone` while leaving `@@global.time_zone` at `SYSTEM`, which is how such a server is really configured.


  * **upload-artifacts**

    If set to true produced artifacts will be uploaded to https://build-artifacts.matomo.org

    This is only relevant for test types: UI, PluginTests, SystemTestsPlugins and SystemTestsCore


  * **artifacts-protected**

    If artifacts should be uploaded to https://build-artifacts.matomo.org this option defines if the artifacts should be hidden behind a login. Only needed for premium plugins.


  * **artifacts-pass**

    If artifacts should be uploaded to https://build-artifacts.matomo.org this option needs to contain the correct upload password.


  * **dependent-plugins**

    Additional plugins to check out before testing. Plugins need to be provided as a comma separated list of their slugs.

    E.g. "matomo-org/plugin-CustomVariables" or "matomo-org/plugin-CustomVariables,nickname/PluginName"

    Repositories must be named as `PluginName` or `plugin-PluginName` for this to work.


  * **github-token**

    If a dependant plugin is a private repository, this option needs to contain a GitHub access token having access to that repo.

    For security reasons this option should not be provided in plain text, but using a repository secret instead.

  * **setup-script**

    This option can contain the path to a bash script that should be executed before running the tests.

    This can be used by plugin to set up additional requirements. Like e.g. LoginLdap plugin requires a Ldap server for running tests.


  * **ui-test-options**

    Additional options to provide for UI tests. This can be used to split up UI tests in multiple builds like used in core.


  * **phpunit-test-options**

    Additional options to provide for PHPUnit tests. This can be used to provide debugging options for PHPUnit.


  * **report-deprecations**

    Set to `true` to report PHP deprecations that Matomo hides by default on PHP 8.4 and later. It sets `MATOMO_REPORT_DEPRECATIONS=1` for the tests and the web server they call. Useful for checking a new PHP version, typically from a manually dispatched workflow. Requires a Matomo version that reads the variable.


### Example usage for a Plugin
```yaml
  PluginTests:
    runs-on: ubuntu-20.04
    strategy:
      fail-fast: false
      matrix:
        php: [ '7.2', '8.1' ]
        target: ['minimum_required_matomo', 'maximum_supported_matomo']
    steps:
      - uses: actions/checkout@v3
        with:
          lfs: true
          persist-credentials: false
      - name: Run tests
        uses: matomo-org/github-action-tests@main
        with:
          plugin-name: 'PluginName'
          php-version: ${{ matrix.php }}
          test-type: 'PluginTests'
          matomo-test-branch: ${{ matrix.target }}
          artifacts-pass: ${{ secrets.ARTIFACTS_PASS }}
          upload-artifacts: ${{ matrix.php == '7.2' && matrix.target == 'maximum_supported_matomo' }}
          artifacts-protected: true
          dependent-plugins: 'slug/plugin-AdditionalPlugin'
          github-token: ${{ secrets.TESTS_ACCESS_TOKEN || secrets.GITHUB_TOKEN }}
```
