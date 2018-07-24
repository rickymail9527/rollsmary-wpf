using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.Infos.VIP;
using RollsMary.Data.RequestModels.VIP;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.ResponseModels.VIP;
using System;
using System.Linq;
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

        public GetVIPPersonLstByAgentCodeRp GetVIPPersonLstByAgentCode(GetVIPPersonLstByAgentCodeRt pRt) {
            var _rp = new GetVIPPersonLstByAgentCodeRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetVIPPersonLstByAgentCode(pRt, ref _msg), ref _msg);
            _rp.wLst = _lst;
            _rp.msg = _msg;

            return _rp;
        }

        public GetVIPPersonShipLstRp GetVIPPersonShipLst(GetVIPPersonShipLstRt pRt) {
            var _rp = new GetVIPPersonShipLstRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetVIPPersonShipLst(pRt, ref _msg), ref _msg);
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

        public GetBirthdayDailySummaryRp GetBirthdayDailySummary(GetBirthdayDailySummaryRt pRt) {
            var _rp = new GetBirthdayDailySummaryRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetBirthdayDailySummary(pRt, ref _msg), ref _msg);
            _rp.wLst = _lst;
            _rp.msg = _msg;

            return _rp;
        }

        public GetBirthdayMonthSummaryRp GetBirthdayMonthSummary(GetBirthdayMonthSummaryRt pRt) {
            var _rp = new GetBirthdayMonthSummaryRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetBirthdayMonthSummary(pRt, ref _msg), ref _msg);
            _rp.msg = _msg;

            var _result = _lst?.FirstOrDefault();
            if (_result != null) {
                _rp.wTotalCount = _result.wTotalCount.GetValueOrDefault(0);
                _rp.wApprovedCount = _result.wApprovedCount.GetValueOrDefault(0);
                _rp.wUnApprovedCount = _result.wUnApprovedCount.GetValueOrDefault(0);
                _rp.wUnSendCount = _result.wUnSendCount.GetValueOrDefault(0);
                _rp.wTotalBudgetAmt = _result.wTotalBudgetAmt.GetValueOrDefault(0);
                _rp.wApprovedBudgetAmt = _result.wApprovedBudgetAmt.GetValueOrDefault(0);
                _rp.wBalanceBudgetAmt = _result.wBalanceBudgetAmt.GetValueOrDefault(0);
            }

            return _rp;
        }

        public GetBirthdayDailyLstRp GetBirthdayDailyLst(GetBirthdayDailyLstRt pRt) {
            var _rp = new GetBirthdayDailyLstRp();

            var _msg = string.Empty;
            var _lst = this.Invoke(_info => _info.GetBirthdayDailyLst(pRt, ref _msg), ref _msg);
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

        #region 報表
        public ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt) {
            ResponseModels.GenAccessTokenRp _rp = new ResponseModels.GenAccessTokenRp();
            try {
                if (string.IsNullOrEmpty(rt.pParam)) {
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
                }
                RollsMary.Data.Infos.UtilInfo _info = new RollsMary.Data.Infos.UtilInfo();
                string _msg = string.Empty;
                _rp.bToken = _info.GenAccessToken(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

                return _rp;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }
        public ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            ResponseModels.Report.GetExcelExportRp _rp = new ResponseModels.Report.GetExcelExportRp();
            try {
                var _msg = string.Empty;
                _rp.pData = this.Invoke(_info => _info.GetExcelReport(rt.wReportToken), ref _msg);
                _rp.msg = _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "VIPService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "VIPService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }
        #endregion
    }
}
