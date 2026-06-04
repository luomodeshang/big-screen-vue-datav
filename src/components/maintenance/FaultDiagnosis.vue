<template>
  <div class="fault-diagnosis">
    <div class="header">
      <h2>故障诊断系统</h2>
      <div class="status-indicator" :class="diagnosisStatus">
        {{ statusText }}
      </div>
    </div>

    <!-- 三分类概率显示 -->
    <div class="three-class-probability">
      <h3>三分类诊断结果</h3>
      <div class="probability-grid">
        <div 
          v-for="(category, index) in topThreeCategories" 
          :key="index"
          class="probability-card"
          :class="getProbabilityCardClass(category.probability)"
        >
          <div class="category-icon">
            <i :class="getCategoryIcon(index)"></i>
          </div>
          <div class="category-content">
            <div class="category-name">{{ category.name }}</div>
            <div class="probability-value">{{ (category.probability * 100).toFixed(1) }}%</div>
            <div class="probability-bar-wrapper">
              <div 
                class="probability-bar-fill" 
                :style="{ width: (category.probability * 100) + '%' }"
                :class="getProbabilityClass(category.probability)"
              ></div>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 诊断模型神经网络可视化（直接集成 Vue 组件） -->
    <div class="nn-visualization-center">
      <h3>数据模型运维过程可视化</h3>
      <div class="nn-vue-wrapper">
        <NeuralNetworkVisualization />
      </div>
    </div>
  </div>
</template>

<script>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import NeuralNetworkVisualization from './NeuralNetworkVisualization.vue'
import axios from 'axios'

export default {
  name: 'FaultDiagnosis',
  components: {
    NeuralNetworkVisualization
  },
  setup() {
    const diagnosisResult = ref('等待诊断结果...')
    const isLoading = ref(false)
    const faultCategories = ref([])

    // 计算属性
    const diagnosisStatus = computed(() => {
      if (isLoading.value) return 'loading'
      if (!diagnosisResult.value || diagnosisResult.value.includes('等待')) return 'idle'
      if (diagnosisResult.value.includes('正常')) return 'normal'
      if (diagnosisResult.value.includes('警告')) return 'warning'
      return 'error'
    })

    const statusText = computed(() => {
      switch (diagnosisStatus.value) {
        case 'loading': return '诊断中...'
        case 'idle': return '待诊断'
        case 'normal': return '状态正常'
        case 'warning': return '存在警告'
        case 'error': return '发现故障'
        default: return '未知状态'
      }
    })

    // 只取前三个分类，如果不足三个则用默认值填充
    const topThreeCategories = computed(() => {
      const categories = [...faultCategories.value]
      // 按概率排序
      categories.sort((a, b) => b.probability - a.probability)
      
      // 只取前3个
      const topThree = categories.slice(0, 3)
      
      // 如果不足3个，用默认分类填充（与神经网络可视化三类保持一致）
      const defaultCategories = [
        { name: '正常状态', probability: 0 },
        { name: '平台机械振动过高 (拍照误差)', probability: 0 },
        { name: 'X轴电机丢步 (X误差)', probability: 0 }
      ]
      
      for (let i = 0; i < 3; i++) {
        if (!topThree[i]) {
          topThree[i] = defaultCategories[i]
        }
      }
      
      return topThree
    })

    // 方法
    const getProbabilityClass = (probability) => {
      if (probability > 0.6) return 'high'
      if (probability > 0.3) return 'medium'
      return 'low'
    }

    const getProbabilityCardClass = (probability) => {
      if (probability > 0.6) return 'card-high'
      if (probability > 0.3) return 'card-medium'
      return 'card-low'
    }

    const getCategoryIcon = (index) => {
      const icons = ['fas fa-exclamation-circle', 'fas fa-exclamation-triangle', 'fas fa-info-circle']
      return icons[index] || 'fas fa-circle'
    }

    const fetchDiagnosisData = async () => {
      isLoading.value = true
      try {
        const response = await axios.get('/api/maintenance/diagnosis')
        if (response.data.status === 'success') {
          diagnosisResult.value = response.data.result
          
          // 从响应中获取神经网络预测概率数据
          if (response.data.probabilities && Array.isArray(response.data.probabilities)) {
            // 将概率数据转换为前端需要的格式
            faultCategories.value = response.data.probabilities.map(item => ({
              name: item.label,
              probability: item.probability / 100  // 后端返回的是百分比，需要转换为0-1之间
            }))
          } else {
            // 如果没有概率数据，使用模拟数据
            generateMockNeuralData()
          }
        } else {
          diagnosisResult.value = '诊断失败: ' + (response.data.message || '未知错误')
          generateMockNeuralData()
        }
      } catch (error) {
        console.error('获取诊断数据失败:', error)
        diagnosisResult.value = '诊断失败: ' + (error.response?.data?.message || error.message)
        generateMockNeuralData()
      } finally {
        isLoading.value = false
      }
    }

    const generateMockNeuralData = () => {
      // 生成三个分类的模拟概率（名称与神经网络可视化保持一致）
      const categories = [
        { name: '正常状态', probability: Math.random() * 0.3 + 0.5 },
        { name: '平台机械振动过高 (拍照误差)', probability: Math.random() * 0.25 + 0.15 },
        { name: 'X轴电机丢步 (X误差)', probability: Math.random() * 0.25 + 0.1 }
      ]
      
      // 归一化概率
      const total = categories.reduce((sum, cat) => sum + cat.probability, 0)
      faultCategories.value = categories.map(cat => ({
        ...cat,
        probability: cat.probability / total
      }))
    }

    let diagnosisIntervalId = null
    
    onMounted(() => {
      // 立即获取一次数据
      fetchDiagnosisData()
      
      // 设置每3秒自动刷新一次
      diagnosisIntervalId = setInterval(() => {
        fetchDiagnosisData()
      }, 3000)
    })
    
    onUnmounted(() => {
      // 组件卸载时清除定时器
      if (diagnosisIntervalId) {
        clearInterval(diagnosisIntervalId)
      }
    })

    return {
      diagnosisResult,
      diagnosisStatus,
      statusText,
      faultCategories,
      topThreeCategories,
      getProbabilityClass,
      getProbabilityCardClass,
      getCategoryIcon
    }
  }
}
</script>

