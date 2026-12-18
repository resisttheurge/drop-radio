import { map, OperatorFunction } from 'rxjs'

import { FfmpegProgress } from '@drop-radio/ffmpeg'

import { Playlist } from './Playlist'
import { Progress } from './Progress'

export function convertPlaylistProgress(
  playlist: Playlist,
  offset = 0
): OperatorFunction<FfmpegProgress, Progress> {
  return map(({ out_time_us }: FfmpegProgress) => {
    const playhead = offset + Number.parseInt(out_time_us)
    return {
      playlist,
      ...playlist.seek(playhead),
    } as Progress
  })
}
