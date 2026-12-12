/**
 * Represents the format information in the result of an `ffprobe`
 * command when called with the `-show_format` option.
 *
 * @see {@link FFProbeResult}
 */
export interface FFProbeFormat {
  /**
   * The file name
   */
  readonly filename: string

  /**
   * The number of streams (audio and video) in the file
   */
  readonly nb_streams: number

  /**
   * The number of programs in the file
   */
  readonly nb_programs: number

  /**
   * The number of stream groups in the file
   */
  readonly nb_stream_groups: number

  /**
   * The format name of the file
   *
   * for example, "wav", "mp4", or "mkv"
   */
  readonly format_name: string

  /**
   * The long format name of the file
   *
   * for example, "WAV / WAVE (Waveform Audio)"
   */
  readonly format_long_name: string

  /**
   * The duration of the file's media.
   *
   * By default, it is formatted as `S+.mmmmmm`, where `S+` expresses the
   * number of seconds, and `mmmmmm` the fractional seconds
   *
   * When `ffprobe` is called with the `-sexagesimal` or `-pretty`
   * options, it will be formatted as `HH:MM:SS.mmmmmm`, where HH
   * expresses the number of hours, MM the number of minutes for a
   * maximum of 2 digits, SS the number of seconds for a maximum of
   * 2 digits, and mmmmmm the number of microseconds of the duration
   *
   */
  readonly duration: string

  /**
   * The size of the file.
   *
   * By default, it is an integer that represents the number of bytes
   *
   * When `ffprobe` is called with either `-prefix -byte_bindary_prefix
   * -unit` or `-pretty`, it will be formatted with a binary prefix and
   * unit, for example `1.5 Mibyte` instead of `1572864`
   */
  readonly size: string

  /**
   * The bit rate of the file.
   *
   * By default, it is an integer that represents the number of bits
   * per second
   *
   * When `ffprobe` is called with either `-prefix -unit` or `-pretty`,
   * it will be formatted with an SI prefix and unit, for example
   * `1.5 Mbit/s` instead of `15000000`
   */
  readonly bit_rate: string

  /**
   * Undocumented field that seems to indicate how likely the file is to
   * be the format it claims to be in its extension.
   */
  readonly probe_score: number
}

export interface FFPRobeDisposition {
  default: 0 | 1
  dub: 0 | 1
  original: 0 | 1
  comment: 0 | 1
  lyrics: 0 | 1
  karaoke: 0 | 1
  forced: 0 | 1
  hearing_impaired: 0 | 1
  visual_impaired: 0 | 1
  clean_effects: 0 | 1
  attached_pic: 0 | 1
  timed_thumbnails: 0 | 1
  non_diegetic: 0 | 1
  captions: 0 | 1
  descriptions: 0 | 1
  metadata: 0 | 1
  dependent: 0 | 1
  still_image: 0 | 1
}

export interface FFProbeStream {
  index: 0
  codec_name: string
  codec_long_name: string
  codec_type: 'audio' | 'video' | 'subtitle' | 'data' | 'attachment'
  codec_tag_string: string
  codec_tag: string
  sample_fmt: string
  sample_rate: string
  channels: number
  channel_layout: string
  bits_per_sample: number
  initial_padding: number
  r_frame_rate: string
  avg_frame_rate: string
  time_base: string
  start_pts: number
  start_time: string
  duration_ts: number
  duration: string
  bit_rate: string
}

export interface FFProbeErrorDetail {
  readonly code: number
  readonly string: string
}

/**
 * Represents the result of an `ffprobe` command.
 */
export interface FFProbeResult {
  /**
   * Format information of the probed file
   * @see {@link FFProbeFormat}
   */
  readonly format?: FFProbeFormat

  /**
   * Stream information of the probed file
   * @see {@link FFProbeStream}
   */
  readonly streams?: FFProbeStream[]

  /**
   * If an error occurred during an invocation of `ffprobe -show_error`, this field will
   * contain an {@link FFProbeErrorDetail} object with information about the error.
   * Otherwise, it will be `undefined`.
   * @see {@link FFProbeErrorDetail}
   */
  readonly error?: FFProbeErrorDetail
}
