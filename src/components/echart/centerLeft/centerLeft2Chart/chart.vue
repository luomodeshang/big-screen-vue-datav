<template>
  <div>
    <Model3DVisualization
      :cdata="cdata"
    />
  </div>
</template>

<script>
import Model3DVisualization from './model3DVisualization.vue';

export default {
  components: {
    Model3DVisualization,
  },
  props: {
    cdata: {
      type: Array,
      default: () => [],
    },
  },
};
</script>
