import { request } from './http'

export function getAddresses() {
  return request('/addresses')
}

export function createAddress(payload) {
  return request('/addresses', { method: 'POST', body: payload })
}

export function updateAddress(id, payload) {
  return request(`/addresses/${id}`, { method: 'PUT', body: payload })
}

export function deleteAddress(id) {
  return request(`/addresses/${id}`, { method: 'DELETE' })
}