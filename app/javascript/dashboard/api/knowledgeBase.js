/* global axios */
import ApiClient from './ApiClient';

class KnowledgeBaseApi extends ApiClient {
  constructor() {
    super('knowledge_bases', { accountScoped: true });
  }

  getEntries() {
    return this.get();
  }

  createEntry(entry) {
    return this.create({ knowledge_base: entry });
  }

  updateEntry(id, entry) {
    return this.update(id, { knowledge_base: entry });
  }

  deleteEntry(id) {
    return this.delete(id);
  }

  search(q, limit = 5) {
    return axios.get(`${this.url}/search`, { params: { q, limit } });
  }
}

export default new KnowledgeBaseApi();