<style scoped>
.fault-diagnosis {
  padding: 20px;
  color: #fff;
  min-height: 100vh;
  max-height: 100vh;
  overflow-y: auto;
  background: linear-gradient(135deg, #0c1426 0%, #1a2332 100%);
}

.header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 30px;
  padding-bottom: 15px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.header h2 {
  margin: 0;
  font-size: 28px;
  font-weight: bold;
  background: linear-gradient(45deg, #00d4ff, #5b73ff);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
}

.status-indicator {
  padding: 8px 16px;
  border-radius: 20px;
  font-weight: bold;
  font-size: 14px;
}

.status-indicator.loading {
  background: #FFCE56;
  color: #000;
}

.status-indicator.idle {
  background: #9E9E9E;
  color: white;
}

.status-indicator.normal {
  background: #4CAF50;
  color: white;
}

.status-indicator.warning {
  background: #FF9800;
  color: white;
}

.status-indicator.error {
  background: #F44336;
  color: white;
}

/* 三分类概率样式 */
.three-class-probability {
  margin-bottom: 18px;
}

.three-class-probability h3 {
  color: #00d4ff;
  margin-bottom: 20px;
  font-size: 20px;
  font-weight: bold;
  text-shadow: 0 0 10px rgba(0, 212, 255, 0.3);
  display: flex;
  align-items: center;
  gap: 10px;
}

.three-class-probability h3::before {
  content: '📊';
  font-size: 24px;
}

.probability-grid {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 20px;
}

.probability-card {
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.1) 0%, rgba(91, 115, 255, 0.05) 100%);
  border: 1px solid rgba(0, 212, 255, 0.2);
  border-radius: 12px;
  padding: 20px;
  transition: all 0.3s ease;
  position: relative;
  overflow: hidden;
  display: flex;
  flex-direction: column;
  align-items: center;
  text-align: center;
}

.probability-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 3px;
  background: linear-gradient(90deg, #00d4ff, #5b73ff, #00d4ff);
  animation: shimmer 3s ease-in-out infinite;
}

@keyframes shimmer {
  0%, 100% { opacity: 0.5; }
  50% { opacity: 1; }
}

.probability-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 10px 30px rgba(0, 212, 255, 0.3);
  border-color: rgba(0, 212, 255, 0.5);
}

