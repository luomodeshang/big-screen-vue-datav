<template>
  <div class="prediction-warning">
    <div class="header">
      <h2>预测预警系统</h2>
      <div class="status-indicator" :class="overallStatus">
        {{ statusText }}
      </div>
    </div>

    <!-- 实时监控面板 -->
    <div class="monitoring-panel">
      <div class="panel-grid">
        <!-- 振动监控 -->
        <div class="monitor-card">
          <div class="card-header">
            <h3>振动监控</h3>
            <div class="alert-badge" v-if="vibrationAlert">⚠️</div>
          </div>
          <div class="chart-container">
            <div class="chart-row">
              <div class="chart-item">
                <h4>X轴振动</h4>
                <div class="value-display" :class="getVibrationClass('x')">
                  {{ realtimeData.vibration_X?.toFixed(3) || '0.000' }}
                </div>
                <div class="threshold">阈值: {{ VIBRATION_THRESHOLD.toFixed(1) }}</div>
              </div>
              <div class="chart-item">
                <h4>Z轴振动</h4>
                <div class="value-display" :class="getVibrationClass('z')">
                  {{ realtimeData.vibration_Z?.toFixed(3) || '0.000' }}
                </div>
                <div class="threshold">阈值: {{ VIBRATION_THRESHOLD.toFixed(1) }}</div>
              </div>
            </div>
          </div>
        </div>

        <!-- 噪声监控 -->
        <div class="monitor-card">
          <div class="card-header">
            <h3>噪声监控</h3>
            <div class="alert-badge" v-if="noiseAlert">⚠️</div>
          </div>
          <div class="chart-container">
            <div class="noise-display">
              <div class="noise-value" :class="getNoiseClass()">
                {{ realtimeData.noise_X || 0 }} dB
              </div>
              <div class="noise-threshold">阈值: {{ NOISE_THRESHOLD }} dB</div>
              <div class="noise-bar">
                <div class="noise-fill" :style="{ width: getNoisePercentage() + '%' }"></div>
              </div>
            </div>
          </div>
        </div>

        <!-- 预测结果 -->
        <div class="monitor-card">
          <div class="card-header">
            <h3>预测结果</h3>
            <div class="alert-badge" v-if="predictionAlert">⚠️</div>
          </div>
          <div class="prediction-content">
            <div class="prediction-item">
              <span class="label">X轴预测误差:</span>
              <span class="value" :class="getPredictionClass('x')">
                {{ predictionData.pred_x?.toFixed(2) || '0.00' }} mm
              </span>
            </div>
            <div class="prediction-item">
              <span class="label">Y轴预测误差:</span>
              <span class="value" :class="getPredictionClass('y')">
                {{ predictionData.pred_y?.toFixed(2) || '0.00' }} mm
              </span>
            </div>
            <div class="prediction-item">
              <span class="label">良率预测:</span>
              <span class="value" :class="getYieldClass()">
                {{ predictionData.yield_rate?.toFixed(1) || '0.0' }}%
              </span>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 预警历史 -->
    <div class="alert-history">
      <h3>预警历史</h3>
      <div class="history-list">
        <div 
          v-for="alert in alertHistory" 
          :key="alert.id"
          class="history-item"
          :class="alert.level"
        >
          <div class="alert-icon">
            <i :class="alert.icon"></i>
          </div>
          <div class="alert-content">
            <div class="alert-title">{{ alert.title }}</div>
            <div class="alert-message">{{ alert.message }}</div>
            <div class="alert-time">{{ alert.time }}</div>
          </div>
          <div class="alert-status" :class="alert.status">
            {{ alert.statusText }}
          </div>
        </div>
      </div>
    </div>

    <!-- 预警弹窗 -->
    <div v-if="showAlertModal" class="alert-modal-overlay" @click="closeAlertModal">
      <div class="alert-modal" @click.stop>
        <div class="modal-header">
          <h3>🚨 设备预警</h3>
          <button class="close-btn" @click="closeAlertModal">×</button>
        </div>
        <div class="modal-content">
          <div class="alert-details">
            <div class="alert-icon-large" :class="currentAlert.level">
              <i :class="currentAlert.icon"></i>
            </div>
            <div class="alert-info">
              <h4>{{ currentAlert.title }}</h4>
              <p>{{ currentAlert.message }}</p>
              <div class="alert-values">
                <div v-if="currentAlert.type === 'vibration'">
                  <span>X轴振动: {{ realtimeData.vibration_X?.toFixed(3) }}</span>
                  <span>Z轴振动: {{ realtimeData.vibration_Z?.toFixed(3) }}</span>
                </div>
                <div v-if="currentAlert.type === 'noise'">
                  <span>噪声值: {{ realtimeData.noise_X }} dB</span>
                </div>
                <div v-if="currentAlert.type === 'prediction'">
                  <span>预测误差: {{ predictionData.pred_x?.toFixed(2) }}mm</span>
                  <span>良率: {{ predictionData.yield_rate?.toFixed(1) }}%</span>
                </div>
              </div>
            </div>
          </div>
        </div>
        <div class="modal-actions">
          <button class="btn-primary" @click="handleAlert">立即处理</button>
          <button class="btn-secondary" @click="closeAlertModal">稍后处理</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import axios from 'axios'

