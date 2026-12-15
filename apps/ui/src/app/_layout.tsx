import { Slot } from 'expo-router'
import { SafeAreaView, StyleSheet } from 'react-native'

export default function RootLayout() {
  return (
    <SafeAreaView style={StyleSheet.absoluteFillObject}>
      <Slot />
    </SafeAreaView>
  )
}
