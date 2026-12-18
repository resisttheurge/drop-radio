import Constants from 'expo-constants'
import { useMemo, useState } from 'react'
import { SafeAreaView, useColorScheme } from 'react-native'
import { Audio } from 'react-native-audio-api'
import invariant from 'tiny-invariant'
import StreamPlayer from '../components/StreamPlayer'

const SERVER_URL = Constants.expoConfig?.extra?.SERVER_URL
invariant(SERVER_URL, 'Environment variable SERVER_URL is not set')
const streamUrl = new URL('./live/index.m3u8?cookieCheck=1', SERVER_URL + '/')

export const App = () => {
  const colorScheme = useColorScheme()
  const style = useMemo(
    () => ({
      backgroundColor: colorScheme === 'dark' ? '#070707' : '#d4d4d4',
    }),
    [colorScheme]
  )
  const [hash, setHash] = useState(Math.random())

  return (
    <SafeAreaView
      style={[
        {
          flex: 1,
        },
        style,
      ]}
    >
      <Audio
        key={hash}
        source={streamUrl.href}
        autoPlay
        onError={() => setHash(Math.random())}
      >
        <StreamPlayer />
      </Audio>
    </SafeAreaView>
  )
}

export default App
