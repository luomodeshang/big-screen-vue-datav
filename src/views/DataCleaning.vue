<template>
  <div class="cleaning-page">
    <!-- 头部 -->
    <div class="header">
      <div class="header-left">
        <h1>数据清洗平台</h1>
        <p class="subtitle">工业大数据清洗与处理系统</p>
      </div>
      <div class="header-right">
        <button class="back-btn" @click="goBack">
          <i class="fas fa-arrow-left"></i> 返回大屏
        </button>
        <div class="time-display">{{ currentTime }}</div>
      </div>
    </div>

    <!-- 主要内容区域 -->
    <div class="main-content">
      <!-- 左侧：配置和操作 -->
      <div class="left-panel">
        <!-- 数据库配置 -->
        <div class="config-section">
          <h3>
            <i class="fas fa-database"></i> 数据库配置
          </h3>
          <div class="config-form">
            <div class="form-item">
              <label>服务器:</label>
              <input v-model="dbConfig.server" type="text" placeholder="例如: DESKTOP-XXX\SQLEXPRESS" />
            </div>
            <div class="form-item">
              <label>原始数据库:</label>
              <input v-model="dbConfig.database_original" type="text" />
            </div>
            <div class="form-item">
              <label>原始表:</label>
              <input v-model="dbConfig.table_original" type="text" />
            </div>
            <div class="form-item">
              <label>清洗后数据库:</label>
              <input v-model="dbConfig.database_cleaned" type="text" />
            </div>
            <div class="form-item">
              <label>清洗后表:</label>
              <input v-model="dbConfig.table_cleaned" type="text" />
            </div>
            <button class="save-config-btn" @click="saveConfig">
              <i class="fas fa-save"></i> 保存配置
            </button>
          </div>
        </div>

        <!-- 数据操作 -->
        <div class="operation-section">
          <h3>
            <i class="fas fa-tools"></i> 数据操作
          </h3>
          <div class="operation-buttons">
            <button class="op-btn load-btn" @click="loadData" :disabled="loading">
              <i class="fas fa-download"></i> 加载数据
            </button>
            <button class="op-btn reset-btn" @click="resetData" :disabled="!hasData">
              <i class="fas fa-undo"></i> 重置数据
            </button>
            <button class="op-btn save-btn" @click="saveCleanedData" :disabled="!hasCleanedData">
              <i class="fas fa-save"></i> 保存清洗结果
            </button>
          </div>
        </div>

        <!-- 清洗操作 -->
        <div class="cleaning-section">
          <h3>
            <i class="fas fa-broom"></i> 数据清洗
          </h3>
          <div class="cleaning-buttons">
            <button 
              class="clean-btn missing-btn" 
              @click="performCleaning('missing')"
              :disabled="!hasData || cleaning"
            >
              <i class="fas fa-exclamation-circle"></i> 处理缺失值
            </button>
            <button 
              class="clean-btn outlier-btn" 
              @click="performCleaning('outlier')"
              :disabled="!hasData || cleaning"
            >
              <i class="fas fa-filter"></i> 去除离群值
            </button>
            <button 
              class="clean-btn filter-btn" 
              @click="performCleaning('filter')"
              :disabled="!hasData || cleaning"
            >
              <i class="fas fa-wave-square"></i> 数据滤波
            </button>
            <button 
              class="clean-btn normalize-btn" 
              @click="performCleaning('normalize')"
              :disabled="!hasData || cleaning"
            >
              <i class="fas fa-chart-line"></i> 数据标准化
            </button>
          </div>
        </div>

        <!-- 数据统计 -->
        <div class="stats-section" v-if="dataStats">
          <h3>
            <i class="fas fa-chart-bar"></i> 数据统计
          </h3>
          <div class="stats-content">
            <div class="stat-item">
              <span class="stat-label">总行数:</span>
              <span class="stat-value">{{ dataStats.rows }}</span>
            </div>
            <div class="stat-item">
              <span class="stat-label">总列数:</span>
              <span class="stat-value">{{ dataStats.columns }}</span>
            </div>
          </div>
        </div>
      </div>

      <!-- 右侧：数据预览和可视化 -->
      <div class="right-panel">
        <!-- 数据预览标签页 -->
        <div class="preview-tabs">
          <button 
            :class="['tab-btn', { active: activeTab === 'table' }]"
            @click="activeTab = 'table'"
          >
            数据表格
          </button>
          <button 
            :class="['tab-btn', { active: activeTab === 'visualization' }]"
            @click="handleVisualizationTabClick"
            :disabled="!hasData"
          >
            数据可视化
          </button>
          <button 
            :class="['tab-btn', { active: activeTab === 'dynamic' }]"
            @click="activeTab = 'dynamic'"
          >
            动态清洗
          </button>
        </div>

        <!-- 数据表格 -->
        <div v-if="activeTab === 'table'" class="data-preview">
          <div v-if="loading" class="loading-state">
            <i class="fas fa-spinner fa-spin"></i> 加载中...
          </div>
          <div v-else-if="!hasData" class="empty-state">
            <i class="fas fa-database"></i>
            <p>请先加载数据</p>
          </div>
          <div v-else class="table-container">
            <div class="table-tabs">
              <button 
                :class="['table-tab-btn', { active: tableDataTab === 'original' }]"
                @click="tableDataTab = 'original'"
              >
                原始数据
              </button>
              <button 
                :class="['table-tab-btn', { active: tableDataTab === 'cleaned' }]"
                @click="tableDataTab = 'cleaned'"
                :disabled="!hasCleanedData"
              >
                清洗后数据
              </button>
            </div>
            <table class="data-table">
              <thead>
                <tr>
                  <th v-for="col in tableColumns" :key="col">{{ col }}</th>
                </tr>
              </thead>
              <tbody>
                <tr v-for="(row, idx) in tableData" :key="idx">
                  <td v-for="col in tableColumns" :key="col">
                    {{ formatValue(row[col]) }}
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
        </div>

        <!-- 动态清洗演示 - 使用iframe嵌入原动态清洗演示平台 -->
        <div v-if="activeTab === 'dynamic'" class="dynamic-cleaning-preview">
          <div class="dynamic-iframe-wrapper">
            <iframe
              src="http://127.0.0.1:5001/"
              title="数据清洗动态演示平台"
              frameborder="0"
              class="dynamic-iframe"
              @load="onDynamicIframeLoad"
            ></iframe>
            <div v-if="!dynamicIframeLoaded" class="iframe-loading">
              <i class="fas fa-spinner fa-spin"></i>
              <p>正在加载动态清洗演示平台...</p>
              <p class="iframe-tip">如果无法加载，请确保数据清洗动态演示平台正在运行（端口5001）</p>
            </div>
          </div>
        </div>

        <!-- 数据可视化 -->
        <div v-if="activeTab === 'visualization'" class="visualization-preview">
          <div v-if="loading || loadingViz" class="loading-state">
            <i class="fas fa-spinner fa-spin"></i> 加载中...
          </div>
          <div v-else-if="!hasData" class="empty-state">
            <i class="fas fa-chart-line"></i>
            <p>请先加载数据</p>
          </div>
          <div v-else class="charts-container">
            <!-- 四个图表：2x2 布局 -->
            <div class="chart-grid">
              <!-- 1. 缺失值处理效果 - 饼图 -->
              <div class="chart-item">
                <h4>缺失值处理效果</h4>
                <div class="chart-wrapper" ref="missingChart"></div>
              </div>

              <!-- 2. 滤波处理效果 - 折线图 -->
              <div class="chart-item">
                <h4>滤波处理效果</h4>
                <div class="chart-wrapper" ref="filterChart"></div>
              </div>

              <!-- 3. 离群值处理效果 - 散点图 -->
              <div class="chart-item">
                <h4>离群值处理效果</h4>
                <div class="chart-wrapper" ref="outlierChart"></div>
              </div>

              <!-- 4. 标准化处理效果 - 散点图 -->
              <div class="chart-item">
                <h4>标准化处理效果</h4>
                <div class="chart-wrapper" ref="normalizeChart"></div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 消息提示 -->
    <div v-if="message" :class="['message', messageType]">
      {{ message }}
      <button class="close-message" @click="message = ''">×</button>
    </div>
  </div>
