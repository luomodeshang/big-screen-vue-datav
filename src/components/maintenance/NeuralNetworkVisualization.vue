<template>
  <div class="nn-container">
    <header class="nn-header">
      <div class="nn-header-title">
        <h1>诊断模型 · 神经网络结构可视化</h1>
        <span>展示 42 维特征经过多层神经网络推理的过程，用于辅助故障诊断理解</span>
      </div>
      <div class="nn-header-meta">
        <span class="tag">Neural Network · 42 → 32 → 16 → 8 → 3</span>
        <span class="timestamp" id="timestamp">--</span>
      </div>
    </header>

    <main class="nn-main">
      <section class="network-panel">
        <div class="panel-header">
          <h2>网络结构拓扑</h2>
          <span class="panel-sub">每 2 秒刷新一次，深色路径表示当前预测主通路</span>
        </div>
        <div class="network-canvas-wrapper">
          <canvas id="networkCanvas"></canvas>
        </div>
      </section>

      <aside class="side-panel">
        <div class="panel-header">
          <h2>输入特征与输出结果</h2>
          <span class="panel-sub">左侧为 42 维输入，右侧为 3 类预测结果</span>
        </div>

        <div>
          <div class="side-label">输入特征 (42 维)</div>
          <div id="featureGrid" class="feature-grid"></div>
        </div>

        <div class="output-section">
          <div class="side-label">预测结果 (3 分类)</div>
          <div id="outputResults" class="output-results"></div>

          <div class="prediction-info">
            <div class="predicted-class">
              <span class="label">预测类别</span>
              <span class="value" id="predictedClass">--</span>
            </div>
            <div class="confidence">
              <span class="label">置信度</span>
              <span class="value" id="confidence">--</span>
            </div>
          </div>
        </div>

        <div class="footer">
          <div class="status">
            <span class="status-dot"></span>
            <span id="statusText">已连接诊断模型可视化服务</span>
          </div>
          <span class="refresh-note">自动刷新周期：2 秒</span>
        </div>
      </aside>
    </main>
  </div>
</template>

<script>
import { onMounted, onUnmounted } from 'vue'

class NeuralNetworkVisualizer {
  constructor() {
    this.canvas = document.getElementById('networkCanvas')
    this.ctx = this.canvas.getContext('2d')
    this.layerSizes = [42, 32, 16, 8, 3]
    this.layerPositions = []
    this.nodeRadius = 5
    this.layerSpacing = 140
    this.nodeSpacing = 18
    this.currentActivations = null
    this.currentWeights = null
    this.highlightedPath = null

    this.featureColors = []
    this.resizeHandler = null
    this.intervalId = null

    this.generateColors()
    this.setupCanvas()
    this.initializeNetwork()
    this.startAutoRefresh()
  }

  setupCanvas() {
    const container = this.canvas.parentElement
    const resize = () => {
      const rect = container.getBoundingClientRect()
      this.canvas.width = rect.width || container.clientWidth || 800
      this.canvas.height = rect.height || container.clientHeight || 400
      this.initializeNetwork()
      this.draw()
    }
    resize()
    this.resizeHandler = resize
    window.addEventListener('resize', this.resizeHandler)
  }

  generateColors() {
    const baseHues = [200, 210, 220, 230, 240, 250]
    const saturations = [35, 40, 45]
    const lightnesses = [55, 60, 65]
    for (let i = 0; i < 42; i++) {
      const hue = baseHues[i % baseHues.length] + Math.floor(i / baseHues.length) * 4
      const s = saturations[i % saturations.length]
      const l = lightnesses[i % lightnesses.length]
      this.featureColors.push(`hsl(${hue}, ${s}%, ${l}%)`)
    }
  }

  initializeNetwork() {
    this.layerPositions = []
    const startX = 70
    const centerY = this.canvas.height / 2
    const baseSpacing = this.nodeSpacing

    this.layerSizes.forEach((size, layerIdx) => {
      const x = startX + layerIdx * this.layerSpacing
      const spacing = Math.min(baseSpacing, this.canvas.height / (size + 1))
      const totalHeight = (size - 1) * spacing
      const startY = centerY - totalHeight / 2
      const positions = []
      for (let i = 0; i < size; i++) {
        positions.push({ x, y: startY + i * spacing })
      }
      this.layerPositions.push(positions)
    })
  }

