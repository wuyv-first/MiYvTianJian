import { request } from './http'

export function getConsumptionSummary() {
  return request('/users/me/consumption')
}

export function getConsumptionProducts() {
  return request('/users/me/consumption/products')
}

export function getConsumptionDaily() {
  return request('/users/me/consumption/daily')
}