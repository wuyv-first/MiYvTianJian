import photo1 from '@/assets/prod/photo1.png'
import photo2 from '@/assets/prod/photo2.png'
import photo3 from '@/assets/prod/photo3.png'
import mineCup from '@/assets/deco/mine-cup.png'
import chatDrink from '@/assets/deco/chat-drink.png'
import loginCake from '@/assets/deco/login-cake.png'
import peachFruit from '@/assets/deco/bear-peach2.png'
import cupSticker from '@/assets/deco/cup-sticker.png'

export const appProducts = [
  { id: 1, cat: 'tea', name: '蜜桃乌龙奶盖', desc: '低糖 · 温热 · 去冰可选', price: 22, photo: photo1, badge: '人气' },
  { id: 2, cat: 'tea', name: '珍珠鲜奶茶', desc: '手作珍珠 · 奶香浓郁', price: 18, photo: mineCup },
  { id: 3, cat: 'tea', name: '桂花乌龙拿铁', desc: '桂花清香 · 温柔回甘', price: 20, photo: chatDrink },
  { id: 4, cat: 'dessert', name: '草莓雪顶蛋糕', desc: '酸甜柔软 · 幸福加倍', price: 18, photo: photo2, badge: '新品' },
  { id: 5, cat: 'dessert', name: '抹茶生巧卷', desc: '清香浓郁 · 入口即化', price: 16, photo: photo3 },
  { id: 6, cat: 'dessert', name: '蜜桃奶油挞', desc: '现烤挞皮 · 蜜桃流心', price: 20, photo: loginCake },
  { id: 7, cat: 'fruit', name: '白桃气泡果茶', desc: '气泡轻盈 · 果肉满满', price: 19, photo: cupSticker },
  { id: 8, cat: 'fruit', name: '桃桃莓莓茶', desc: '双果混搭 · 清爽不腻', price: 21, photo: peachFruit },
  { id: 9, cat: 'topping', name: '手作珍珠', desc: '现煮Q弹 · 黑糖香', price: 3, dot: '#4a2c22' },
  { id: 10, cat: 'topping', name: '现打奶盖', desc: '厚厚一层 · 咸甜绵密', price: 4, dot: '#f7ecd9' },
  { id: 11, cat: 'topping', name: '手搓芋圆', desc: '软糯拉丝 · 现搓现煮', price: 4, dot: '#b08ac0' },
  { id: 12, cat: 'topping', name: '新鲜草莓粒', desc: '当季鲜果 · 颗颗手切', price: 5, dot: '#d9525a' },
]

export function findAppProduct(id) {
  const num = Number(id)
  return appProducts.find((p) => p.id === num) || appProducts[0]
}