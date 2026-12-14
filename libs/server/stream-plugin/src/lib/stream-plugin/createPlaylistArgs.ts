import { Playlist } from './Playlist'

export const margin = [/^(?:\s*\|)(((.*\S)(?:\s*)|\s*))$/gm, '$1'] as const

export function createPlaylistArgs(
  playlist: Playlist,
  seekTime?: number
): string[] {
  const { index, entryOffset } = playlist.seek(seekTime ?? 0)
  const fullList = playlist.entries.slice(index).concat(playlist.entries)
  const [allInputs, allStreams] = fullList.reduce(
    ([inputs, streams], entry, i) => {
      return [
        inputs.concat(['-i', entry.filepath]),
        streams.concat([`[${i}:a:0]`]),
      ]
    },
    [[] as ['-i', string][], [] as string[]]
  )

  const introStreams = allStreams.slice(index, playlist.length)
  const loopStreams = allStreams.slice(playlist.length)
  return [
    ...allInputs.flat(),
    '-filter_complex',
    `${introStreams.join(' ')}
    | concat=n=${introStreams.length}:v=0:a=1,
    | atrim=start=${entryOffset},
    | asetpts=PTS-STARTPTS
    |[intro];
    |
    |${loopStreams.join(' ')}
    | concat=n=${loopStreams.length}:v=0:a=1,
    | aloop=loop=-1:size=${playlist.duration} 
    |[full];
    |
    |[intro] [full]
    | concat=v=0:a=1,
    | arealtime
    |[out]
    |`.replaceAll(...margin),
    '-map',
    '[out]',
  ]
}
