/**
 * Base class for errors related to HLS streaming.
 */
export class FfmpegError extends Error {
  constructor(message: string, options?: ErrorOptions) {
    super(message, options)
    this.name = 'FfmpegError'
  }
}
