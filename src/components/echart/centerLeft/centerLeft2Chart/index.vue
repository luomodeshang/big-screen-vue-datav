<template>
  <div>
    <Chart :cdata="cdata" />
  </div>
</template>

<script>
import Chart from './chart.vue';
export default {
  data () {
    return {
      cdata: [
        {
          name: '设备A',
          value: 95,
          status: 'excellent',
          description: '运行状态优秀'
        },
        {
          name: '设备B',
          value: 87,
          status: 'good',
          description: '运行状态良好'
        },
        {
          name: '设备C',
          value: 78,
          status: 'good',
          description: '运行状态良好'
        },
        {
          name: '设备D',
          value: 65,
          status: 'warning',
          description: '需要关注'
        },
        {
          name: '设备E',
          value: 52,
          status: 'warning',
          description: '需要关注'
        },
        {
          name: '设备F',
          value: 38,
          status: 'error',
          description: '需要维护'
        },
        {
          name: '设备G',
          value: 25,
          status: 'error',
          description: '需要维护'
        },
        {
          name: '设备H',
          value: 15,
          status: 'error',
          description: '需要维护'
        },
        {
          name: '设备I',
          value: 8,
          status: 'error',
          description: '需要维护'
        }
      ]
    }
  },
  components: {
    Chart,
  },
  mounted () {
  },
  methods: {
  }
}
</script>

<style lang="scss" scoped>
</style>