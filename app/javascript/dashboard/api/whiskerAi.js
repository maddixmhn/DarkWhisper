/* global axios */
import ApiClient from './ApiClient';

class WhiskerAiApi extends ApiClient {
  constructor() {
    super('whisker_ai/providers', { accountScoped: true });
  }

  getProviders() {
    return this.get();
  }

  createProvider(provider) {
    return this.create({ provider });
  }

  updateProvider(id, provider) {
    return this.update(id, { provider });
  }

  deleteProvider(id) {
    return this.delete(id);
  }

  setPrimary(id) {
    return axios.post(`${this.url}/${id}/set_primary`);
  }
}

export default new WhiskerAiApi();
