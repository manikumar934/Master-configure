const test = require('node:test');
const assert = require('node:assert/strict');
const { health } = require('../app');

test('health reports the service as ready', () => {
  assert.deepEqual(health(), {
    status: 'ok',
    service: 'jenkins-two-agent-sample'
  });
});
