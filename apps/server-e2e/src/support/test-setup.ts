/* eslint-disable */
import axios from 'axios'

module.exports = async function () {
  // Configure axios for tests to use.
  const host = process.env.PROXY_HOST ?? 'localhost'
  const port = process.env.PROXY_WEB_PORT ?? '8081'
  axios.defaults.baseURL = `http://${host}:${port}`
  axios.defaults.headers.common.HOST = process.env.PROXY_SERVER_HOST ?? host
}
