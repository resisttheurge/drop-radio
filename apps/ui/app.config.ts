import { ConfigContext, ExpoConfig } from 'expo/config/index'

export default ({ config }: ConfigContext): ExpoConfig => ({
  ...config,
  name: config.name ?? 'Drop Radio',
  slug: config.slug ?? 'drop-radio-ui',
  extra: {
    SERVER_URL: process.env.SERVER_URL
  },
  web: {
    ...config.web,
    output: process.argv.includes('start') ? 'single' : 'static',
  },
})
