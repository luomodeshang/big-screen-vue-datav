<template>
  <div id="center">
    <div class="up">
      <div
        class="bg-color-black item"
        v-for="item in titleItem"
        :key="item.title"
      >
        <p class="ml-3 colorBlue fw-b fs-xl">{{ item.title }}</p>
        <div v-if="loading" class="loading-container">
          <div class="loading-spinner"></div>
          <span class="loading-text">数据加载中...</span>
        </div>
        <div v-else-if="error" class="error-container">
          <span class="error-text">数据加载失败</span>
          <button @click="loadData" class="retry-btn">重试</button>
        </div>
        <div v-else>
          <dv-digital-flop
            class="dv-dig-flop ml-1 mt-2 pl-3"
            :config="item.number"
          />
        </div>
        <div class="data-description">
          <span class="description-text">{{ item.description }}</span>
        </div>
      </div>
    </div>
    <div class="down">
      <div class="ranking bg-color-black">
        <span>
          <icon name="chart-pie" class="text-icon"></icon>
        </span>
        <span class="fs-xl text mx-2 mb-1 pl-3">工件质量排行榜</span>
        <dv-scroll-ranking-board class="dv-scr-rank-board mt-1" :config="ranking" />
      </div>
      <div class="percent">
        <div class="item bg-color-black">
          <span>设备运行率</span>
          <CenterChart
            :id="rate[0].id"
            :tips="rate[0].tips"
            :colorObj="rate[0].colorData"
          />
        </div>
        <div class="item bg-color-black">
          <span>质量合格率</span>
          <CenterChart
            :id="rate[1].id"
            :tips="rate[1].tips"
            :colorObj="rate[1].colorData"
          />
        </div>
        <div class="water">
          <dv-water-level-pond class="dv-wa-le-po" :config="water" />
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import CenterChart from '@/components/echart/center/centerChartRate'

export default {
  data() {
    return {
      loading: true,
      error: false,
      titleItem: [
        {
          title: '今日总产量',
          description: '当日生产的所有产品数量',
          number: {
            number: [0],
            toFixed: 0,
            textAlign: 'left',
            content: '{nt}件',
            style: {
              fontSize: 26
            }
          }
        },
        {
          title: '今日良品量',
          description: '符合质量标准的合格产品数量',
          number: {
            number: [0],
            toFixed: 0,
            textAlign: 'left',
            content: '{nt}件',
            style: {
              fontSize: 26
            }
          }
        },
        {
          title: '今日良品率',
          description: '良品数量占总产量的百分比',
          number: {
            number: [0],
            toFixed: 1,
            textAlign: 'left',
            content: '{nt}%',
            style: {
              fontSize: 26
            }
          }
        },
        {
          title: '设备运行率',
          description: '设备实际运行时间占计划运行时间的比例',
          number: {
            number: [0],
            toFixed: 1,
            textAlign: 'left',
            content: '{nt}%',
            style: {
              fontSize: 26
            }
          }
        },
        {
          title: '能耗效率',
          description: '单位产品能耗与标准能耗的比值',
          number: {
            number: [0],
            toFixed: 1,
            textAlign: 'left',
            content: '{nt}%',
            style: {
              fontSize: 26
            }
          }
        },
        {
          title: '在线设备数',
          description: '当前正常运行的设备总数',
          number: {
            number: [0],
            toFixed: 0,
            textAlign: 'left',
            content: '{nt}台',
            style: {
              fontSize: 26
            }
          }
        }
      ],
      ranking: {
        data: [
          {
            name: '工件A',
            value: 95.8
          },
          {
            name: '工件B',
            value: 92.3
          },
          {
            name: '工件C',
            value: 88.7
          },
          {
            name: '工件D',
            value: 85.2
          },
          {
            name: '工件E',
            value: 82.1
          },
          {
            name: '工件F',
            value: 79.6
          },
          {
            name: '工件G',
            value: 76.8
          },
          {
            name: '工件H',
            value: 73.4
          }
        ],
        carousel: 'single',
        unit: '%'
      },
      water: {
        data: [87, 95],
        shape: 'roundRect',
        formatter: '{value}%',
        waveNum: 3
      },
      // 设备运行率和质量合格率的组件复用数据
      rate: [
        {
          id: 'centerRate1',
          tips: 87,
          colorData: {
            textStyle: '#3fc0fb',
            series: {
              color: ['#00bcd44a', 'transparent'],
              dataColor: {
                normal: '#03a9f4',
                shadowColor: '#97e2f5'
              }
            }
          }
        },
        {
          id: 'centerRate2',
          tips: 95,
          colorData: {
            textStyle: '#67e0e3',
            series: {
              color: ['#faf3a378', 'transparent'],
              dataColor: {
                normal: '#ff9800',
                shadowColor: '#fcebad'
              }
            }
          }
        }
      ]
    }
  },
  components: {
    CenterChart
  },
  mounted() {
    this.loadData()
  },
  methods: {
    async loadData() {
      try {
        this.loading = true
        this.error = false
        
        // 获取生产数据
        const productionResponse = await fetch('http://localhost:5000/api/production')
        const productionData = await productionResponse.json()
        
        // 获取设备数据
        const equipmentResponse = await fetch('http://localhost:5000/api/equipment')
        const equipmentData = await equipmentResponse.json()
        
        // 更新数据
        const totalProductsToday = productionData.real_workpiece_count ?? productionData.total_production
        this.titleItem[0].number.number[0] = totalProductsToday
        this.titleItem[1].number.number[0] = productionData.quality_products
        this.titleItem[2].number.number[0] = productionData.quality_rate
        this.titleItem[3].number.number[0] = equipmentData.equipment_rate
        this.titleItem[4].number.number[0] = equipmentData.energy_efficiency
        this.titleItem[5].number.number[0] = equipmentData.online_equipment
        
        // 重新触发数字翻牌器更新
        this.titleItem = [...this.titleItem]
        
        this.loading = false
      } catch (error) {
        console.error('数据加载失败:', error)
        this.error = true
        this.loading = false
      }
    }
  }
}
</script>