  async fetchData() {
    const statusEl = document.getElementById('statusText')
    if (!statusEl) return
    try {
      statusEl.textContent = '正在拉取特征与预测结果...'
      const dataResp = await fetch('/api/maintenance/nn/data')
      const data = await dataResp.json()

      this.updateFeatureDisplay(data.features || [])
      this.updateTimestamp(data.timestamp || '--')

      const predResp = await fetch('/api/maintenance/nn/predict', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ features: data.features || [] })
      })
      const pred = await predResp.json()
      this.currentActivations = pred.activations || null
      this.currentWeights = pred.weights || null
      this.updateOutputDisplay(pred)
      this.draw()
      statusEl.textContent = '已连接诊断模型可视化服务'
    } catch (e) {
      console.error(e)
      statusEl.textContent = '获取数据失败，请检查后端服务'
    }
  }

  updateFeatureDisplay(features) {
    const grid = document.getElementById('featureGrid')
    if (!grid) return
    grid.innerHTML = ''
    ;(features || []).forEach((v, idx) => {
      const pixel = document.createElement('div')
      pixel.className = 'feature-pixel'
      pixel.style.backgroundColor = this.featureColors[idx % this.featureColors.length]
      const val = typeof v === 'number' ? v : 0
      const op = Math.max(0.25, Math.min(1, Math.abs(val)))
      pixel.style.opacity = op.toFixed(2)
      pixel.dataset.idx = idx
      pixel.title = `特征 ${idx} = ${val.toFixed(3)}`
      grid.appendChild(pixel)
    })
  }

  updateTimestamp(ts) {
    const el = document.getElementById('timestamp')
    if (el) el.textContent = ts
  }

  updateOutputDisplay(pred) {
    const resultsDiv = document.getElementById('outputResults')
    if (!resultsDiv) return
    resultsDiv.innerHTML = ''
    // 使用与诊断系统一致的三类名称
    const classNames = ['正常状态', '平台机械振动过高 (拍照误差)', 'X轴电机丢步 (X误差)']
    const probs = Array.isArray(pred.probabilities) ? pred.probabilities : []
    const predictedIdx = typeof pred.predicted_class === 'number' ? pred.predicted_class : 0

    probs.forEach((p, idx) => {
      const prob = typeof p === 'number' ? p : 0
      const wrapper = document.createElement('div')
      wrapper.className = 'output-class' + (idx === predictedIdx ? ' active' : '')
      wrapper.innerHTML = `
        <div class="output-class-header">
          <span>${classNames[idx] || '类别 ' + idx}</span>
          <span>${(prob * 100).toFixed(2)}%</span>
        </div>
        <div class="output-class-probability">
          <div class="output-class-probability-bar" style="width:${(prob * 100).toFixed(1)}%"></div>
        </div>
      `
      resultsDiv.appendChild(wrapper)
    })

    const pc = document.getElementById('predictedClass')
    const cf = document.getElementById('confidence')
    if (pc) {
      pc.textContent = classNames[predictedIdx] || `类别 ${predictedIdx}`
    }
    if (cf) {
      const conf = typeof pred.confidence === 'number' ? pred.confidence : (probs[predictedIdx] || 0)
      cf.textContent = `${(conf * 100).toFixed(2)}%`
    }
  }

  calculateHighlightPath() {
    this.highlightedPath = []
    if (!this.currentActivations || !this.currentWeights) return
    const output = this.currentActivations[this.currentActivations.length - 1] || []
    if (!output.length) return
    let idx = 0
    let max = -Infinity
    output.forEach((v, i) => {
      if (v > max) {
        max = v
        idx = i
      }
    })
    const path = [{ layer: this.layerSizes.length - 1, node: idx }]
    let currentIdx = idx
    for (let layer = this.layerSizes.length - 2; layer >= 0; layer--) {
      const weights = this.currentWeights[layer] || []
      const activations = this.currentActivations[layer] || []
      let best = 0
      let bestScore = -Infinity
      activations.forEach((a, i) => {
        const wRow = weights[currentIdx] || []
        const w = wRow[i] || 0
        const score = Math.abs(w) * Math.abs(a)
        if (score > bestScore) {
          bestScore = score
          best = i
        }
      })
      path.unshift({ layer, node: best })
      currentIdx = best
    }
    this.highlightedPath = path
  }

  isConnectionHighlighted(layerIdx, fromIdx, toIdx) {
    if (!this.highlightedPath || this.highlightedPath.length < 2) return false
    for (let i = 0; i < this.highlightedPath.length - 1; i++) {
      const cur = this.highlightedPath[i]
      const nxt = this.highlightedPath[i + 1]
      if (cur.layer === layerIdx && cur.node === fromIdx && nxt.layer === layerIdx + 1 && nxt.node === toIdx) {
        return true
      }
    }
    return false
  }

  drawConnections() {
    const ctx = this.ctx
    for (let l = 0; l < this.layerPositions.length - 1; l++) {
      const fromLayer = this.layerPositions[l]
      const toLayer = this.layerPositions[l + 1]
      const weights = this.currentWeights[l] || []
      const fromActs = this.currentActivations[l] || []
      const toActs = this.currentActivations[l + 1] || []
      fromLayer.forEach((fromNode, fi) => {
        toLayer.forEach((toNode, ti) => {
          const wRow = weights[ti] || []
          const w = wRow[fi] || 0
          const a = fromActs[fi] || 0
          const b = toActs[ti] || 0
          const strength = Math.abs(w) * Math.max(a, 0) * Math.max(b, 0)
          const highlighted = this.isConnectionHighlighted(l, fi, ti)
          let opacity = highlighted ? 0.95 : Math.min(0.25, strength * 1.5)
          opacity = Math.max(0.04, opacity)
          ctx.strokeStyle = highlighted
            ? `rgba(191, 219, 254, ${opacity})`
            : (w >= 0 ? `rgba(59, 130, 246, ${opacity})` : `rgba(148, 163, 184, ${opacity})`)
          ctx.lineWidth = highlighted ? 2.2 : Math.max(0.4, strength * 1.5)
          ctx.beginPath()
          ctx.moveTo(fromNode.x, fromNode.y)
          ctx.lineTo(toNode.x, toNode.y)
          ctx.stroke()
        })
      })
    }
  }

  drawNodes() {
    const ctx = this.ctx
    this.layerPositions.forEach((layer, idx) => {
      const acts = this.currentActivations[idx] || []
      layer.forEach((node, ni) => {
        const a = acts[ni] || 0
        const radius = this.nodeRadius + Math.min(2, Math.max(0, a) * 3)
        const alpha = 0.4 + Math.min(0.6, Math.max(0, a))
        ctx.beginPath()
        ctx.arc(node.x, node.y, radius, 0, Math.PI * 2)
        const isInput = idx === 0
        const isOutput = idx === this.layerPositions.length - 1
        let color = 'rgba(148, 163, 184, ' + alpha + ')'
        if (isInput) color = 'rgba(56, 189, 248, ' + alpha + ')'
        else if (isOutput) color = 'rgba(52, 211, 153, ' + alpha + ')'
        ctx.fillStyle = color
        ctx.fill()
        ctx.strokeStyle = 'rgba(15, 23, 42, 0.9)'
        ctx.lineWidth = 0.6
        ctx.stroke()
      })
    })
  }

  draw() {
    const ctx = this.ctx
    ctx.clearRect(0, 0, this.canvas.width, this.canvas.height)
    if (!this.currentActivations || !this.currentWeights) return
    this.calculateHighlightPath()
    this.drawConnections()
    this.drawNodes()
  }

  startAutoRefresh() {
    this.fetchData()
    this.intervalId = setInterval(() => this.fetchData(), 2000)
  }

  destroy() {
    if (this.resizeHandler) {
      window.removeEventListener('resize', this.resizeHandler)
      this.resizeHandler = null
    }
    if (this.intervalId) {
      clearInterval(this.intervalId)
      this.intervalId = null
    }
  }
}

