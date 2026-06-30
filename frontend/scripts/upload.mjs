import { spawn } from 'node:child_process'
import { cpSync, existsSync, mkdtempSync, readdirSync, rmSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { resolve } from 'node:path'

const projectRoot = resolve(import.meta.dirname, '..')
const distDir = resolve(projectRoot, 'dist')
const buildDir = mkdtempSync(resolve(tmpdir(), 'hpe-activity-h5-build-'))
const remoteHost = process.env.UPLOAD_HOST || '123.6.146.63'
const remoteUser = process.env.UPLOAD_USER || 'root'
const remotePort = process.env.UPLOAD_PORT || '22'
const remotePath = process.env.UPLOAD_PATH || '/www/wwwroot/2026hpe.hzblzh.com'
const remoteTarget = process.env.UPLOAD_TARGET || `${remoteUser}@${remoteHost}`
const sshPortArgs = process.env.UPLOAD_TARGET && !process.env.UPLOAD_PORT ? [] : ['-p', remotePort]
const scpPortArgs = process.env.UPLOAD_TARGET && !process.env.UPLOAD_PORT ? [] : ['-P', remotePort]
const binExt = process.platform === 'win32' ? '.cmd' : ''

await runLocalBin('vue-tsc', ['--noEmit'], { cwd: projectRoot })
await runLocalBin('vite', [
  'build',
  '--configLoader',
  'runner',
  '--outDir',
  buildDir,
  '--emptyOutDir',
], { cwd: projectRoot })

syncBuildOutput(buildDir, distDir)

if (!existsSync(distDir) || readdirSync(distDir).length === 0) {
  console.error(`打包产物不存在或为空：${distDir}`)
  process.exit(1)
}

await run('ssh', [...sshPortArgs, remoteTarget, `mkdir -p '${escapeSingleQuoted(remotePath)}'`])
await run('scp', [...scpPortArgs, '-r', '.', `${remoteTarget}:${remotePath}/`], { cwd: distDir })

console.log(`上传完成：${remoteTarget}:${remotePath}`)

function run(command, args, options = {}) {
  return new Promise((resolveRun, rejectRun) => {
    const child = spawn(command, args, {
      cwd: options.cwd,
      shell: false,
      stdio: 'inherit',
    })

    child.on('error', rejectRun)
    child.on('exit', (code) => {
      if (code === 0) {
        resolveRun()
        return
      }

      rejectRun(new Error(`${command} ${args.join(' ')} exited with code ${code}`))
    })
  })
}

function runLocalBin(command, args, options = {}) {
  const executable = resolve(projectRoot, 'node_modules', '.bin', `${command}${binExt}`)

  if (process.platform === 'win32') {
    return run('cmd.exe', ['/d', '/s', '/c', executable, ...args], options)
  }

  return run(executable, args, options)
}

function syncBuildOutput(sourceDir, targetDir) {
  rmSync(targetDir, {
    recursive: true,
    force: true,
    maxRetries: 10,
    retryDelay: 500,
  })
  cpSync(sourceDir, targetDir, { recursive: true })
}

function escapeSingleQuoted(value) {
  return value.replaceAll("'", "'\\''")
}