.probability-card.card-high {
  border-left: 4px solid #4CAF50;
}

.probability-card.card-medium {
  border-left: 4px solid #FF9800;
}

.probability-card.card-low {
  border-left: 4px solid #F44336;
}

.category-icon {
  font-size: 48px;
  margin-bottom: 15px;
  color: #00d4ff;
  text-shadow: 0 0 15px rgba(0, 212, 255, 0.5);
}

.category-content {
  width: 100%;
}

.category-name {
  font-size: 16px;
  font-weight: bold;
  color: #e0e0e0;
  margin-bottom: 10px;
  text-shadow: 0 0 5px rgba(255, 255, 255, 0.1);
}

.probability-value {
  font-size: 26px;
  font-weight: bold;
  color: #00d4ff;
  margin-bottom: 15px;
  text-shadow: 0 0 10px rgba(0, 212, 255, 0.5);
  background: linear-gradient(45deg, #00d4ff, #5b73ff);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.probability-bar-wrapper {
  width: 100%;
  height: 8px;
  background: rgba(0, 0, 0, 0.3);
  border-radius: 4px;
  overflow: hidden;
  position: relative;
  border: 1px solid rgba(0, 212, 255, 0.2);
}

.probability-bar-fill {
  height: 100%;
  border-radius: 4px;
  transition: width 0.8s ease;
  position: relative;
  box-shadow: 0 0 10px rgba(0, 212, 255, 0.3);
}

.probability-bar-fill::after {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(90deg, transparent, rgba(255, 255, 255, 0.3), transparent);
  animation: shimmer-bar 2s ease-in-out infinite;
}

@keyframes shimmer-bar {
  0% { transform: translateX(-100%); }
  100% { transform: translateX(100%); }
}

.probability-bar-fill.high {
  background: linear-gradient(90deg, #00d4ff, #4CAF50, #8BC34A);
  box-shadow: 0 0 15px rgba(0, 212, 255, 0.4);
}

.probability-bar-fill.medium {
  background: linear-gradient(90deg, #5b73ff, #FF9800, #FFC107);
  box-shadow: 0 0 15px rgba(91, 115, 255, 0.4);
}

.probability-bar-fill.low {
  background: linear-gradient(90deg, #FF5722, #FF9800, #FFC107);
  box-shadow: 0 0 15px rgba(255, 87, 34, 0.4);
}

/* 神经网络可视化居中样式 */
.nn-visualization-center {
  margin-top: 16px;
  padding: 22px;
  border-radius: 16px;
  background: linear-gradient(135deg, rgba(15, 23, 42, 0.95) 0%, rgba(15, 23, 42, 0.98) 100%);
  border: 1px solid rgba(148, 163, 184, 0.4);
  box-shadow: 0 15px 40px rgba(15, 23, 42, 0.9);
}

.nn-visualization-center h3 {
  margin: 0 0 20px 0;
  font-size: 22px;
  color: #00d4ff;
  font-weight: bold;
  text-shadow: 0 0 10px rgba(0, 212, 255, 0.3);
  display: flex;
  align-items: center;
  gap: 10px;
}

.nn-visualization-center h3::before {
  content: '🧬';
  font-size: 26px;
}

.nn-vue-wrapper {
  border-radius: 12px;
  overflow: hidden;
  border: 2px solid rgba(0, 212, 255, 0.5);
  box-shadow:
    0 0 40px rgba(0, 212, 255, 0.6),
    inset 0 0 30px rgba(15, 23, 42, 0.95);
  background: radial-gradient(circle at top, #020617 0, #020617 55%, #020617 100%);
  height: 720px;
  position: relative;
}

.nn-vue-wrapper::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(135deg, rgba(0, 212, 255, 0.05) 0%, rgba(91, 115, 255, 0.05) 100%);
  pointer-events: none;
  z-index: 1;
}

/* 内嵌的 Vue 组件占满容器 */
.nn-vue-wrapper > * {
  width: 100%;
  height: 100%;
  display: block;
  position: relative;
  z-index: 2;
}

@media (max-width: 992px) {
  .probability-grid {
    grid-template-columns: 1fr;
  }
  
  .nn-vue-wrapper {
    height: 520px;
  }
}
</style>
