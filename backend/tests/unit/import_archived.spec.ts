import { test } from '@japa/runner'
import { ImportTmdbMovieUseCase } from '#core/application/use_cases/manage_admin_catalog_use_case'

test('reimportar una película archivada la restaura', async ({ assert }) => {
  const archived = { id: 7, status: 'archived' }
  const movies = {
    findByTmdbId: async () => archived,
    update: async (id: number, input: object) => ({ id, ...input }),
  }
  const useCase = new ImportTmdbMovieUseCase(movies as never, {} as never)

  const restored = await useCase.execute({ tmdbId: 1 })
  assert.deepEqual({ id: restored.id, status: restored.status }, { id: 7, status: 'now_playing' })
})