export default {
  name: 'PredictionWarning',
  setup() {
    const VIBRATION_THRESHOLD = 16
    const NOISE_THRESHOLD = 90
    const realtimeData = ref({})
    const predictionData = ref({})
    const alertHistory = ref([])
    const showAlertModal = ref(false)
    const currentAlert = ref({})
    const timing = ref(null)
    const predictionTimer = ref(null)

    // 计算属性
    const vibrationAlert = computed(() => {
      return (realtimeData.value.vibration_X > VIBRATION_THRESHOLD) ||
             (realtimeData.value.vibration_Z > VIBRATION_THRESHOLD)
    })

    const noiseAlert = computed(() => {
      return realtimeData.value.noise_X > NOISE_THRESHOLD
    })

    const predictionAlert = computed(() => {
      return (Math.abs(predictionData.value.pred_x) > 50) || 
             (Math.abs(predictionData.value.pred_y) > 50) || 
             (predictionData.value.yield_rate < 90)
    })

    const overallStatus = computed(() => {
      if (vibrationAlert.value || noiseAlert.value || predictionAlert.value) {
        return 'warning'
      }
      return 'normal'
    })

    const statusText = computed(() => {
      return overallStatus.value === 'warning' ? '存在预警' : '运行正常'
    })

    // 方法
    const getVibrationClass = (axis) => {
      const value = axis === 'x' ? realtimeData.value.vibration_X : realtimeData.value.vibration_Z
      const threshold = VIBRATION_THRESHOLD
      return value > threshold ? 'danger' : value > threshold * 0.8 ? 'warning' : 'normal'
    }

    const getNoiseClass = () => {
      const value = realtimeData.value.noise_X || 0
      return value > NOISE_THRESHOLD ? 'danger' : value > NOISE_THRESHOLD * 0.8 ? 'warning' : 'normal'
    }

    const getNoisePercentage = () => {
      const value = realtimeData.value.noise_X || 0
      return Math.min((value / NOISE_THRESHOLD) * 100, 100)
    }

    const getPredictionClass = (axis) => {
      const value = axis === 'x' ? predictionData.value.pred_x : predictionData.value.pred_y
      return Math.abs(value) > 50 ? 'danger' : Math.abs(value) > 30 ? 'warning' : 'normal'
    }

    const getYieldClass = () => {
      const value = predictionData.value.yield_rate || 0
      return value < 90 ? 'danger' : value < 95 ? 'warning' : 'normal'
    }

    const fetchAlertHistory = async () => {
      try {
        const response = await axios.get('/api/maintenance/prediction/alerts')
        if (response.data.status === 'success') {
          alertHistory.value = response.data.data || []
        }
      } catch (error) {
        console.error('获取预警历史失败:', error)
      }
    }

    const fetchRealtimeData = async () => {
      try {
        const response = await axios.get('/api/maintenance/realtime', {
          params: { interval_seconds: 1 }
        })
        if (response.data.status === 'success') {
          realtimeData.value = response.data.data
          checkAlerts()
          fetchAlertHistory()
        }
      } catch (error) {
        console.error('获取实时数据失败:', error)
      }
    }

    const fetchPredictionData = async () => {
      try {
        const response = await axios.post('/api/maintenance/predict', {
          start_time: new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString(),
          end_time: new Date().toISOString()
        })
        if (response.data.status === 'success') {
          const data = response.data.data
          predictionData.value = {
            pred_x: data.predictions[0]?.pred_x || 0,
            pred_y: data.predictions[0]?.pred_y || 0,
            yield_rate: data.yield_stats?.yield_rate || 0
          }
          checkPredictionAlerts(data.warnings || [])
          fetchAlertHistory()
        }
      } catch (error) {
        console.error('获取预测数据失败:', error)
      }
    }

    const checkAlerts = () => {
      const alerts = []
      
      if (vibrationAlert.value) {
        alerts.push({
          type: 'vibration',
          level: 'warning',
          icon: 'fas fa-exclamation-triangle',
          title: '振动预警',
          message: '设备振动值超出正常范围，请检查设备状态'
        })
      }

      if (noiseAlert.value) {
        alerts.push({
          type: 'noise',
          level: 'warning',
          icon: 'fas fa-volume-up',
          title: '噪声预警',
          message: '环境噪声超出安全阈值，请检查设备运行环境'
        })
      }

      if (alerts.length > 0) {
        showAlert(alerts[0])
      }
    }

    const checkPredictionAlerts = (warnings) => {
      if (warnings.length > 0) {
        showAlert({
          type: 'prediction',
          level: 'warning',
          icon: 'fas fa-chart-line',
          title: '预测预警',
          message: warnings[0]
        })
      }
    }

    const showAlert = (alert) => {
      currentAlert.value = alert
      showAlertModal.value = true
    }

    const closeAlertModal = () => {
      showAlertModal.value = false
      currentAlert.value = {}
    }

    const handleAlert = () => {
      closeAlertModal()
    }

    // 生命周期
    onMounted(() => {
      fetchRealtimeData()
      fetchPredictionData()
      fetchAlertHistory()
      
      timing.value = setInterval(() => {
        fetchRealtimeData()
      }, 3000)
      
      predictionTimer.value = setInterval(fetchPredictionData, 60000)
    })

    onUnmounted(() => {
      if (timing.value) {
        clearInterval(timing.value)
      }
      if (predictionTimer.value) {
        clearInterval(predictionTimer.value)
      }
    })

    return {
      VIBRATION_THRESHOLD,
      NOISE_THRESHOLD,
      realtimeData,
      predictionData,
      alertHistory,
      showAlertModal,
      currentAlert,
      vibrationAlert,
      noiseAlert,
      predictionAlert,
      overallStatus,
      statusText,
      getVibrationClass,
      getNoiseClass,
      getNoisePercentage,
      getPredictionClass,
      getYieldClass,
      fetchAlertHistory,
      closeAlertModal,
      handleAlert
    }
  }
}
</script>

