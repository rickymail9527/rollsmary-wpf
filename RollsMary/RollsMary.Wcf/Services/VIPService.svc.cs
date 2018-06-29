using RollsMary.Data.Infos.VIP;
using RollsMary.Data.RequestModels.VIP;
using RollsMary.Wcf.ResponseModels.VIP;
using System;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "VIPService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select VIPService.svc or VIPService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class VIPService : Interfaces.IVIPService {
        private TResult Invoke<TResult>(Func<VIPInfo, TResult> pMethod, ref string pMsg) {
            var _result = default(TResult);

            try {
                var _info = new VIPInfo();

                _result = pMethod.Invoke(_info);

                pMsg = string.IsNullOrWhiteSpace(pMsg) ? "OK" : pMsg;
            } catch (Exception e) {
                _result = default(TResult);

                pMsg = $"{e.Message}{pMsg}";
            }

            return _result;
        }

        #region VIP客戶
        public ActionVIPPersonRp ActionVIPPerson(ActionVIPPersonRt pRt) {
            var _rp = new ActionVIPPersonRp();

            long? _vipPersonRid = 0;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.ActionVIPPerson(pRt, ref _vipPersonRid, ref _errCode, ref _msg), ref _msg);
            _rp.wVIPPersonRid = _vipPersonRid.GetValueOrDefault(0);
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetVIPPersonLstRp GetVIPPersonLst(GetVIPPersonLstRt pRt) {
            var _rp = new GetVIPPersonLstRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetVIPPersonLst(pRt, ref _msg), ref _msg);
            _rp.wLst = _lst;
            _rp.msg = _msg;

            return _rp;
        }

        public GetVIPPersonAgentByVIPPersonRidRp GetVIPPersonAgentByVIPPersonRid(GetVIPPersonAgentByVIPPersonRidRt pRt) {
            var _rp = new GetVIPPersonAgentByVIPPersonRidRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetVIPPersonAgentByVIPPersonRid(pRt, ref _msg), ref _msg);
            _rp.wLst = _lst;
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentAuthLstForVIPRp GetAgentAuthLstForVIP(GetAgentAuthLstForVIPRt pRt) {
            var _rp = new GetAgentAuthLstForVIPRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetAgentAuthLstForVIP(pRt, ref _msg), ref _msg);
            _rp.wLst = _lst;
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region VIP客戶生日
        public ActionBirthdayRp ActionBirthday(ActionBirthdayRt pRt) {
            var _rp = new ActionBirthdayRp();

            long? _birthdayRid = 0;
            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.ActionBirthday(pRt, ref _birthdayRid, ref _errCode, ref _msg), ref _msg);
            _rp.wBirthdayRid = _birthdayRid.GetValueOrDefault();
            _rp.ErrCode = _errCode;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBirthdayLstRp GetBirthdayLst(GetBirthdayLstRt pRt) {
            var _rp = new GetBirthdayLstRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetBirthdayLst(pRt, ref _msg), ref _msg);
            _rp.wLst = _lst;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBirthdayGiftLstRp GetBirthdayGiftLst(GetBirthdayGiftLstRt pRt) {
            var _rp = new GetBirthdayGiftLstRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetBirthdayGiftLst(pRt, ref _msg), ref _msg);
            _rp.wLst = _lst;
            _rp.msg = _msg;

            return _rp;
        }

        public GetAgentFollowForVIPRp GetAgentFollowForVIP(GetAgentFollowForVIPRt pRt) {
            var _rp = new GetAgentFollowForVIPRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetAgentFollowForVIP(pRt, ref _msg), ref _msg);
            _rp.wLst = _lst;
            _rp.msg = _msg;

            return _rp;
        }
        #endregion

        #region 文檔
        public GetDocumentForVIPRp GetDocumentForVIP(GetDocumentForVIPRt pRt) {
            var _rp = new GetDocumentForVIPRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetDocumentForVIP(pRt, ref _msg), ref _msg);
            _rp.wLst = _lst;
            _rp.msg = _msg;

            return _rp;
        }
        #endregion
    }
}
