import Vue from 'vue'
import VueRouter from 'vue-router'

Vue.use(VueRouter)

const routes = [
  {
  path: '/',
  name: 'index',
  component: () => import('../views/index.vue')
  },
  {
  path: '/maintenance',
  name: 'maintenance',
  component: () => import('../views/MaintenancePlatform.vue')
  },
  {
    path: '/cleaning',
    name: 'cleaning',
    component: () => import('../views/DataCleaning.vue')
  }
]
const router = new VueRouter({
  routes
})

export default router