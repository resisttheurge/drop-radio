import { waitForPortOpen } from '@nx/node/utils'

/* eslint-disable */
var __TEARDOWN_MESSAGE__: string

module.exports = async function () {
  // Start services that that the app needs to run (e.g. database, docker-compose, etc.).
  console.log('\nSetting up...\n')

  const host = process.env.PROXY_HOST ?? 'localhost'
  const port = process.env.PROXY_WEB_PORT
    ? Number(process.env.PROXY_WEB_PORT)
    : 8081
  await waitForPortOpen(port, { host })

  // Hint: Use `globalThis` to pass variables to global teardown.
  globalThis.__TEARDOWN_MESSAGE__ = '\nTearing down...\n'
}
