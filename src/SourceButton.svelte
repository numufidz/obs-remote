<script>
  export let name
  export let buttonStyle = 'text'
  export let icon = '#ffffff'
  export let isProgram = false
  export let isPreview = false
  export let img = ''

  import { createEventDispatcher } from 'svelte'
  const dispatch = createEventDispatcher()

  // Determine if icon is a color, URL, or emoji/text
  $: isColor = icon.startsWith('#')
  $: isUrl = icon.startsWith('http://') || icon.startsWith('https://')
  $: isEmoji = !isColor && !isUrl
  
  $: style = isColor
    ? `background-color: ${icon};`
    : isUrl
    ? `background-image: url(${icon});`
    : ''
</script>

<button
  class:title={buttonStyle === 'text'}
  class:program={isProgram}
  class:preview={isPreview}
  class:with-icon={buttonStyle === 'icon'}
  on:click={() => dispatch('click')}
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
  button:hover {
    background-color: #3d3d3d;
  }
  button:active {
    background-color: #4d4d4d;
  }
  button.preview {
    background-color: #2d8f2d;
    border-color: #3da03d;
    color: #ffffff;
  }
  button.preview:hover {
    background-color: #3da03d;
  }
  button.program {
    background-color: #d32f2f;
    border-color: #e33f3f;
    color: #ffffff;
  }
  button.program:hover {
    background-color: #e33f3f;
  }
  button:not(.title) {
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

  button.with-icon {
    height: 64px;
    width: 64px;
    box-shadow: 2px 2px 5px gray;
    margin: .5em;
    border-radius: 5px;
    cursor: pointer;
    background: white no-repeat center center / cover;
    position: relative;
  }
  button.with-icon.program::before {
    content: " ";
    position: absolute;
    top: -5px;
    right: -5px;
    background: red;
    width: 12px;
    height: 12px;
    border-radius: 50%;
    box-shadow: 1px 1px 5px gray;
  }
  .emoji-icon {
    font-size: 2.5rem;
    line-height: 64px;
    display: block;
    text-align: center;
  }
  .thumbnail {
    display: block;
    max-width: 100%;
    max-height: calc(100% - 1rem);
    margin: 0 auto;
  }
</style>