export default {
  name: 'NeuralNetworkVisualization',
  setup() {
    let visualizer = null

    onMounted(() => {
      visualizer = new NeuralNetworkVisualizer()
    })

    onUnmounted(() => {
      if (visualizer) {
        visualizer.destroy()
        visualizer = null
      }
    })
  }
}
</script>

<style scoped>
.nn-container {
  display: flex;
  flex-direction: column;
  height: 100%;
  min-height: 520px;
  padding: 12px 16px;
  background: radial-gradient(circle at top left, #1f2937 0, #020617 55%);
  color: #e8edf5;
}

.nn-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-bottom: 8px;
  border-bottom: 1px solid rgba(148, 163, 184, 0.25);
  margin-bottom: 10px;
}

.nn-header-title {
  display: flex;
  flex-direction: column;
}

.nn-header-title h1 {
  font-size: 18px;
  letter-spacing: 0.08em;
  text-transform: uppercase;
  color: #e5e7eb;
}

.nn-header-title span {
  font-size: 12px;
  color: #9ca3af;
  margin-top: 4px;
}

.nn-header-meta {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 12px;
  color: #9ca3af;
}

.tag {
  padding: 2px 8px;
  border-radius: 999px;
  background: rgba(56, 189, 248, 0.12);
  border: 1px solid rgba(56, 189, 248, 0.6);
  color: #7dd3fc;
  font-size: 11px;
}

.timestamp {
  font-variant-numeric: tabular-nums;
}

.nn-main {
  display: grid;
  grid-template-columns: 2fr 1fr;
  gap: 12px;
  flex: 1;
  min-height: 0;
}

