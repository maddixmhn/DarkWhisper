/* global axios */
import ApiClient from './ApiClient';

class ConversationFlowsApi extends ApiClient {
  constructor() {
    super('conversation_flows', { accountScoped: true });
  }

  getFlows() {
    return this.get();
  }

  createFlow(flow) {
    return this.create({ conversation_flow: flow });
  }

  updateFlow(id, flow) {
    return this.update(id, { conversation_flow: flow });
  }

  deleteFlow(id) {
    return this.delete(id);
  }

  toggleFlow(id) {
    return axios.post(`${this.url}/${id}/toggle`);
  }
}

export default new ConversationFlowsApi();
