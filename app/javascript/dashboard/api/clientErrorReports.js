/* global axios */
import ApiClient from './ApiClient';

class ClientErrorReportsApi extends ApiClient {
  constructor() {
    super('client_error_reports', { accountScoped: true });
  }

  getReports(params = {}) {
    return axios.get(this.url, { params });
  }

  getReport(id) {
    return this.show(id);
  }
}

export default new ClientErrorReportsApi();