.network-panel,
.side-panel {
  background: radial-gradient(circle at top, rgba(15, 23, 42, 0.9) 0, rgba(15, 23, 42, 0.9) 40%, rgba(15, 23, 42, 0.98) 100%);
  border-radius: 10px;
  border: 1px solid rgba(148, 163, 184, 0.35);
  box-shadow: 0 18px 45px rgba(15, 23, 42, 0.8);
  padding: 10px 12px;
  display: flex;
  flex-direction: column;
  min-height: 0;
}

.panel-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 8px;
}

.panel-header h2 {
  font-size: 14px;
  font-weight: 600;
  color: #e5e7eb;
  display: flex;
  align-items: center;
  gap: 6px;
}

.panel-sub {
  font-size: 11px;
  color: #9ca3af;
}

.network-canvas-wrapper {
  flex: 1;
  min-height: 0;
  border-radius: 8px;
  background: radial-gradient(circle at center, #020617 0, #020617 60%, #020617 100%);
  border: 1px solid rgba(30, 64, 175, 0.6);
  box-shadow:
    0 0 35px rgba(59, 130, 246, 0.12),
    inset 0 0 32px rgba(15, 23, 42, 0.9);
  position: relative;
  overflow: hidden;
}

#networkCanvas {
  width: 100%;
  height: 100%;
  display: block;
}

.side-label {
  font-size: 11px;
  color: #9ca3af;
  margin-bottom: 4px;
}

.feature-grid {
  display: grid;
  grid-template-columns: repeat(7, minmax(0, 1fr));
  gap: 4px;
  margin-top: 6px;
}

.feature-pixel {
  position: relative;
  width: 100%;
  padding-bottom: 100%;
  border-radius: 4px;
  background: #1f2937;
  box-shadow: 0 0 0 1px rgba(15, 23, 42, 0.6), 0 0 16px rgba(15, 23, 42, 0.8);
}

.feature-pixel::after {
  content: attr(data-idx);
  position: absolute;
  bottom: 2px;
  right: 3px;
  font-size: 9px;
  color: rgba(15, 23, 42, 0.85);
  text-shadow: 0 0 3px rgba(248, 250, 252, 0.85);
}

.output-section {
  margin-top: 8px;
}

.output-results {
  display: flex;
  flex-direction: column;
  gap: 6px;
  margin-top: 6px;
}

.output-class {
  background: rgba(15, 23, 42, 0.9);
  border-radius: 6px;
  padding: 6px 7px;
  border: 1px solid rgba(148, 163, 184, 0.3);
  transition: border-color 0.2s ease, box-shadow 0.2s ease, transform 0.15s ease;
}

.output-class.active {
  border-color: rgba(59, 130, 246, 0.9);
  box-shadow:
    0 0 25px rgba(59, 130, 246, 0.4),
    0 0 0 1px rgba(15, 23, 42, 0.9);
  transform: translateY(-1px);
}

.output-class-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 11px;
  margin-bottom: 4px;
}

.output-class-header span:first-child {
  color: #e5e7eb;
  font-weight: 500;
}

.output-class-header span:last-child {
  color: #60a5fa;
  font-variant-numeric: tabular-nums;
}

.output-class-probability {
  height: 6px;
  border-radius: 999px;
  background: rgba(15, 23, 42, 0.9);
  overflow: hidden;
}

.output-class-probability-bar {
  height: 100%;
  border-radius: 999px;
  background: linear-gradient(90deg, #0ea5e9, #60a5fa, #22c55e);
  box-shadow: 0 0 18px rgba(34, 197, 94, 0.45);
  transition: width 0.4s ease-out;
}

.prediction-info {
  display: grid;
  grid-template-columns: 1.2fr 1fr;
  gap: 6px;
  margin-top: 8px;
  font-size: 11px;
}

.predicted-class,
.confidence {
  padding: 6px 7px;
  border-radius: 6px;
  border: 1px solid rgba(148, 163, 184, 0.3);
  background: radial-gradient(circle at top left, rgba(30, 64, 175, 0.2) 0, rgba(15, 23, 42, 0.95) 55%);
}

.predicted-class .label,
.confidence .label {
  color: #9ca3af;
}

.predicted-class .value,
.confidence .value {
  display: block;
  margin-top: 3px;
  color: #e5e7eb;
  font-weight: 600;
  font-variant-numeric: tabular-nums;
}

.confidence .value {
  color: #4ade80;
}

.footer {
  margin-top: 6px;
  font-size: 10px;
  color: #6b7280;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.status {
  display: inline-flex;
  align-items: center;
}

.status-dot {
  width: 7px;
  height: 7px;
  border-radius: 999px;
  background: #22c55e;
  box-shadow: 0 0 10px rgba(34, 197, 94, 0.85);
  margin-right: 5px;
}

.refresh-note {
  opacity: 0.85;
}

@media (max-width: 900px) {
  .nn-main {
    grid-template-columns: 1fr;
  }
}
</style>