<style lang="scss" scoped>
#center {
  display: flex;
  flex-direction: column;
  .up {
    width: 100%;
    display: flex;
    flex-wrap: wrap;
    justify-content: space-around;
    .item {
      border-radius: 6px;
      padding-top: 8px;
      margin-top: 8px;
      width: 32%;
      height: 90px;
      .dv-dig-flop {
        width: 150px;
        height: 30px;
      }
      .data-description {
        margin-top: 4px;
        .description-text {
          font-size: 10px;
          color: #888;
          margin-left: 12px;
        }
      }
      .loading-container {
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        height: 50px;
        .loading-spinner {
          width: 20px;
          height: 20px;
          border: 2px solid #333;
          border-top: 2px solid #00bcd4;
          border-radius: 50%;
          animation: spin 1s linear infinite;
          margin-bottom: 8px;
        }
        .loading-text {
          font-size: 12px;
          color: #888;
        }
      }
      .error-container {
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        height: 50px;
        .error-text {
          font-size: 12px;
          color: #ff6b6b;
          margin-bottom: 8px;
        }
        .retry-btn {
          background: #ff6b6b;
          color: white;
          border: none;
          padding: 4px 8px;
          border-radius: 4px;
          font-size: 10px;
          cursor: pointer;
          &:hover {
            background: #ff5252;
          }
        }
      }
    }
  }
  @keyframes spin {
    0% { transform: rotate(0deg); }
    100% { transform: rotate(360deg); }
  }
  .down {
    padding: 6px 4px;
    padding-bottom: 0;
    width: 100%;
    display: flex;
    height: 255px;
    justify-content: space-between;
    .bg-color-black {
      border-radius: 5px;
    }
    .ranking {
      padding: 10px;
      width: 59%;
      .dv-scr-rank-board {
        height: 225px;
      }
    }
    .percent {
      width: 40%;
      display: flex;
      flex-wrap: wrap;
      .item {
        width: 50%;
        height: 120px;
        span {
          margin-top: 8px;
          font-size: 14px;
          display: flex;
          justify-content: center;
        }
      }
      .water {
        width: 100%;
        .dv-wa-le-po {
          height: 120px;
        }
      }
    }
  }
}
</style>
