import { spawn } from 'node:child_process'
import { Observable } from 'rxjs'
import { FfmpegError } from './FfmpegError'
import { FfmpegProgress, parseFfmpegProgress } from './FfmpegProgress'

export function publishRtmp(
  inputFile: string,
  outputUrl: URL
): Observable<FfmpegProgress> {
  return new Observable<FfmpegProgress>((subscriber) => {
    // keep track of whether the ffmpeg process has closed so we can avoid
    // calling ffmpeg.kill() after the PID may have been re-assigned
    let processClosed = false

    // buffer for stderr output to capture errors in case the process closes
    // with a non-zero exit code
    let stderrBuffer = Buffer.from('')

    // spawn a child process to run ffmpeg with the computed arguments
    const ffmpeg = spawn('ffmpeg', [
      '-hide_banner', // hide stdout banner to avoid cluttering the output
      '-nostats', // hide stderr stat output to avoid cluttering error messages
      ...['-progress', 'pipe:1'], // send progress updates to stdout to be read
      '-re', // read input in "real-time" to keep stream files "live"
      ...['-f', 'concat', '-safe', '0'], // treat input as a list of files to concatenate
      ...['-i', inputFile], // input file to stream
      ...['-vcodec', 'h264'],
      ...['-acodec', 'aac', '-ar', '44100', '-ac', '1'],
      ...['-f', 'flv'],
      outputUrl.href,
    ])

    // append stderr data to the buffer
    ffmpeg.stderr.on('data', (data: Buffer) => {
      stderrBuffer = Buffer.concat([stderrBuffer, data])
    })

    // listen for stdout data to parse progress updates
    // and emit them to the subscriber as HLSStreamProgress objects
    ffmpeg.stdout.on('data', (data: Buffer) => {
      try {
        subscriber.next(parseFfmpegProgress(data.toString()))
      } catch (error) {
        subscriber.error(
          new FfmpegError('Failed to parse ffmpeg output', {
            cause: error,
          })
        )
      }
    })

    // listen for node:child_process error events
    // Spawn failed, process can't be killed and others
    // see https://nodejs.org/api/child_process.html#event-error
    ffmpeg.on('error', (error) => {
      // if the process errors, it is completed and cannot be killed
      processClosed = true
      subscriber.error(
        new FfmpegError('ffmpeg child process failed', { cause: error })
      )
    })

    ffmpeg.on('close', (code, signal) => {
      // if the process closes, it is completed and cannot be killed
      processClosed = true
      if (code !== null) {
        switch (code) {
          case 0: // code of 0 is a success
            subscriber.complete()
            break
          default: // any other code is a failure
            subscriber.error(
              new FfmpegError(`ffmpeg exited with code ${code}`, {
                cause: stderrBuffer.toString(),
              })
            )
        }
      } else {
        // code is null only if the process was terminated by a signal
        subscriber.error(
          new FfmpegError(`ffmpeg process was terminated by signal ${signal}`, {
            cause: signal,
          })
        )
      }
    })

    // return an unsubscribe function that kills the ffmpeg process if it is
    // still running when the subscriber unsubscribes
    return function unsubscribe() {
      if (!processClosed) {
        ffmpeg.kill()
      }
    }
  })
}
