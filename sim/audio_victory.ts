// Audio check for the victory: real scene, forced win, logs which sounds start and when.
// run: NODE_PATH=sim/node_path npx tsx sim/audio_victory.ts
import { AudioSource, engine } from '@dcl/sdk/ecs'
import { main } from '../src/index'
import { state } from '../src/game/state'
import { endRun } from '../src/game/session'
const orig = AudioSource.playSound.bind(AudioSource)
const started: string[] = []
;(AudioSource as any).playSound = (e: any, src: string) => { started.push(`${state.time.toFixed(1)}:${src.slice(13, -4)}`); return orig(e, src) }
async function step(sec: number) { for (let i = 0; i < sec * 30; i++) await engine.update(1 / 30) }
async function run() {
  main()
  await step(10)
  const t0 = state.time
  endRun('boss')
  await step(8)
  console.log('after victory:', started.filter((x) => parseFloat(x) >= t0).join(' '))
}
run()
