<template>
  <div class="model3d-container">
    <div 
      ref="chartContainer" 
      class="chart-container"
    ></div>
    
    <!-- 数据信息面板 -->
    <div class="model-info" v-if="modelData.length > 0">
      <div class="info-item" v-for="(item, index) in modelData.slice(0, 6)" :key="index">
        <span class="info-label">{{ item.name }}:</span>
        <span class="info-value" :class="getValueClass(item.status)">{{ item.value }}%</span>
      </div>
    </div>
  </div>
</template>

<script>
import * as echarts from 'echarts'

export default {
  name: 'Model3DVisualization',
  props: {
    cdata: {
      type: Array,
      default: () => []
    }
  },
  data() {
    return {
      chart: null,
      modelData: []
    }
  },
  watch: {
    cdata: {
      handler(newData) {
        this.updateModelData(newData)
        this.updateChart()
      },
      immediate: true,
      deep: true
    }
  },
  mounted() {
    this.initChart()
    this.updateChart()
  },
  beforeDestroy() {
    if (this.chart) {
      this.chart.dispose()
    }
  },
  methods: {
    initChart() {
      if (!this.$refs.chartContainer) return
      
      this.chart = echarts.init(this.$refs.chartContainer)
      
      // 响应式调整
      window.addEventListener('resize', () => {
        if (this.chart) {
          this.chart.resize()
        }
      })
    },

    updateChart() {
      if (!this.chart || !this.modelData || this.modelData.length === 0) {
        return
      }
      
      // 准备数据
      const data = this.modelData.slice(0, 6).map((item) => ({
        value: item.value,
        name: item.name,
        itemStyle: {
          color: this.getColorFromStatus(item.status)
        }
      }))
      
      const option = {
        backgroundColor: 'transparent',
        tooltip: {
          trigger: 'item',
          formatter: '{b}: {c}%',
          backgroundColor: 'rgba(0, 0, 0, 0.8)',
          borderColor: '#4a90e2',
          borderWidth: 1,
          textStyle: {
            color: '#fff'
          }
        },
        series: [
          {
            type: 'pie',
            radius: ['45%', '75%'],
            center: ['50%', '50%'],
            avoidLabelOverlap: false,
            itemStyle: {
              borderRadius: 8,
              borderColor: '#001122',
              borderWidth: 2
            },
            label: {
              show: true,
              formatter: '{b}\n{c}%',
              color: '#fff',
              fontSize: 11,
              fontWeight: 'bold'
            },
            emphasis: {
              label: {
                show: true,
                fontSize: 13,
                fontWeight: 'bold'
              },
              itemStyle: {
                shadowBlur: 20,
                shadowOffsetX: 0,
                shadowColor: 'rgba(74, 144, 226, 0.8)'
              }
            },
            data: data,
            animationType: 'scale',
            animationEasing: 'elasticOut',
            animationDelay: (idx) => idx * 100
          }
        ]
      }
      
      this.chart.setOption(option, true)
    },

    updateModelData(data) {
      // 将地图数据转换为图表数据
      this.modelData = (data || []).map(item => ({
        name: item.name,
        value: item.value,
        status: this.getStatusFromValue(item.value)
      }))
    },

    getStatusFromValue(value) {
      if (value >= 80) return 'excellent'
      if (value >= 60) return 'good'
      if (value >= 40) return 'warning'
      return 'error'
    },

    getColorFromStatus(status) {
      const colors = {
        'excellent': '#00ff00',
        'good': '#ffff00',
        'warning': '#ff8800',
        'error': '#ff0000'
      }
      return colors[status] || '#4a90e2'
    },

    getValueClass(status) {
      return {
        'value-excellent': status === 'excellent',
        'value-good': status === 'good',
        'value-warning': status === 'warning',
        'value-error': status === 'error'
      }
    }
  }
}
</script>

<style lang="scss" scoped>
.model3d-container {
  width: 330px;
  height: 360px;
  position: relative;
  border-radius: 8px;
  overflow: hidden;
  background: linear-gradient(135deg, #001122 0%, #002244 100%);
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
}

.chart-container {
  width: 100%;
  height: 100%;
  position: relative;
}

// 数据信息面板
.model-info {
  position: absolute;
  top: 10px;
  left: 10px;
  background: rgba(0, 0, 0, 0.8);
  padding: 8px 12px;
  border-radius: 6px;
  backdrop-filter: blur(10px);
  border: 1px solid rgba(74, 144, 226, 0.3);
  max-width: 200px;
  z-index: 5;

  .info-item {
    display: flex;
    justify-content: space-between;
    margin-bottom: 4px;
    font-size: 11px;

    &:last-child {
      margin-bottom: 0;
    }

    .info-label {
      color: #b0b0b0;
      margin-right: 8px;
    }

    .info-value {
      font-weight: bold;
      
      &.value-excellent {
        color: #00ff00;
      }
      
      &.value-good {
        color: #ffff00;
      }
      
      &.value-warning {
        color: #ff8800;
      }
      
      &.value-error {
        color: #ff0000;
      }
    }
  }
}

</style>
