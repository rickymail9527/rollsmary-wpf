using RollsMary.Share.Global;
using StartUpRollsClient.UpdateClientService;
using System;
using System.ServiceModel;
using System.Threading.Tasks;

namespace UpdateRollsClient.Service {

    public class UpdateClientRepository : IUpdateClientRepository {

        public async Task<CheckUpdateAppFileRp> CheckUpdateAppFileAsync(CheckUpdateAppFileRt pRt, string pEndPoint) {
            CheckUpdateAppFileRp _rtn = new CheckUpdateAppFileRp();
            if (!string.IsNullOrEmpty(pEndPoint)) {
                using (var _client = new UpdateClientServiceClient(ConnectionSet.BaseBinding, new EndpointAddress(pEndPoint + "UpdateClientService.svc"))) {
                    try {
                        _rtn = await _client.CheckUpdateAppFileAsync(pRt);
                    } catch (Exception _ex) {
                        throw _ex;
                    }
                }
            } else {
                using (var _client = new UpdateClientServiceClient(ConnectionSet.BaseBinding, ConnectionSet.UpdateClientEndpointAddress)) {
                    try {
                        _rtn = await _client.CheckUpdateAppFileAsync(pRt);
                    } catch (Exception _ex) {
                        throw _ex;
                    }
                }
            }
            return _rtn;
        }

        public CheckUpdateAppFileRp CheckUpdateAppFile(CheckUpdateAppFileRt pRt, string pEndPoint) {
            CheckUpdateAppFileRp _rtn = new CheckUpdateAppFileRp();
            if (!string.IsNullOrEmpty(pEndPoint)) {
                using (var _client = new UpdateClientServiceClient(ConnectionSet.BaseBinding, new EndpointAddress(pEndPoint + "UpdateClientService.svc"))) {
                    try {
                        _rtn = _client.CheckUpdateAppFile(pRt);
                    } catch (Exception) {
                        throw;
                    }
                }
            } else {
                using (var _client = new UpdateClientServiceClient(ConnectionSet.BaseBinding, ConnectionSet.UpdateClientEndpointAddress)) {
                    try {
                        _rtn = _client.CheckUpdateAppFile(pRt);
                    } catch (Exception) {
                        throw;
                    }
                }
            }
            return _rtn;
        }

        public string GetEndPointByCageCodeIn(string pCageCodeIn) {
            string _rtn = "";
            using (var _client = new UpdateClientServiceClient(ConnectionSet.BaseBinding, ConnectionSet.UpdateClientEndpointAddress)) {
                try {
                    _rtn = _client.GetEndPointByCageCodeIn(pCageCodeIn);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
    }
}