<style scoped>
.prediction-warning {
  padding: 20px;
  color: #fff;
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
  font-size: 24px;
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

.status-indicator.normal {
  background: linear-gradient(45deg, #4CAF50, #45a049);
  color: white;
}

.status-indicator.warning {
  background: linear-gradient(45deg, #FF9800, #f57c00);
  color: white;
}

.monitoring-panel {
  margin-bottom: 30px;
}

.panel-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 20px;
}

.monitor-card {
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 12px;
  padding: 20px;
  position: relative;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.card-header h3 {
  margin: 0;
  font-size: 18px;
  font-weight: bold;
}

.alert-badge {
  font-size: 20px;
  animation: pulse 1s infinite;
}

@keyframes pulse {
  0% { opacity: 1; }
  50% { opacity: 0.5; }
  100% { opacity: 1; }
}

.chart-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 15px;
}

.chart-item {
  text-align: center;
}

.chart-item h4 {
  margin: 0 0 10px 0;
  font-size: 14px;
  color: #b0b0b0;
}

.value-display {
  font-size: 24px;
  font-weight: bold;
  margin-bottom: 5px;
}

.value-display.normal {
  color: #4CAF50;
}

.value-display.warning {
  color: #FF9800;
}

.value-display.danger {
  color: #F44336;
}

.threshold {
  font-size: 12px;
  color: #666;
}

.noise-display {
  text-align: center;
}

.noise-value {
  font-size: 32px;
  font-weight: bold;
  margin-bottom: 10px;
}

.noise-value.normal {
  color: #4CAF50;
}

.noise-value.warning {
  color: #FF9800;
}

.noise-value.danger {
  color: #F44336;
}

.noise-threshold {
  font-size: 14px;
  color: #b0b0b0;
  margin-bottom: 15px;
}

.noise-bar {
  width: 100%;
  height: 8px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 4px;
  overflow: hidden;
}

.noise-fill {
  height: 100%;
  background: linear-gradient(90deg, #4CAF50, #FF9800, #F44336);
  transition: width 0.3s ease;
}

.prediction-content {
  display: flex;
  flex-direction: column;
  gap: 15px;
}

.prediction-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 6px;
}

.prediction-item .label {
  font-size: 14px;
  color: #b0b0b0;
}

.prediction-item .value {
  font-weight: bold;
  font-size: 16px;
}

.prediction-item .value.normal {
  color: #4CAF50;
}

.prediction-item .value.warning {
  color: #FF9800;
}

.prediction-item .value.danger {
  color: #F44336;
}

.alert-history {
  background: rgba(255, 255, 255, 0.03);
  border-radius: 12px;
  padding: 20px;
}

.alert-history h3 {
  margin: 0 0 20px 0;
  font-size: 18px;
  font-weight: bold;
}

.history-list {
  max-height: 400px;
  overflow-y: auto;
}

.history-item {
  display: flex;
  align-items: center;
  gap: 15px;
  padding: 15px;
  margin-bottom: 10px;
  background: rgba(255, 255, 255, 0.05);
  border-radius: 8px;
  border-left: 4px solid transparent;
}

.history-item.warning {
  border-left-color: #FF9800;
}

.history-item.error {
  border-left-color: #F44336;
}

.alert-icon {
  font-size: 20px;
  color: #00d4ff;
}

.alert-content {
  flex: 1;
}

.alert-title {
  font-weight: bold;
  margin-bottom: 5px;
}

.alert-message {
  color: #b0b0b0;
  font-size: 14px;
  margin-bottom: 5px;
}

.alert-time {
  font-size: 12px;
  color: #666;
}

.alert-status {
  padding: 4px 12px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: bold;
}

.alert-status.pending {
  background: #FF9800;
  color: white;
}

.alert-status.handled {
  background: #4CAF50;
  color: white;
}

.alert-modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: rgba(0, 0, 0, 0.8);
  display: flex;
  justify-content: center;
  align-items: center;
  z-index: 1000;
}

.alert-modal {
  background: linear-gradient(135deg, #1a2332 0%, #0c1426 100%);
  border-radius: 12px;
  padding: 30px;
  max-width: 500px;
  width: 90%;
  border: 1px solid rgba(255, 255, 255, 0.1);
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.5);
}

.modal-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding-bottom: 15px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.1);
}

