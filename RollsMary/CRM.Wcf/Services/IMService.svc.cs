using CRM.Data.Infos.IM;
using CRM.Data.RequestModels.IM;
using CRM.Wcf.ResponseModels.IM;
using System;
using System.Linq;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "IMService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select IMService.svc or IMService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class IMService : IIMService {
        public GetUserLstForIM_Rp GetUserLstForIM(GetUserLstForIM_Rt pRt) {
            GetUserLstForIM_Rp _rp = new GetUserLstForIM_Rp();
            string _msg = String.Empty;
            try {
                IMInfo _info = new IMInfo();
                _rp.wLst = _info.GetUserLstForIM(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
    }
}
