import { strict as assert } from 'node:assert'
import test from 'node:test'

import { buildShippingAddress, parseShippingAddress } from './shippingAddress.ts'

test('buildShippingAddress joins region names and detail with single spaces', () => {
  assert.equal(
    buildShippingAddress(['广东省', '深圳市', '南山区'], ' 科技园 1 号 '),
    '广东省 深圳市 南山区 科技园 1 号',
  )
})

test('buildShippingAddress omits empty region segments', () => {
  assert.equal(buildShippingAddress(['北京市', '市辖区', ''], '东城区长安街'), '北京市 市辖区 东城区长安街')
})

test('parseShippingAddress restores the first three segments and leaves the rest as detail', () => {
  assert.deepEqual(parseShippingAddress('广东省 深圳市 南山区 科技园 1 号'), {
    region: ['广东省', '深圳市', '南山区'],
    detail: '科技园 1 号',
  })
})

test('parseShippingAddress keeps old free-form addresses as detail', () => {
  assert.deepEqual(parseShippingAddress('上海'), {
    region: [],
    detail: '上海',
  })
})
