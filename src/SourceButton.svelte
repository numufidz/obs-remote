<script>
  export let name
  export let buttonStyle = 'text'
  export let icon = '#ffffff'
  export let isProgram = false
  export let isPreview = false
  export let isStudioMode = false
  export let img = ''

  import { createEventDispatcher } from 'svelte'
  const dispatch = createEventDispatcher()

  // Determine if icon is a color, URL, or emoji/text
  $: isColor = icon.startsWith('#')
  $: isUrl = icon.startsWith('http://') || icon.startsWith('https://')
  $: isEmoji = !isColor && !isUrl
  
  $: style = (isProgram || isPreview)
    ? ''
    : isColor
    ? `background-color: ${icon};`
    : isUrl
    ? `background-image: url(${icon});`
    : ''
</script>

<button
  class:title={buttonStyle === 'text'}
  class:program={isProgram}
  class:preview={isPreview && isStudioMode}
  class:with-icon={buttonStyle === 'icon'}
  on:click={() => dispatch('click')}
  on:dblclick={() => dispatch('dblclick')}
  style={buttonStyle === 'icon' ? style : ''}
  title={name}
  >
  {#if img}<img src={img} alt={name} class="thumbnail" />{/if}
  {#if buttonStyle === 'icon' && isEmoji}
    <span class="emoji-icon">{icon}</span>
  {:else if buttonStyle !== 'icon'}
    {name}
  {/if}
</button>

<style>
  button {
    border: 1px solid #444444;
    height: 3rem;
    text-align: center;
    width: 100%;
    cursor: pointer;
    background: #2d2d2d;
    color: #eeeeee;
    border-radius: 4px;
    font-size: 1.1rem;
    font-weight: 500;
    transition: all 0.1s ease;
  }
  button:active {
    background-color: #4d4d4d !important;
  }
  button.with-icon {
    height: 64px;
    width: 64px;
    box-shadow: 0 4px 8px rgba(0, 0, 0, 0.3);
    margin: .5em;
    border-radius: 8px;
    cursor: pointer;
    background-color: #2d2d2d;
    background-repeat: no-repeat;
    background-position: center center;
    background-size: cover;
    position: relative;
    border: 1px solid #444444;
  }
  button.preview {
    background-color: #2d8f2d !important;
    border-color: #3da03d !important;
    color: #ffffff !important;
    background-image: none !important;
  }
  button.preview:hover {
    background-color: #3da03d !important;
  }
  button:hover {
    background-color: #2d8f2d;
    border-color: #3da03d;
  }
  button.program {
    background-color: #d32f2f !important;
    border-color: #e33f3f !important;
    color: #ffffff !important;
    background-image: none !important;
  }
  button.program:hover {
    background-color: #e33f3f !important;
  }
  button:not(.title):not(.with-icon) {
    padding: 0;
    width: 192px;
    height: 126px;
  }

  @media screen and (max-width: 768px) {
    button {
      height: 2.5rem;
      font-size: 0.9rem;
    }
    button:not(.title) {
       width: 100%;
       height: 80px;
    }
  }

  .emoji-icon {
    font-size: 2.2rem;
    line-height: 64px;
    display: block;
    text-align: center;
    color: #ffffff;
    text-shadow: 0 2px 4px rgba(0,0,0,0.5);
  }
  .thumbnail {
    display: block;
    max-width: 100%;
    max-height: calc(100% - 1rem);
    margin: 0 auto;
  }
</style>