</template>

<script>
import { ref, computed, onMounted, onUnmounted, watch, nextTick } from 'vue'
import axios from 'axios'
import * as echarts from 'echarts'

export default {
  name: 'DataCleaning',
  setup() {
    const currentTime = ref('')
    const timer = ref(null)
    const loading = ref(false)
    const loadingViz = ref(false)
    const cleaning = ref(false)
    const isVisualizationLoading = ref(false) // 防止重复调用
    const activeTab = ref('table')
    const tableDataTab = ref('original')
    const message = ref('')
    const messageType = ref('info')
    
    const missingChart = ref(null)
    const filterChart = ref(null)
    const outlierChart = ref(null)
    const normalizeChart = ref(null)
    
    const dynamicIframeLoaded = ref(false)
    
    let chartInstances = {
      missing: null,
      filter: null,
      outlier: null,
      normalize: null,
      dynamicNoise: null,
      dynamicVibration: null,
      dynamicOutlier: null
    }
    
    const dbConfig = ref({
      server: '',
      database_original: 'DataAnalysis',
      database_cleaned: 'DataAnalysis',
      table_original: 'BK_DataModel',
      table_cleaned: 'BK_DataModel_Immediate'
    })
    
    const originalData = ref([])
    const cleanedData = ref([])
    const dataStats = ref(null)

    const hasData = computed(() => originalData.value.length > 0)
    const hasCleanedData = computed(() => cleanedData.value.length > 0)
    
    const tableData = computed(() => {
      if (tableDataTab.value === 'cleaned' && hasCleanedData.value) {
        return cleanedData.value.slice(0, 50)
      }
      return originalData.value.slice(0, 50)
    })
    
    const tableColumns = computed(() => {
      if (tableData.value.length === 0) return []
      return Object.keys(tableData.value[0])
    })

    const updateTime = () => {
      const now = new Date()
      currentTime.value = now.toLocaleString('zh-CN', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit',
        second: '2-digit'
      })
    }

    const showMessage = (text, type = 'info') => {
      message.value = text
      messageType.value = type
      setTimeout(() => {
        message.value = ''
      }, 5000)
    }

    const formatValue = (value) => {
      if (value === null || value === undefined) return '-'
      if (typeof value === 'number') {
        return value.toFixed(3)
      }
      return String(value)
    }

    const goBack = () => {
      window.history.back()
    }

    const loadConfig = async () => {
      try {
        const response = await axios.get('/api/cleaning/config')
        if (response.data.status === 'success') {
          Object.assign(dbConfig.value, response.data.data)
        }
      } catch (error) {
        console.error('加载配置失败:', error)
      }
    }

    const saveConfig = async () => {
      try {
        const response = await axios.post('/api/cleaning/config', dbConfig.value)
        if (response.data.status === 'success') {
          showMessage('配置已保存', 'success')
        } else {
          showMessage(response.data.message || '保存失败', 'error')
        }
      } catch (error) {
        showMessage('保存配置失败: ' + (error.response?.data?.message || error.message), 'error')
      }
    }

    const loadData = async () => {
      loading.value = true
      try {
        const response = await axios.post('/api/cleaning/load', {
          table_original: dbConfig.value.table_original,
          limit: 2000
        })
        if (response.data.status === 'success') {
          originalData.value = response.data.data.preview || []
          cleanedData.value = []
          dataStats.value = {
            rows: response.data.data.rows,
            columns: response.data.data.columns.length
          }
          showMessage(`成功加载 ${response.data.data.rows} 条数据`, 'success')
          // 如果当前在可视化标签页，自动加载可视化
          if (activeTab.value === 'visualization') {
            await nextTick()
            loadVisualization()
          }
        } else {
          showMessage(response.data.message || '加载失败', 'error')
        }
      } catch (error) {
        showMessage('加载数据失败: ' + (error.response?.data?.message || error.message), 'error')
      } finally {
        loading.value = false
      }
    }

    const performCleaning = async (operation) => {
      cleaning.value = true
      try {
        const response = await axios.post('/api/cleaning/clean', { operation })
        if (response.data.status === 'success') {
          cleanedData.value = response.data.data.preview || []
          showMessage(response.data.message || '清洗完成', 'success')
          // 如果当前在可视化标签页，更新可视化
          if (activeTab.value === 'visualization') {
            await nextTick()
            // 延迟一下确保DOM已更新，并确保容器引用正确
            setTimeout(() => {
              // 重新获取容器引用
              if (missingChart.value && filterChart.value && outlierChart.value && normalizeChart.value) {
                loadVisualization()
              } else {
                // 如果容器不存在，等待更长时间
                setTimeout(() => {
                  loadVisualization()
                }, 500)
              }
            }, 300)
          }
        } else {
          showMessage(response.data.message || '清洗失败', 'error')
        }
      } catch (error) {
        showMessage('清洗操作失败: ' + (error.response?.data?.message || error.message), 'error')
      } finally {
        cleaning.value = false
      }
    }

    const handleVisualizationTabClick = () => {
      activeTab.value = 'visualization'
      // loadVisualization 内部会持续等待容器准备好
      if (hasData.value) {
        loadVisualization()
      }
    }
    
    const resetData = async () => {
      try {
        const response = await axios.post('/api/cleaning/reset')
        if (response.data.status === 'success') {
          cleanedData.value = []
          activeTab.value = 'original'
          showMessage('数据已重置', 'success')
        } else {
          showMessage(response.data.message || '重置失败', 'error')
        }
      } catch (error) {
        showMessage('重置数据失败: ' + (error.response?.data?.message || error.message), 'error')
      }
    }

    const saveCleanedData = async () => {
      try {
        const response = await axios.post('/api/cleaning/save')
        if (response.data.status === 'success') {
          showMessage(response.data.message || '保存成功', 'success')
        } else {
          showMessage(response.data.message || '保存失败', 'error')
        }
      } catch (error) {
        showMessage('保存数据失败: ' + (error.response?.data?.message || error.message), 'error')
      }
    }

    const loadVisualization = async () => {
      if (!hasData.value) {
        console.warn('没有数据，无法加载可视化')
        return
      }
      
      // 确保当前在可视化标签页
      if (activeTab.value !== 'visualization') {
        console.warn('当前不在可视化标签页，取消加载')
        return
      }
      
      // 防止重复调用
      if (isVisualizationLoading.value) {
        console.warn('可视化正在加载中，跳过重复调用')
        return
      }
      
      isVisualizationLoading.value = true
      // 关键：确保 loadingViz 为 false，这样容器才会显示
      loadingViz.value = false
      
      try {
        // 等待DOM更新，确保标签页切换完成，容器已渲染
        await nextTick()
        await new Promise(resolve => setTimeout(resolve, 200))
        
        // 直接通过DOM查询获取容器，不依赖ref
        const getContainer = (index) => {
          const chartGrid = document.querySelector('.chart-grid')
          if (!chartGrid) {
            const chartsContainer = document.querySelector('.charts-container')
            if (chartsContainer) {
              const grid = chartsContainer.querySelector('.chart-grid')
              if (grid) {
                const items = grid.querySelectorAll('.chart-wrapper')
                return items[index] || null
              }
            }
            return null
          }
          const chartItems = chartGrid.querySelectorAll('.chart-wrapper')
          return chartItems[index] || null
        }
        
        // 获取所有容器，等待容器渲染
        let containers = {
          missing: null,
          filter: null,
          outlier: null,
          normalize: null
        }
        
        // 最多等待5秒，每200ms检查一次
        const maxWait = 5000
        const checkInterval = 200
        let waited = 0
        
        while (waited < maxWait) {
          containers.missing = getContainer(0)
          containers.filter = getContainer(1)
          containers.outlier = getContainer(2)
          containers.normalize = getContainer(3)
          
          if (containers.missing && containers.filter && containers.outlier && containers.normalize) {
            console.log('所有容器已找到！')
            break
          }
          
          await new Promise(resolve => setTimeout(resolve, checkInterval))
          waited += checkInterval
          await nextTick()
        }
        
        if (!containers.missing || !containers.filter || !containers.outlier || !containers.normalize) {
          console.error('无法找到所有容器，使用默认尺寸初始化')
        }
        
        // 获取可视化数据
        const response = await axios.get('/api/cleaning/visualization')
        
        if (response.data.status === 'success') {
          const vizData = response.data.data
          
          // 确保父容器有尺寸
          const chartGrid = document.querySelector('.chart-grid')
          const chartsContainer = document.querySelector('.charts-container')
          const visualizationPreview = document.querySelector('.visualization-preview')
          
          // 设置父容器尺寸
          if (visualizationPreview) {
            const rect = visualizationPreview.getBoundingClientRect()
            if (rect.width === 0 || rect.height === 0) {
              visualizationPreview.style.width = '100%'
              visualizationPreview.style.height = '100%'
              visualizationPreview.style.minHeight = '600px'
            }
          }
          
          if (chartsContainer) {
            const rect = chartsContainer.getBoundingClientRect()
            if (rect.width === 0 || rect.height === 0) {
              chartsContainer.style.width = '100%'
              chartsContainer.style.height = '100%'
              chartsContainer.style.minHeight = '600px'
            }
          }
          
          if (chartGrid) {
            const rect = chartGrid.getBoundingClientRect()
            if (rect.width === 0 || rect.height === 0) {
              chartGrid.style.width = '100%'
              chartGrid.style.height = '600px'
              chartGrid.style.minHeight = '600px'
            }
          }
          
          // 等待父容器尺寸生效
          await new Promise(resolve => setTimeout(resolve, 100))
          
          // 获取父容器实际宽度
          const parentWidth = chartGrid ? chartGrid.getBoundingClientRect().width : window.innerWidth - 100
          const containerWidth = Math.max(400, Math.floor((parentWidth - 60) / 2))
          const containerHeight = 280
          
          // 设置每个图表容器尺寸
          Object.values(containers).forEach((container) => {
            if (container) {
              // 直接设置固定尺寸，不依赖 getBoundingClientRect
              container.style.width = `${containerWidth}px`
              container.style.height = `${containerHeight}px`
              container.style.minWidth = `${containerWidth}px`
              container.style.minHeight = `${containerHeight}px`
              container.style.display = 'block'
              container.style.visibility = 'visible'
              container.style.position = 'relative'
            }
          })
          
          // 等待容器尺寸生效
          await new Promise(resolve => setTimeout(resolve, 200))
          
          // 更新图表
          updateCharts(vizData, containers)
          
          // 图表初始化后，再次 resize 确保显示
          setTimeout(() => {
            Object.values(chartInstances).forEach(chart => {
              if (chart) {
                try {
                  chart.resize()
                } catch (e) {
                  console.warn('图表 resize 失败:', e)
                }
              }
            })
          }, 300)
        } else {
          console.error('可视化数据加载失败:', response.data.message)
        }
      } catch (error) {
        console.error('加载可视化数据失败:', error)
        if (error.response) {
          console.error('错误详情:', error.response.data)
        }
      } finally {
        loadingViz.value = false
        isVisualizationLoading.value = false
      }
    }

    const updateCharts = (vizData, containers = null) => {
      console.log('更新图表，数据:', vizData)
      
      // 如果没有传入容器，使用ref（向后兼容）
      const missingContainer = containers?.missing || missingChart.value
      const filterContainer = containers?.filter || filterChart.value
      const outlierContainer = containers?.outlier || outlierChart.value
      const normalizeContainer = containers?.normalize || normalizeChart.value
      
      // 1. 缺失值饼图
      if (vizData.missing_value_chart) {
        if (!missingContainer) {
          console.error('缺失值饼图容器不存在')
        } else {
          try {
            console.log('初始化缺失值饼图，容器:', missingContainer)
            if (chartInstances.missing) {
              chartInstances.missing.dispose()
            }
            // 获取容器尺寸，优先使用内联样式
            const style = window.getComputedStyle(missingContainer)
            let width = parseFloat(style.width) || missingContainer.offsetWidth || 400
            let height = parseFloat(style.height) || missingContainer.offsetHeight || 300
            
            // 如果还是0，使用 getBoundingClientRect
            if (width === 0 || height === 0) {
              const rect = missingContainer.getBoundingClientRect()
              width = rect.width || 400
              height = rect.height || 300
            }
            
            // 确保有最小尺寸
            if (width === 0 || isNaN(width)) width = 400
            if (height === 0 || isNaN(height)) height = 300
            chartInstances.missing = echarts.init(missingContainer, 'dark', {
              width: width,
              height: height
            })
            
            const option = {
              backgroundColor: 'transparent',
              tooltip: {
                trigger: 'item',
                formatter: '{b}: {c} ({d}%)'
              },
              legend: {
                bottom: '5%',
                left: 'center',
                textStyle: { color: '#e0e0e0' }
              },
              series: [{
                type: 'pie',
                radius: ['40%', '70%'],
                avoidLabelOverlap: false,
                itemStyle: {
                  borderRadius: 10,
                  borderColor: '#fff',
                  borderWidth: 2
                },
                label: {
                  show: true,
                  formatter: '{b}\n{d}%',
                  color: '#fff',
                  fontSize: 12
                },
                emphasis: {
                  label: {
                    show: true,
                    fontSize: 14,
                    fontWeight: 'bold'
                  }
                },
                data: [
                  { 
                    value: vizData.missing_value_chart.values[0], 
                    name: vizData.missing_value_chart.labels[0], 
                    itemStyle: { color: '#27ae60' } 
                  },
                  { 
                    value: vizData.missing_value_chart.values[1], 
                    name: vizData.missing_value_chart.labels[1], 
                    itemStyle: { color: '#e74c3c' } 
                  }
                ]
              }]
            }
            chartInstances.missing.setOption(option)
            // 延迟 resize 确保容器尺寸已更新
            setTimeout(() => {
              if (chartInstances.missing) {
                chartInstances.missing.resize()
              }
            }, 100)
            setTimeout(() => {
              if (chartInstances.missing) {
                chartInstances.missing.resize()
              }
            }, 500)
            console.log('缺失值饼图初始化成功')
          } catch (e) {
            console.error('缺失值饼图更新失败:', e)
            console.error('错误详情:', e.stack)
          }
        }
      } else {
        console.warn('缺失值饼图数据不存在')
      }

      // 2. 滤波折线图
      if (vizData.filter_chart && filterContainer) {
        try {
          if (chartInstances.filter) {
            chartInstances.filter.dispose()
          }
          const style = window.getComputedStyle(filterContainer)
          let width = parseFloat(style.width) || filterContainer.offsetWidth || 400
          let height = parseFloat(style.height) || filterContainer.offsetHeight || 300
          if (width === 0 || height === 0) {
            const rect = filterContainer.getBoundingClientRect()
            width = rect.width || 400
            height = rect.height || 300
          }
          if (width === 0 || isNaN(width)) width = 400
          if (height === 0 || isNaN(height)) height = 300
          chartInstances.filter = echarts.init(filterContainer, 'dark', {
            width: width,
            height: height
          })
          
          const series = []
          if (vizData.filter_chart.original) {
            series.push({
              name: '原始数据',
              type: 'line',
              data: vizData.filter_chart.original.filter(v => v !== null && v !== undefined),
              smooth: true,
              lineStyle: { color: '#3498db', width: 2 },
              symbol: 'none'
            })
          }
          if (vizData.filter_chart.noisy) {
            series.push({
              name: '噪声数据',
              type: 'line',
              data: vizData.filter_chart.noisy.filter(v => v !== null && v !== undefined),
              smooth: true,
              lineStyle: { color: '#e74c3c', width: 2 },
              symbol: 'none'
            })
          }
          if (vizData.filter_chart.cleaned) {
            series.push({
              name: '清洗后数据',
              type: 'line',
              data: vizData.filter_chart.cleaned.filter(v => v !== null && v !== undefined),
              smooth: true,
              lineStyle: { color: '#27ae60', width: 2 },
              symbol: 'none'
            })
          }
          
          const option = {
            backgroundColor: 'transparent',
            tooltip: {
              trigger: 'axis',
              axisPointer: { type: 'cross' }
            },
            legend: {
              data: series.map(s => s.name),
              textStyle: { color: '#e0e0e0' },
              bottom: 0
            },
            grid: {
              left: '3%',
              right: '4%',
              bottom: '15%',
              top: '10%',
              containLabel: true
            },
            xAxis: {
              type: 'category',
              boundaryGap: false,
              data: vizData.filter_chart.indices || [],
              axisLabel: { color: '#b0b0b0', fontSize: 10 },
              name: '数据点序号',
              nameTextStyle: { color: '#e0e0e0' }
            },
            yAxis: {
              type: 'value',
              min: 0,
              max: 100,
              axisLabel: { color: '#b0b0b0', fontSize: 10 },
              name: 'noise_X',
              nameTextStyle: { color: '#e0e0e0' },
              splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.1)' } }
            },
            series
          }
          chartInstances.filter.setOption(option)
          setTimeout(() => {
            if (chartInstances.filter) {
              chartInstances.filter.resize()
            }
          }, 100)
          setTimeout(() => {
            if (chartInstances.filter) {
              chartInstances.filter.resize()
            }
          }, 500)
          console.log('滤波折线图初始化成功')
        } catch (e) {
          console.error('滤波折线图更新失败:', e)
          console.error('错误详情:', e.stack)
        }
      } else {
        console.warn('滤波折线图数据不存在')
      }

      // 3. 离群值散点图
      if (vizData.outlier_chart) {
        if (!outlierContainer) {
          console.error('离群值散点图容器不存在')
        } else {
          try {
            console.log('初始化离群值散点图，容器:', outlierContainer)
            if (chartInstances.outlier) {
              chartInstances.outlier.dispose()
            }
            const style = window.getComputedStyle(outlierContainer)
            let width = parseFloat(style.width) || outlierContainer.offsetWidth || 400
            let height = parseFloat(style.height) || outlierContainer.offsetHeight || 300
            if (width === 0 || height === 0) {
              const rect = outlierContainer.getBoundingClientRect()
              width = rect.width || 400
              height = rect.height || 300
            }
            if (width === 0 || isNaN(width)) width = 400
            if (height === 0 || isNaN(height)) height = 300
            chartInstances.outlier = echarts.init(outlierContainer, 'dark', {
              width: width,
              height: height
            })
            
            const series = []
            if (vizData.outlier_chart.data?.original) {
              const data = []
              for (let i = 0; i < Math.min(vizData.outlier_chart.data.original.x.length, vizData.outlier_chart.data.original.y.length); i++) {
                data.push([vizData.outlier_chart.data.original.x[i], vizData.outlier_chart.data.original.y[i]])
              }
              series.push({
                name: '原始数据',
                type: 'scatter',
                data: data,
                symbolSize: 6,
                itemStyle: { color: '#27ae60', opacity: 0.6 }
              })
            }
            if (vizData.outlier_chart.data?.noisy) {
              if (vizData.outlier_chart.data.noisy.normal) {
                const data = []
                for (let i = 0; i < Math.min(vizData.outlier_chart.data.noisy.normal.x.length, vizData.outlier_chart.data.noisy.normal.y.length); i++) {
                  data.push([vizData.outlier_chart.data.noisy.normal.x[i], vizData.outlier_chart.data.noisy.normal.y[i]])
                }
                series.push({
                  name: '正常数据',
                  type: 'scatter',
                  data: data,
                  symbolSize: 4,
                  itemStyle: { color: '#95a5a6', opacity: 0.6 }
                })
              }
              if (vizData.outlier_chart.data.noisy.outliers) {
                const data = []
                for (let i = 0; i < Math.min(vizData.outlier_chart.data.noisy.outliers.x.length, vizData.outlier_chart.data.noisy.outliers.y.length); i++) {
                  data.push([vizData.outlier_chart.data.noisy.outliers.x[i], vizData.outlier_chart.data.noisy.outliers.y[i]])
                }
                series.push({
                  name: '离群值',
                  type: 'scatter',
                  data: data,
                  symbolSize: 10,
                  symbol: 'rect',
                  itemStyle: { color: '#e74c3c', opacity: 0.9 }
                })
              }
            }
            if (vizData.outlier_chart.data?.cleaned) {
              const data = []
              for (let i = 0; i < Math.min(vizData.outlier_chart.data.cleaned.x.length, vizData.outlier_chart.data.cleaned.y.length); i++) {
                data.push([vizData.outlier_chart.data.cleaned.x[i], vizData.outlier_chart.data.cleaned.y[i]])
              }
              series.push({
                name: '清洗后数据',
                type: 'scatter',
                data: data,
                symbolSize: 6,
                itemStyle: { color: '#3498db', opacity: 0.6 }
              })
            }
            
            const option = {
              backgroundColor: 'transparent',
              tooltip: {
                trigger: 'item',
                formatter: (params) => `${params.seriesName}<br/>X: ${params.value[0]?.toFixed(3) || 0}<br/>Y: ${params.value[1]?.toFixed(3) || 0}`
              },
              legend: {
                data: series.map(s => s.name),
                textStyle: { color: '#e0e0e0' },
                bottom: 0
              },
              grid: {
                left: '3%',
                right: '4%',
                bottom: '15%',
                top: '10%',
                containLabel: true
              },
              xAxis: {
                type: 'value',
                name: vizData.outlier_chart.x_col || 'X误差',
                nameTextStyle: { color: '#e0e0e0' },
                axisLabel: { color: '#b0b0b0', fontSize: 10 },
                splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.1)' } }
              },
              yAxis: {
                type: 'value',
                name: vizData.outlier_chart.y_col || 'Y误差',
                nameTextStyle: { color: '#e0e0e0' },
                axisLabel: { color: '#b0b0b0', fontSize: 10 },
                splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.1)' } }
              },
              series
            }
            chartInstances.outlier.setOption(option)
            setTimeout(() => {
              if (chartInstances.outlier) {
                chartInstances.outlier.resize()
              }
            }, 100)
            setTimeout(() => {
              if (chartInstances.outlier) {
                chartInstances.outlier.resize()
              }
            }, 500)
            console.log('离群值散点图初始化成功')
          } catch (e) {
            console.error('离群值散点图更新失败:', e)
            console.error('错误详情:', e.stack)
          }
        }
      } else {
        console.warn('离群值散点图数据不存在')
      }

      // 4. 标准化散点图
      if (vizData.normalize_chart) {
        if (!normalizeContainer) {
          console.error('标准化散点图容器不存在')
        } else {
          try {
            console.log('初始化标准化散点图，容器:', normalizeContainer)
            if (chartInstances.normalize) {
              chartInstances.normalize.dispose()
            }
            const style = window.getComputedStyle(normalizeContainer)
            let width = parseFloat(style.width) || normalizeContainer.offsetWidth || 400
            let height = parseFloat(style.height) || normalizeContainer.offsetHeight || 300
            if (width === 0 || height === 0) {
              const rect = normalizeContainer.getBoundingClientRect()
              width = rect.width || 400
              height = rect.height || 300
            }
            if (width === 0 || isNaN(width)) width = 400
            if (height === 0 || isNaN(height)) height = 300
            chartInstances.normalize = echarts.init(normalizeContainer, 'dark', {
              width: width,
              height: height
            })
            
            const series = []
            if (vizData.normalize_chart.pairs && Array.isArray(vizData.normalize_chart.pairs)) {
              vizData.normalize_chart.pairs.forEach(pair => {
                const data = []
                for (let i = 0; i < Math.min(pair.x.length, pair.y.length); i++) {
                  data.push([pair.x[i], pair.y[i]])
                }
                series.push({
                  name: pair.name,
                  type: 'scatter',
                  data: data,
                  symbolSize: 4,
                  itemStyle: { color: pair.color, opacity: 0.6 }
                })
              })
            }
            
            const xAxisConfig = {
              type: 'value',
              name: 'X误差值',
              nameTextStyle: { color: '#e0e0e0' },
              axisLabel: { color: '#b0b0b0', fontSize: 10 },
              splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.1)' } }
            }
            if (vizData.normalize_chart.is_normalized) {
              xAxisConfig.min = -1.5
              xAxisConfig.max = 1.5
            }
            
            const yAxisConfig = {
              type: 'value',
              name: 'Y误差值',
              nameTextStyle: { color: '#e0e0e0' },
              axisLabel: { color: '#b0b0b0', fontSize: 10 },
              splitLine: { lineStyle: { color: 'rgba(255, 255, 255, 0.1)' } }
            }
            if (vizData.normalize_chart.is_normalized) {
              yAxisConfig.min = -1.5
              yAxisConfig.max = 1.5
            }
            
            const option = {
              backgroundColor: 'transparent',
              tooltip: {
                trigger: 'item',
                formatter: (params) => `${params.seriesName}<br/>X: ${params.value[0]?.toFixed(3) || 0}<br/>Y: ${params.value[1]?.toFixed(3) || 0}`
              },
              legend: {
                data: series.map(s => s.name),
                textStyle: { color: '#e0e0e0' },
                bottom: 0
              },
              grid: {
                left: '3%',
                right: '4%',
                bottom: '15%',
                top: '10%',
                containLabel: true
              },
              xAxis: xAxisConfig,
              yAxis: yAxisConfig,
              series
            }
            chartInstances.normalize.setOption(option)
            setTimeout(() => {
              if (chartInstances.normalize) {
                chartInstances.normalize.resize()
              }
            }, 100)
            setTimeout(() => {
              if (chartInstances.normalize) {
                chartInstances.normalize.resize()
              }
            }, 500)
            console.log('标准化散点图初始化成功')
          } catch (e) {
            console.error('标准化散点图更新失败:', e)
            console.error('错误详情:', e.stack)
          }
        }
      } else {
        console.warn('标准化散点图数据不存在')
      }
      
      console.log('所有图表更新完成')
      
      // 响应式调整
      setTimeout(() => {
        Object.values(chartInstances).forEach(chart => {
          if (chart) {
            try {
              chart.resize()
            } catch (e) {
              console.warn('图表resize失败:', e)
            }
          }
        })
      }, 300)
    }

    // 监听数据变化，自动更新可视化
    watch([hasData, hasCleanedData], () => {
      if (hasData.value && activeTab.value === 'visualization' && !isVisualizationLoading.value) {
        loadVisualization()
      }
    })

    watch(activeTab, (newTab) => {
      if (newTab === 'visualization' && hasData.value && !isVisualizationLoading.value) {
        // loadVisualization 内部会等待容器准备好
        loadVisualization()
      }
    })

    onMounted(() => {
      updateTime()
      timer.value = setInterval(updateTime, 1000)
      loadConfig()
    })

    const startDynamicCleaning = () => {
      // iframe会自动加载，无需额外操作
    }

    const onDynamicIframeLoad = () => {
      dynamicIframeLoaded.value = true
    }

    onUnmounted(() => {
      if (timer.value) clearInterval(timer.value)
      // 销毁所有图表实例（不包括动态清洗的iframe）
      Object.values(chartInstances).forEach(chart => {
        if (chart) chart.dispose()
      })
    })

    return {
      currentTime,
      loading,
      loadingViz,
      cleaning,
      activeTab,
      tableDataTab,
      message,
      messageType,
      dbConfig,
      originalData,
      cleanedData,
      dataStats,
      hasData,
      hasCleanedData,
      tableData,
      tableColumns,
      missingChart,
      filterChart,
      outlierChart,
      normalizeChart,
      dynamicIframeLoaded,
      startDynamicCleaning,
      onDynamicIframeLoad,
      updateTime,
      showMessage,
      formatValue,
      goBack,
      handleVisualizationTabClick,
      loadConfig,
      saveConfig,
      loadData,
      performCleaning,
      resetData,
      saveCleanedData,
      loadVisualization
    }
  }
}
</script>

