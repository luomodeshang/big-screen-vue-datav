<template>
  <div id="centerRight1">
    <div class="bg-color-black">
      <div class="d-flex pt-2 pl-2">
        <span>
          <icon name="chart-line" class="text-icon"></icon>
        </span>
        <div class="d-flex">
          <span class="fs-xl text mx-2">设备效率排行榜</span>
        </div>
      </div>
      <div class="d-flex jc-center body-box">
        <dv-scroll-board class="dv-scr-board" :config="config" />
      </div>
    </div>
  </div>
</template>

<script>
export default {
  data() {
    return {
      config: {
        header: ['设备编号', '生产线', '效率'],
        data: [
          ['设备001', 'A线', "<span  class='colorGrass'>↑95%</span>"],
          ['设备002', 'B线', "<span  class='colorRed'>↓78%</span>"],
          ['设备003', 'C线', "<span  class='colorGrass'>↑98%</span>"],
          ['设备004', 'A线', "<span  class='colorGrass'>↑92%</span>"],
          ['设备005', 'D线', "<span  class='colorGrass'>↑89%</span>"],
          ['设备006', 'B线', "<span  class='colorGrass'>↑85%</span>"],
          ['设备007', 'C线', "<span  class='colorGrass'>↑91%</span>"],
          ['设备008', 'D线', "<span  class='colorRed'>↓82%</span>"],
          ['设备009', 'A线', "<span  class='colorRed'>↓76%</span>"],
          ['设备010', 'B线', "<span  class='colorGrass'>↑88%</span>"]
        ],
        rowNum: 7, //表格行数
        headerHeight: 35,
        headerBGC: '#0f1325', //表头
        oddRowBGC: '#0f1325', //奇数行
        evenRowBGC: '#171c33', //偶数行
        index: true,
        columnWidth: [50],
        align: ['center']
      }
    }
  }
}
</script>

<style lang="scss" scoped>
$box-height: 410px;
$box-width: 300px;
#centerRight1 {
  padding: 16px;
  padding-top: 20px;
  height: $box-height;
  width: $box-width;
  border-radius: 5px;
  .bg-color-black {
    height: $box-height - 30px;
    border-radius: 10px;
  }
  .text {
    color: #c3cbde;
  }
  .body-box {
    border-radius: 10px;
    overflow: hidden;
    .dv-scr-board {
      width: 270px;
      height: 340px;
    }
  }
}
</style>
