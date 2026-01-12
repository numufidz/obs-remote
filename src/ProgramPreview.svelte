<script>
  import { onMount, onDestroy } from 'svelte'
  import { obs, sendCommand } from './obs.js'

  export let imageFormat = 'jpg'
  export let layoutMode = 0

  let isStudioMode = false
  let programScene = ''
  let previewScene = ''

  let program = {}
  let preview = {}
  let screenshotInterval
  let transitions = []
  // let currentTransition = ''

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
    screenshotInterval = setInterval(getScreenshot, 1000)
  })

  onDestroy(() => {
    clearInterval(screenshotInterval)
  })

  // eslint-disable-next-line
  $: getScreenshot(), programScene, previewScene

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
      imageWidth: 960,
      imageHeight: 540
    })
    if (data && data.imageData && program) {
      program.src = data.imageData
      program.className = ''
    }

    if (isStudioMode) {
      if (previewScene !== programScene) {
        data = await sendCommand('GetSourceScreenshot', {
          sourceName: previewScene,
          imageFormat,
          imageWidth: 960,
          imageHeight: 540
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
        <button class="button is-info transition-button"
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
      <div class="column is-12-mobile is-flex-desktop">
        <img bind:this={preview} alt="Preview" />
      </div>
      
      {#if layoutMode !== 2 && layoutMode !== 3}
        <div class="column is-narrow is-12-mobile">
          <div class="vertical-transitions-inline">
            {#each transitions as transition}
            <button class="button is-info transition-button"
              on:click={async () => {
                await sendCommand('SetCurrentSceneTransition', { transitionName: transition.transitionName })
                await sendCommand('TriggerStudioModeTransition')
              }}
              >{transition.transitionName}</button>
            {/each}
          </div>
        </div>
      {/if}

      <div class="column is-12-mobile is-flex-desktop">
        <img bind:this={program} alt="Program"/>
      </div>
    {:else}
      <div class="column">
        <img bind:this={program} alt="Program"/>
      </div>
    {/if}
  </div>

  {#if isStudioMode && layoutMode === 2}
    <div class="horizontal-transitions">
      {#each transitions as transition}
        <button class="button is-info transition-button"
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
    margin-bottom: 1rem;
  }
  img {
    width: 100%;
    display: block;
    box-shadow: 0 4px 6px rgba(0,0,0,0.1);
    border-radius: 4px;
  }
  .horizontal-transitions {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 0.5rem;
    margin: 0.5rem 0;
  }
  .horizontal-transitions button {
    flex: 1;
    min-width: 100px;
    height: 4rem;
    font-size: 1.3rem;
    font-weight: bold;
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
    height: 4rem;
    font-size: 1.3rem;
    font-weight: bold;
  }

  @media screen and (max-width: 768px) {
    img {
      max-height: 200px;
      object-fit: cover;
    }
    .horizontal-transitions button, .vertical-transitions-inline button {
      height: 3.5rem;
      font-size: 1.1rem;
    }
  }
</style>