.modal-header h3 {
  margin: 0;
  color: #ff6b6b;
  font-size: 20px;
}

.close-btn {
  background: none;
  border: none;
  color: #b0b0b0;
  font-size: 24px;
  cursor: pointer;
  padding: 0;
  width: 30px;
  height: 30px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.close-btn:hover {
  color: #fff;
}

.alert-details {
  display: flex;
  align-items: flex-start;
  gap: 20px;
  margin-bottom: 20px;
}

.alert-icon-large {
  font-size: 48px;
  margin-top: 10px;
}

.alert-icon-large.warning {
  color: #ff9800;
}

.alert-info h4 {
  margin: 0 0 10px 0;
  font-size: 18px;
}

.alert-info p {
  margin: 0 0 15px 0;
  color: #b0b0b0;
  line-height: 1.5;
}

.alert-values {
  display: flex;
  flex-direction: column;
  gap: 5px;
}

.alert-values span {
  font-size: 14px;
  color: #00d4ff;
  font-weight: bold;
}

.modal-actions {
  display: flex;
  gap: 10px;
  justify-content: flex-end;
}

.btn-primary, .btn-secondary {
  padding: 10px 20px;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 14px;
  font-weight: bold;
  transition: all 0.3s ease;
}

.btn-primary {
  background: linear-gradient(45deg, #ff6b6b, #ee5a24);
  color: white;
}

.btn-primary:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 15px rgba(255, 107, 107, 0.4);
}

.btn-secondary {
  background: rgba(255, 255, 255, 0.1);
  color: #b0b0b0;
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.btn-secondary:hover {
  background: rgba(255, 255, 255, 0.2);
  color: #fff;
}

@media (max-width: 768px) {
  .panel-grid {
    grid-template-columns: 1fr;
  }
  
  .chart-row {
    grid-template-columns: 1fr;
  }
  
  .alert-details {
    flex-direction: column;
    text-align: center;
  }
}
</style>