<style scoped>
.cleaning-page {
  min-height: 100vh;
  background: linear-gradient(135deg, #0c1426 0%, #1a2332 100%);
  color: #fff;
  font-family: 'Arial', sans-serif;
  padding: 20px;
}

.header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px 30px;
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(10px);
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.1);
  margin-bottom: 20px;
}

.header-left h1 {
  margin: 0 0 5px 0;
  font-size: 28px;
  font-weight: bold;
  background: linear-gradient(45deg, #00d4ff, #5b73ff);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
}

.subtitle {
  margin: 0;
  font-size: 14px;
  color: #b0b0b0;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 20px;
}

.back-btn {
  padding: 10px 20px;
  background: linear-gradient(45deg, #ff6b6b, #ee5a24);
  border: none;
  border-radius: 8px;
  color: white;
  cursor: pointer;
  font-size: 14px;
  font-weight: bold;
  transition: all 0.3s ease;
  display: inline-flex;
  align-items: center;
  gap: 8px;
}

.back-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 15px rgba(255, 107, 107, 0.4);
}

.time-display {
  font-size: 16px;
  font-weight: bold;
  color: #00d4ff;
}

.main-content {
  display: grid;
  grid-template-columns: 400px 1fr;
  gap: 20px;
}

.left-panel {
  display: flex;
  flex-direction: column;
  gap: 20px;
}

.config-section,
.operation-section,
.cleaning-section,
.stats-section {
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 12px;
  padding: 20px;
}

.config-section h3,
.operation-section h3,
.cleaning-section h3,
.stats-section h3 {
  margin: 0 0 15px 0;
  font-size: 18px;
  color: #00d4ff;
  display: flex;
  align-items: center;
  gap: 10px;
}

.config-form {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.form-item {
  display: flex;
  flex-direction: column;
  gap: 5px;
}

.form-item label {
  font-size: 13px;
  color: #b0b0b0;
  font-weight: 500;
}

.form-item input {
  padding: 8px 12px;
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 6px;
  background: rgba(255, 255, 255, 0.05);
  color: #fff;
  font-size: 14px;
}

.form-item input:focus {
  outline: none;
  border-color: #00d4ff;
  box-shadow: 0 0 10px rgba(0, 212, 255, 0.3);
}

.save-config-btn {
  padding: 10px;
  background: linear-gradient(45deg, #22c55e, #16a34a);
  border: none;
  border-radius: 6px;
  color: white;
  cursor: pointer;
  font-size: 14px;
  font-weight: bold;
  margin-top: 10px;
  transition: all 0.3s ease;
}

.save-config-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 15px rgba(34, 197, 94, 0.4);
}

.operation-buttons,
.cleaning-buttons {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.op-btn,
.clean-btn {
  padding: 12px;
  border: none;
  border-radius: 8px;
  color: white;
  cursor: pointer;
  font-size: 14px;
  font-weight: bold;
  transition: all 0.3s ease;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
}

.op-btn:disabled,
.clean-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.load-btn {
  background: linear-gradient(45deg, #3b82f6, #1d4ed8);
}

.reset-btn {
  background: linear-gradient(45deg, #f59e0b, #d97706);
}

.save-btn {
  background: linear-gradient(45deg, #22c55e, #16a34a);
}

.missing-btn {
  background: linear-gradient(45deg, #8b5cf6, #7c3aed);
}

.outlier-btn {
  background: linear-gradient(45deg, #ef4444, #dc2626);
}

.filter-btn {
  background: linear-gradient(45deg, #06b6d4, #0891b2);
}

.normalize-btn {
  background: linear-gradient(45deg, #f59e0b, #d97706);
}

.op-btn:hover:not(:disabled),
.clean-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.3);
}

.stats-content {
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.stat-item {
  display: flex;
  justify-content: space-between;
  padding: 8px;
  background: rgba(255, 255, 255, 0.03);
  border-radius: 6px;
}

.stat-label {
  color: #b0b0b0;
  font-size: 14px;
}

.stat-value {
  color: #00d4ff;
  font-weight: bold;
  font-size: 14px;
}

.right-panel {
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 12px;
  padding: 20px;
  display: flex;
  flex-direction: column;
}

.preview-tabs {
  display: flex;
  gap: 10px;
  margin-bottom: 20px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.tab-btn {
  padding: 10px 20px;
  background: none;
  border: none;
  color: #b0b0b0;
  cursor: pointer;
  font-size: 14px;
  border-bottom: 2px solid transparent;
  transition: all 0.3s;
}

.tab-btn:hover:not(:disabled) {
  color: #00d4ff;
}

.tab-btn.active {
  color: #00d4ff;
  border-bottom-color: #00d4ff;
}

.tab-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.data-preview {
  flex: 1;
  overflow: auto;
  display: flex;
  flex-direction: column;
}

.table-tabs {
  display: flex;
  gap: 10px;
  margin-bottom: 15px;
  padding-bottom: 10px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.table-tab-btn {
  padding: 8px 16px;
  background: none;
  border: none;
  color: #b0b0b0;
  cursor: pointer;
  font-size: 13px;
  border-bottom: 2px solid transparent;
  transition: all 0.3s;
}

.table-tab-btn:hover:not(:disabled) {
  color: #00d4ff;
}

.table-tab-btn.active {
  color: #00d4ff;
  border-bottom-color: #00d4ff;
}

.table-tab-btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.visualization-preview {
  flex: 1;
  overflow: auto;
  width: 100%;
  height: 100%;
  min-height: 600px;
  display: flex;
  flex-direction: column;
}

.charts-container {
  padding: 10px;
  width: 100%;
  height: 100%;
  flex: 1;
  min-height: 600px;
  display: flex;
  flex-direction: column;
}

.chart-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  grid-template-rows: 1fr 1fr;
  gap: 20px;
  height: calc(100vh - 350px);
  min-height: 600px;
  max-height: 800px;
  width: 100%;
}

.chart-item {
  background: rgba(255, 255, 255, 0.03);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 8px;
  padding: 15px;
  display: flex;
  flex-direction: column;
  min-height: 300px;
  height: 100%;
}

.chart-item h4 {
  margin: 0 0 10px 0;
  font-size: 14px;
  font-weight: bold;
  color: #00d4ff;
  text-align: center;
}

.chart-wrapper {
  flex: 1;
  position: relative;
  min-height: 280px;
  width: 100%;
  height: 100%;
  display: block;
  overflow: hidden;
}

.chart-wrapper > div {
  width: 100% !important;
  height: 100% !important;
}

.dynamic-cleaning-preview {
  flex: 1;
  overflow: hidden;
  position: relative;
  background: #0c1426;
}

.dynamic-iframe-wrapper {
  position: relative;
  width: 100%;
  height: 100%;
  min-height: calc(100vh - 200px);
}

.dynamic-iframe {
  width: 100%;
  height: 100%;
  border: none;
  background: transparent;
}

.iframe-loading {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  text-align: center;
  color: #b0b0b0;
  z-index: 10;
}

.iframe-loading i {
  font-size: 48px;
  color: #00d4ff;
  margin-bottom: 20px;
  display: block;
}

.iframe-loading p {
  margin: 10px 0;
  font-size: 16px;
}

.iframe-tip {
  font-size: 12px;
  color: #7f8c8d;
  margin-top: 20px;
}

.loading-state,
.empty-state {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  height: 400px;
  color: #b0b0b0;
  font-size: 16px;
}

.loading-state i,
.empty-state i {
  font-size: 48px;
  margin-bottom: 20px;
  color: #00d4ff;
}

.table-container {
  overflow-x: auto;
}

.data-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 12px;
}

.data-table th {
  background: rgba(0, 212, 255, 0.1);
  color: #00d4ff;
  padding: 10px;
  text-align: left;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
  font-weight: bold;
  position: sticky;
  top: 0;
}

.data-table td {
  padding: 8px 10px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.05);
  color: #e0e0e0;
}

.data-table tr:hover {
  background: rgba(0, 212, 255, 0.05);
}

.message {
  position: fixed;
  top: 20px;
  right: 20px;
  padding: 15px 20px;
  border-radius: 8px;
  color: white;
  font-size: 14px;
  font-weight: bold;
  z-index: 1000;
  display: flex;
  align-items: center;
  gap: 15px;
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.3);
  animation: slideIn 0.3s ease;
}

@keyframes slideIn {
  from {
    transform: translateX(100%);
    opacity: 0;
  }
  to {
    transform: translateX(0);
    opacity: 1;
  }
}

.message.success {
  background: linear-gradient(45deg, #22c55e, #16a34a);
}

.message.error {
  background: linear-gradient(45deg, #ef4444, #dc2626);
}

.message.info {
  background: linear-gradient(45deg, #3b82f6, #1d4ed8);
}

.close-message {
  background: rgba(255, 255, 255, 0.2);
  border: none;
  color: white;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  cursor: pointer;
  font-size: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0;
}

.close-message:hover {
  background: rgba(255, 255, 255, 0.3);
}

@media (max-width: 1200px) {
  .main-content {
    grid-template-columns: 1fr;
  }
}
</style>
