import type { RoomType } from '#core/domain/entities/cinema_entity'

export interface CinemaSeedConfig {
  name: string
  address: string
  city: string
  latitude: number
  longitude: number
  phone: string
  rooms: Array<{ name: string; roomType: RoomType }>
}

export const CINEMA_SEED_CONFIGS: CinemaSeedConfig[] = [
  {
    name: 'CineHUB Paseo Durango',
    address: 'Blvd. Felipe Pescador 1401, Esperanza',
    city: 'Durango',
    latitude: 24.033214,
    longitude: -104.651283,
    phone: '618-812-3400',
    rooms: [
      { name: 'Sala 1 Tradicional', roomType: 'standard' },
      { name: 'Sala 2 VIP', roomType: 'vip' },
      { name: 'Sala 3 IMAX', roomType: 'imax' },
    ],
  },
  {
    name: 'CineHUB Centro Histórico',
    address: 'Av. 20 de Noviembre 512, Zona Centro',
    city: 'Durango',
    latitude: 24.024189,
    longitude: -104.670112,
    phone: '618-814-2210',
    rooms: [
      { name: 'Sala 1 Clásica', roomType: 'standard' },
      { name: 'Sala 2 3D', roomType: '3d' },
    ],
  },
  {
    name: 'CineHUB Galerías Norte',
    address: 'Blvd. Francisco Villa 3200, Jardines de Durango',
    city: 'Durango',
    latitude: 24.041902,
    longitude: -104.629518,
    phone: '618-818-9900',
    rooms: [
      { name: 'Sala 1 Tradicional', roomType: 'standard' },
      { name: 'Sala 2 VIP Lounge', roomType: 'vip' },
    ],
  },
]

