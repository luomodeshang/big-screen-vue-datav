<template>
  <div id="centerLeft1">
    <div class="bg-color-black">
      <div class="d-flex pt-2 pl-2">
        <span>
          <icon name="chart-bar" class="text-icon"></icon>
        </span>
        <div class="d-flex">
          <span class="fs-xl text mx-2">设备状态监控</span>
          <dv-decoration-3 class="dv-dec-3" />
        </div>
      </div>
      <div class="d-flex jc-center">
        <CenterLeft1Chart />
      </div>
      <!-- 4个主要的数据 -->
      <div class="bottom-data">
        <div v-if="loading" class="loading-container">
          <div class="loading-spinner"></div>
          <span class="loading-text">数据加载中...</span>
        </div>
        <div v-else-if="error" class="error-container">
          <span class="error-text">数据加载失败</span>
          <button @click="loadData" class="retry-btn">重试</button>
        </div>
        <div
          v-else
          class="item-box mt-2"
          v-for="(item, index) in numberData"
          :key="index"
        >
          <div class="d-flex">
            <dv-digital-flop class="dv-digital-flop" :config="item.number" />
          </div>
          <p class="text" style="text-align: center;">
            {{ item.text }}
            <span class="colorYellow">({{ item.unit }})</span>
          </p>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import CenterLeft1Chart from '@/components/echart/centerLeft/centerLeft1Chart'
export default {
  data() {
    return {
      loading: true,
      error: false,
      numberData: [
        {
          number: {
            number: [0],
            toFixed: 1,
            textAlign: 'left',
            content: '{nt}',
            style: {
              fontSize: 24
            }
          },
          text: '设备故障数量',
          unit: '台'
        },
        {
          number: {
            number: [0],
            toFixed: 1,
            textAlign: 'left',
            content: '{nt}',
            style: {
              fontSize: 24
            }
          },
          text: '设备运行时长',
          unit: '小时'
        },
        {
          number: {
            number: [0],
            toFixed: 1,
            textAlign: 'left',
            content: '{nt}',
            style: {
              fontSize: 24
            }
          },
          text: '设备维护次数',
          unit: '次'
        },
        {
          number: {
            number: [0],
            toFixed: 1,
            textAlign: 'left',
            content: '{nt}',
            style: {
              fontSize: 24
            }
          },
          text: '设备待机数量',
          unit: '台'
        }
      ]
    }
  },
  components: {
    CenterLeft1Chart
  },
  mounted() {
    this.loadData()
    this.changeTiming()
  },
  methods: {
    async loadData() {
      try {
        this.loading = true
        this.error = false
        
        const response = await fetch('http://localhost:5000/api/device_status')
        const data = await response.json()
        
        this.numberData[0].number.number[0] = data.fault_count
        this.numberData[1].number.number[0] = data.running_hours
        this.numberData[2].number.number[0] = data.maintenance_count
        this.numberData[3].number.number[0] = data.standby_count
        
        // 重新触发数字翻牌器更新
        this.numberData = [...this.numberData]
        
        this.loading = false
      } catch (error) {
        console.error('数据加载失败:', error)
        this.error = true
        this.loading = false
      }
    },
    changeTiming() {
      setInterval(() => {
        this.loadData() // 改为重新加载数据而不是简单增加数字
      }, 10000) // 改为每秒更新
    },
    changeNumber() {
      this.numberData.forEach((item, index) => {
        item.number.number[0] += ++index
        item.number = { ...item.number }
      })
    }
  }
}
</script>

<style lang="scss" scoped>
$box-width: 300px;
$box-height: 410px;

#centerLeft1 {
  padding: 16px;
  height: $box-height;
  width: $box-width;
  border-radius: 10px;
  .bg-color-black {
    height: $box-height - 30px;
    border-radius: 10px;
  }
  .text {
    color: #c3cbde;
  }
  .dv-dec-3 {
    position: relative;
    width: 100px;
    height: 20px;
    top: -3px;
  }

  .bottom-data {
    .item-box {
      & > div {
        padding-right: 5px;
      }
      font-size: 14px;
      float: right;
      position: relative;
      width: 50%;
      color: #d3d6dd;
      .dv-digital-flop {
        width: 120px;
        height: 30px;
      }
      // 金币
      .coin {
        position: relative;
        top: 6px;
        font-size: 20px;
        color: #ffc107;
      }
      .colorYellow {
        color: yellowgreen;
      }
      p {
        text-align: center;
      }
    }
  }
  .loading-container {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    height: 200px;
    .loading-spinner {
      width: 30px;
      height: 30px;
      border: 3px solid #333;
      border-top: 3px solid #00bcd4;
      border-radius: 50%;
      animation: spin 1s linear infinite;
      margin-bottom: 10px;
    }
    .loading-text {
      font-size: 14px;
      color: #888;
    }
  }
  .error-container {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    height: 200px;
    .error-text {
      font-size: 14px;
      color: #ff6b6b;
      margin-bottom: 10px;
    }
    .retry-btn {
      background: #ff6b6b;
      color: white;
      border: none;
      padding: 6px 12px;
      border-radius: 4px;
      font-size: 12px;
      cursor: pointer;
      &:hover {
        background: #ff5252;
      }
    }
  }
  @keyframes spin {
    0% { transform: rotate(0deg); }
    100% { transform: rotate(360deg); }
  }
}
</style>
