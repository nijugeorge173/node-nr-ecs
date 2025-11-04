'use strict'

const fs = require('fs');

/**
 * Read New Relic license key from Docker secret or environment variable
 */
function getNewRelicLicenseKey() {
  // Try to read from Docker secret first
  try {
    if (fs.existsSync('/run/secrets/newrelic_license_key')) {
      return fs.readFileSync('/run/secrets/newrelic_license_key', 'utf8').trim();
    }
  } catch (err) {
    console.warn('Could not read New Relic license key from Docker secret:', err.message);
  }

  // Fall back to environment variable
  return process.env.NEW_RELIC_LICENSE_KEY;
}

/**
 * New Relic agent configuration.
 *
 * See lib/config/default.js in the agent distribution for a more complete
 * description of configuration variables and their potential values.
 */
exports.config = {
  /**
   * Array of application names.
   */
  app_name: [process.env.NEW_RELIC_APP_NAME || 'Node NR ECS App'],

  /**
   * Your New Relic license key.
   */
  license_key: getNewRelicLicenseKey(),

  /**
   * This setting controls distributed tracing.
   * Distributed tracing lets you see the path that a request takes through your
   * distributed system. Enabling distributed tracing changes the behavior of some
   * New Relic features, so carefully consult the transition guide before you enable
   * this feature: https://docs.newrelic.com/docs/transition-guide-distributed-tracing
   * Default is false.
   */
  distributed_tracing: {
    /**
     * Enables/disables distributed tracing.
     *
     * @env NEW_RELIC_DISTRIBUTED_TRACING_ENABLED
     */
    enabled: true
  },

  /**
   * Configure logging for New Relic agent
   */
  logging: {
    /**
     * Level at which to log. 'trace' is most useful to New Relic when diagnosing
     * issues with the agent, 'info' and higher will impose the least overhead on
     * production applications.
     */
    level: process.env.NEW_RELIC_LOG_LEVEL || 'info',
    /**
     * Disable file logging to avoid permission issues in containers
     */
    enabled: process.env.NEW_RELIC_LOG_ENABLED !== 'false'
  },

  /**
   * When true, all request headers except for those listed in attributes.exclude
   * will be captured for all traces, unless otherwise specified in a destination's
   * attributes include/exclude lists.
   */
  allow_all_headers: true,

  attributes: {
    /**
     * Prefix of attributes to exclude from all destinations. Allows * as wildcard
     * at end of string.
     */
    exclude: [
      'request.headers.cookie',
      'request.headers.authorization',
      'request.headers.proxyAuthorization',
      'request.headers.setCookie*',
      'request.headers.x*',
      'response.headers.cookie',
      'response.headers.authorization',
      'response.headers.proxyAuthorization',
      'response.headers.setCookie*'
    ]
  }
}