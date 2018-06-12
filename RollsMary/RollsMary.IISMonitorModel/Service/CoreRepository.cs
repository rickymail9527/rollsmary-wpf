using RollsMary.IISMonitorModel.CoreService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;

namespace RollsMary.IISMonitorModel.Service {
    public class CoreRepository : ICoreRepository {
        private CoreServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            CoreServiceClient _client = new CoreServiceClient(_certBaseBinding, ConnectionSet.CoreEndpointAddress);
            Share.Utils.ConfigureCustomBinding<ICoreService>(_client);
            return _client;
        }

        public SetSwitchCompShiftRp SetSwitchCompShift(SetSwitchCompShiftRt pRt) {
            SetSwitchCompShiftRp _rtn = new SetSwitchCompShiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetSwitchCompShift(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
    }
}
