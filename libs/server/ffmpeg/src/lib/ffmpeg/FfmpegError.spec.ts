import { Arbitrary } from 'fast-check'
import { it, fc } from '@fast-check/jest'

import { FfmpegError } from './FfmpegError'

describe('FfmpegError', () => {
  it.prop([arbHLSStreamError()])(
    'should create an instance with the correct name',
    (error) => {
      expect(error.name).toBe('FfmpegError')
    }
  )

  it.prop([arbHLSStreamError()])('should inherit from Error', (error) => {
    expect(error instanceof Error).toBe(true)
  })

  it.prop([arbHLSStreamErrorWithMessage()])(
    'should accept a custom message',
    ([message, error]) => {
      expect(error.message).toBe(message)
    }
  )

  it.prop([arbHLSStreamErrorWithOptions()])(
    'should accept options',
    ([options, error]) => {
      expect(error.cause).toBe(options.cause)
    }
  )
})

function arbErrorOptions(
  cause: Arbitrary<unknown> = fc.anything()
): Arbitrary<ErrorOptions> {
  return fc.record({ cause })
}

function arbHLSStreamError({
  message = fc.string(),
  errorOptions = fc.option(arbErrorOptions()),
}: {
  message?: Arbitrary<string>
  errorOptions?: Arbitrary<ErrorOptions | undefined>
} = {}): Arbitrary<FfmpegError> {
  return fc
    .tuple(message, errorOptions)
    .map(([msg, options]) => new FfmpegError(msg, options))
}

function arbHLSStreamErrorWithMessage(
  message: Arbitrary<string> = fc.string()
): Arbitrary<[string, FfmpegError]> {
  return message.chain((msg) =>
    fc.tuple(fc.constant(msg), arbHLSStreamError({ message: fc.constant(msg) }))
  )
}

function arbHLSStreamErrorWithOptions(
  errorOptions: Arbitrary<ErrorOptions> = arbErrorOptions()
): Arbitrary<[ErrorOptions, FfmpegError]> {
  return errorOptions.chain((options) =>
    fc.tuple(
      fc.constant(options),
      arbHLSStreamError({ errorOptions: fc.constant(options) })
    )
  )
}
