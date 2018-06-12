using RollsMary.IISMonitorModel.BaseService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;

namespace RollsMary.IISMonitorModel.Service {
    public class BaseRepository : IBaseRepository {

        private BaseServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            BaseServiceClient _client = new BaseServiceClient(_certBaseBinding, ConnectionSet.BaseEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IBaseService>(_client);
            return _client;
        }

        public SetTransferCentreRp SetTransferCentre(SetTransferCentreRt pSetTransferCentreRt) {
            SetTransferCentreRp _rtn = new SetTransferCentreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTransferCentre(pSetTransferCentreRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }
    }
}
