import { useCallback, useEffect, useMemo, useRef } from 'react'
import {
  Animated,
  Easing,
  Pressable,
  StyleSheet,
  useColorScheme,
} from 'react-native'

import { isPlaybackActive, useAudioTagContext } from 'react-native-audio-api'
import { useRotation } from '../hooks/useRotation'

export enum StreamPlayerState {
  Init = 'init',
  Error = 'error',
  Loading = 'loading',
  Playing = 'playing',
  Paused = 'paused',
}

export function StreamPlayer() {
  const colorScheme = useColorScheme()
  const icon = useMemo(
    () =>
      colorScheme === 'dark'
        ? require('../../assets/images/spinner_dark.png')
        : require('../../assets/images/spinner_light.png'),
    [colorScheme]
  )

  const { playbackState, play, pause, setMuted } = useAudioTagContext()

  const { rpm, rotation } = useRotation()
  const opacity = useRef(new Animated.Value(1)).current
  const scale = useRef(new Animated.Value(1)).current
  const translation = useRef(new Animated.ValueXY({ x: 0, y: 0 })).current
  const backgroundColor = useRef(new Animated.Value(0)).current

  const onPressIn = useCallback(() => {
    Animated.parallel([
      Animated.spring(opacity, {
        toValue: 0.8,
        useNativeDriver: true,
      }),
      Animated.spring(scale, {
        toValue: 1.2,
        useNativeDriver: true,
      }),
    ]).start()
  }, [opacity, scale])

  const onPress = useCallback(() => {
    if (isPlaybackActive(playbackState)) {
      pause()
    } else {
      play()
    }
  }, [playbackState, play, pause])

  const onLongPress = useCallback(() => {
    setMuted(true)
  }, [setMuted])

  const onPressOut = useCallback(() => {
    setMuted(false)
    Animated.parallel([
      Animated.spring(opacity, {
        toValue: 1,
        useNativeDriver: true,
      }),
      Animated.spring(scale, {
        toValue: 1,
        useNativeDriver: true,
      }),
    ]).start()
  }, [opacity, scale, setMuted])

  const resetRpmAnim = useMemo(
    () =>
      Animated.timing(rpm, {
        toValue: 0,
        easing: Easing.out(Easing.exp),
        duration: 333.3,
        useNativeDriver: true,
      }),
    [rpm]
  )

  const resetOpacityAnim = useMemo(
    () =>
      Animated.timing(opacity, {
        toValue: 1,
        easing: Easing.out(Easing.exp),
        duration: 333.3,
        useNativeDriver: true,
      }),
    [opacity]
  )

  const resetScaleAnim = useMemo(
    () =>
      Animated.timing(scale, {
        toValue: 1,
        easing: Easing.out(Easing.exp),
        duration: 333.3,
        useNativeDriver: true,
      }),
    [scale]
  )

  const resetBackgroundColorAnim = useMemo(
    () =>
      Animated.timing(backgroundColor, {
        toValue: 0,
        easing: Easing.out(Easing.exp),
        duration: 333.3,
        useNativeDriver: false,
      }),
    [backgroundColor]
  )

  const resetAllAnim = useMemo(
    () =>
      Animated.parallel([
        resetRpmAnim,
        resetOpacityAnim,
        resetScaleAnim,
        resetBackgroundColorAnim,
      ]),
    [resetRpmAnim, resetOpacityAnim, resetScaleAnim, resetBackgroundColorAnim]
  )

  const playAnimation = useMemo(
    () =>
      Animated.parallel([
        resetOpacityAnim,
        resetScaleAnim,
        resetBackgroundColorAnim,
        Animated.sequence([
          Animated.timing(rpm, {
            toValue: 33.33,
            duration: 333.3,
            easing: Easing.in(Easing.exp),
            useNativeDriver: true,
          }),
          Animated.loop(
            Animated.sequence([
              Animated.timing(rpm, {
                toValue: 33.33,
                duration: 0,
                useNativeDriver: true,
              }),
              Animated.timing(rpm, {
                toValue: 444.4,
                easing: Easing.inOut(Easing.bounce),
                duration: 1111000,
                useNativeDriver: true,
              }),
              Animated.timing(rpm, {
                toValue: 33.33,
                easing: Easing.inOut(Easing.bounce),
                duration: 1111000,
                useNativeDriver: true,
              }),
            ])
          ),
        ]),
      ]),
    [resetOpacityAnim, resetScaleAnim, resetBackgroundColorAnim, rpm]
  )

  const loadingAnimation = useMemo(
    () =>
      Animated.parallel([
        resetScaleAnim,
        resetRpmAnim,
        resetBackgroundColorAnim,
        Animated.loop(
          Animated.sequence([
            Animated.timing(opacity, {
              toValue: 0,
              duration: 111,
              easing: Easing.inOut(Easing.sin),
              useNativeDriver: true,
            }),
            Animated.timing(opacity, {
              toValue: 1,
              duration: 111,
              easing: Easing.inOut(Easing.sin),
              useNativeDriver: true,
            }),
          ])
        ),
      ]),
    [resetScaleAnim, resetRpmAnim, resetBackgroundColorAnim, opacity]
  )

  const pausedAnimation = useMemo(
    () =>
      Animated.parallel([
        resetScaleAnim,
        resetRpmAnim,
        resetBackgroundColorAnim,
        Animated.loop(
          Animated.sequence([
            Animated.timing(opacity, {
              toValue: 0,
              duration: 2222,
              easing: Easing.inOut(Easing.sin),
              useNativeDriver: true,
            }),
            Animated.timing(opacity, {
              toValue: 1,
              duration: 2222,
              easing: Easing.inOut(Easing.sin),
              useNativeDriver: true,
            }),
          ])
        ),
      ]),
    [resetScaleAnim, resetRpmAnim, resetBackgroundColorAnim, opacity]
  )

  const errorAnimation = useMemo(
    () =>
      Animated.parallel([
        resetRpmAnim,
        resetOpacityAnim,
        resetScaleAnim,
        Animated.spring(backgroundColor, {
          toValue: 1,
          useNativeDriver: false,
        }),
      ]),
    [resetRpmAnim, resetOpacityAnim, resetScaleAnim, backgroundColor]
  )

  useEffect(() => {
    switch (playbackState) {
      case 'playing':
        playAnimation.start()
        break
      case 'paused':
        pausedAnimation.start()
        break
      case 'buffering':
        loadingAnimation.start()
        break
      default:
        resetAllAnim.start()
    }
  }, [
    playAnimation,
    resetAllAnim,
    loadingAnimation,
    errorAnimation,
    pausedAnimation,
    playbackState,
  ])

  return (
    <Animated.View style={[styles.container, {}]}>
      <Pressable
        onPressIn={onPressIn}
        onLongPress={onLongPress}
        onPressOut={onPressOut}
        onPress={onPress}
      >
        <Animated.Image
          style={[
            styles.dcMan,
            {
              transform: [
                {
                  rotate: rotation.interpolate({
                    inputRange: [0, 1],
                    outputRange: ['0deg', '360deg'],
                  }),
                },
                { scale },
                { translateX: translation.x },
                { translateY: translation.y },
              ],
              opacity,
            },
          ]}
          source={icon}
        />
      </Pressable>
    </Animated.View>
  )
}

const styles = StyleSheet.create({
  container: {
    overflow: 'hidden',
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  dcMan: {
    flex: 1,
  },
})

export default StreamPlayer
