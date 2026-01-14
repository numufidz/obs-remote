<script>
  import { onMount, onDestroy } from 'svelte'
  import { obs, sendCommand } from './obs.js'

  export let imageFormat = 'jpg'
  export let layoutMode = 0
  export let previewMode = 2 // 1: High, 2: Medium, 3: Low

  let isStudioMode = false
  let programScene = ''
  let previewScene = ''

  let program = {}
  let preview = {}
  let screenshotInterval
  let transitions = []
  // let currentTransition = ''

  const modes = {
    1: { interval: 1000, width: 960, height: 540 },
    2: { interval: 500, width: 480, height: 270 },
    3: { interval: 250, width: 240, height: 135 }
  }

  $: currentMode = modes[previewMode] || modes[2]

  onMount(async () => {
    let data
    if (!programScene) {
      data = await sendCommand('GetCurrentProgramScene')
      programScene = data.currentProgramSceneName || ''
    }
    data = await sendCommand('GetStudioModeEnabled')
    if (data && data.studioModeEnabled) {
      isStudioMode = true
      data = await sendCommand('GetCurrentPreviewScene')
      previewScene = data.currentPreviewSceneName || ''
    }

    data = await sendCommand('GetSceneTransitionList')
    console.log('GetSceneTransitionList', data)
    transitions = data.transitions || []
    // currentTransition = data.currentSceneTransitionName || ''
    // Interval will be managed by reactive statement below
  })

  $: if (programScene || previewScene) {
    clearInterval(screenshotInterval)
    screenshotInterval = setInterval(getScreenshot, currentMode.interval)
  }

  onDestroy(() => {
    clearInterval(screenshotInterval)
  })

  // eslint-disable-next-line
  // $: getScreenshot(), programScene, previewScene // Replaced by the reactive statement above

  obs.on('StudioModeStateChanged', async (data) => {
    console.log('StudioModeStateChanged', data.studioModeEnabled)
    isStudioMode = data.studioModeEnabled
    if (isStudioMode) {
      previewScene = programScene
    }
  })

  obs.on('CurrentPreviewSceneChanged', async (data) => {
    console.log('CurrentPreviewSceneChanged', data.sceneName)
    previewScene = data.sceneName
  })

  obs.on('CurrentProgramSceneChanged', async (data) => {
    console.log('CurrentProgramSceneChanged', data.sceneName)
    programScene = data.sceneName
  })

  obs.on('SceneNameChanged', async (data) => {
    if (data.oldSceneName === programScene) programScene = data.sceneName
    if (data.oldSceneName === previewScene) previewScene = data.sceneName
  })

  // TODO: does not exist???
  obs.on('TransitionListChanged', async (data) => {
    console.log('TransitionListChanged', data)
    transitions = data.transitions || []
  })

  async function getScreenshot () {
    if (!programScene) return
    let data = await sendCommand('GetSourceScreenshot', {
      sourceName: programScene,
      imageFormat,
      imageWidth: currentMode.width,
      imageHeight: currentMode.height
    })
    if (data && data.imageData && program) {
      program.src = data.imageData
    }

    if (isStudioMode) {
      if (previewScene !== programScene) {
        data = await sendCommand('GetSourceScreenshot', {
          sourceName: previewScene,
          imageFormat,
          imageWidth: currentMode.width,
          imageHeight: currentMode.height
        })
      }
      if (data && data.imageData && preview) {
        preview.src = data.imageData
      }
    }
  }
</script>

<div class="monitor-container" class:horizontal={layoutMode === 2 || layoutMode === 3}>
  {#if isStudioMode && layoutMode === 3}
    <div class="horizontal-transitions">
      {#each transitions as transition}
        <button class="button is-dark transition-button"
          on:click={async () => {
            await sendCommand('SetCurrentSceneTransition', { transitionName: transition.transitionName })
            await sendCommand('TriggerStudioModeTransition')
          }}
          >{transition.transitionName}</button>
      {/each}
    </div>
  {/if}

  <div class="columns is-centered is-vcentered has-text-centered is-mobile is-multiline">
    {#if isStudioMode}
      <div class="column is-12-mobile is-flex-desktop monitor-wrapper">
        <span class="monitor-title">Preview</span>
        <img bind:this={preview} alt="Preview" class="preview-monitor" />
      </div>
      
      {#if layoutMode !== 2 && layoutMode !== 3}
        <div class="column is-narrow is-12-mobile">
          <div class="vertical-transitions-inline">
            {#each transitions as transition}
            <button class="button is-dark transition-button"
              on:click={async () => {
                await sendCommand('SetCurrentSceneTransition', { transitionName: transition.transitionName })
                await sendCommand('TriggerStudioModeTransition')
              }}
              >{transition.transitionName}</button>
            {/each}
          </div>
        </div>
      {/if}

      <div class="column is-12-mobile is-flex-desktop monitor-wrapper">
        <span class="monitor-title">Program</span>
        <img bind:this={program} alt="Program" class="program-monitor" />
      </div>
    {:else}
      <div class="column monitor-wrapper">
        <span class="monitor-title">Program</span>
        <img bind:this={program} alt="Program" class="program-monitor" />
      </div>
    {/if}
  </div>

  {#if isStudioMode && layoutMode === 2}
    <div class="horizontal-transitions">
      {#each transitions as transition}
        <button class="button is-dark transition-button"
          on:click={async () => {
            await sendCommand('SetCurrentSceneTransition', { transitionName: transition.transitionName })
            await sendCommand('TriggerStudioModeTransition')
          }}
          >{transition.transitionName}</button>
      {/each}
    </div>
  {/if}
</div>

<style>
  .monitor-container {
    margin-bottom: 1.5rem;
    padding: 0.5rem;
    background-color: #171717;
  }
  .monitor-wrapper {
    display: flex;
    flex-direction: column;
    align-items: center;
  }
  .monitor-title {
    color: #eeeeee;
    font-size: 0.9rem;
    font-weight: 500;
    margin-bottom: 0.2rem;
    text-transform: uppercase;
    letter-spacing: 0.05rem;
  }
  img {
    width: 100%;
    display: block;
    box-shadow: 0 4px 15px rgba(0,0,0,0.8);
    border-radius: 2px;
    background-color: #000000;
    aspect-ratio: 16 / 9;
    object-fit: contain;
  }
  .preview-monitor, .program-monitor {
    border: 1px solid #333333;
  }
  .horizontal-transitions {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 0.5rem;
    margin: 1rem 0;
  }
  .horizontal-transitions button {
    flex: 1;
    min-width: 100px;
    height: 3.5rem;
    font-size: 1.1rem;
    font-weight: 600;
    border: 1px solid #444444;
  }
  .vertical-transitions-inline {
    display: flex;
    flex-direction: column;
    gap: 0.8rem;
    margin: 0.5rem 0;
    align-items: center;
  }
  .vertical-transitions-inline button {
    width: 80%;
    min-width: 150px;
    height: 3.5rem;
    font-size: 1.1rem;
    font-weight: 600;
    border: 1px solid #444444;
  }

  @media screen and (max-width: 768px) {
    img {
      max-height: 250px;
      object-fit: contain;
    }
    .preview-monitor, .program-monitor {
      border-width: 2px;
    }
    .horizontal-transitions button, .vertical-transitions-inline button {
      height: 3rem;
      font-size: 1rem;
    }
  }
</style>
