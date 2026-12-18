import fs from 'node:fs/promises'
import { basename, extname, resolve } from 'node:path'

import { ffprobeFormat } from '@drop-radio/ffmpeg'

import { FastifyInstance } from 'fastify'
import { Playlist, PlaylistEntry } from './Playlist'

export async function readPlaylistFromDirectory(
  directory: string,
  fastify: FastifyInstance
): Promise<Playlist> {
  const entries = [] as PlaylistEntry[]
  for await (const file of fs.glob(`**/*.*`, {
    cwd: directory,
  })) {
    const path = resolve(directory, file)
    const { error, format, streams } = await ffprobeFormat(path)
    if (error) {
      fastify.log.error(`Failed to read file ${file}: ${error.string}`)
    } else if (streams.length === 0) {
      fastify.log.warn(`File ${file} has no audio streams`)
    } else {
      entries.push({
        title: basename(file, extname(file)),
        filename: basename(file),
        duration: Number.parseInt(format.duration.replace('.', '')),
        filepath: path,
      })
    }
  }
  return new Playlist(entries)
}
