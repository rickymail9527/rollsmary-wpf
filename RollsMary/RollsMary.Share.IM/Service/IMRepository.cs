using CRM.IM.IMService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using System;

namespace CRM.IM.Service {
    public class IMRepository : IIMRepository {
        private IMServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            IMServiceClient _client = new IMServiceClient(_certBaseBinding, ConnectionSet.CRM_BookingEndpointAddress);
            RollsMary.Share.Utils.ConfigureCustomBinding<IIMService>(_client);
            return _client;
        }

        public GetUserLstForIM_Rp GetUserLstForIM(GetUserLstForIM_Rt pRt) {
            GetUserLstForIM_Rp _rtn = new GetUserLstForIM_Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUserLstForIM(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
