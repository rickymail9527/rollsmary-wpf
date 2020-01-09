using Newtonsoft.Json;
using RollsMary.Data.Infos.VIP;
using RollsMary.Data.RequestModels.VIP;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.VIP;
using System;
using System.Collections.Specialized;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "VIPService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select VIPService.svc or VIPService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class VIPService : IVIPService {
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

        public SetVIPPersonBirthdayRp SetVIPPersonBirthday(SetVIPPersonBirthdayRt pRt) {
            var _rp = new SetVIPPersonBirthdayRp();

            int? _errCode = 0;
            var _msg = string.Empty;

            var _lst = this.Invoke(_info => _info.SetVIPPersonBirthday(pRt, ref _errCode, ref _msg), ref _msg);
            _rp.ErrCode = _errCode;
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

        public GetBirthdayReportRp GetBirthdayReport(GetBirthdayReportRt pRt) {
            var _rp = new GetBirthdayReportRp();
            try {
                var @params = new NameValueCollection();
                @params.Add("pRptName", $"{pRt.pReportName}");
                @params.Add("pYear", $"{pRt.pBirthdayMonth.Year}");
                @params.Add("pMonth", $"{pRt.pBirthdayMonth.Month}");
                @params.Add("pDeptFollow", $"{pRt.pDeptFollow}");
                @params.Add("pLangCd", $"{pRt.pLangCd}");

                _rp.pData = new Data.Infos.Report.BirthdayReport(@params).ExportExcelReport();
                _rp.msg = "OK";
            } catch (Exception e) {
                var _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                Data.AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "VIPService_GetBirthdayReport", e, _exParam);
                _rp.msg = e.Message;
            }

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

        public GetTipsTranFilterRp GetTipsTranFilter(GetTipsTranFilterRt pRt) {
            GetTipsTranFilterRp _rp = new GetTipsTranFilterRp();
            string _msg = String.Empty;
            int _RecordCount = 0;
            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetTipsTranFilter(pRt, ref _RecordCount, ref _msg);
                _rp.wRecordCount = _RecordCount;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgent_ByKeyRp GetAgent_ByKey(GetAgent_ByKeyRt pRt) {
            GetAgent_ByKeyRp _rp = new GetAgent_ByKeyRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetAgent_ByKey(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsr_ByRowIDRp GetUsr_ByRowID(GetUsr_ByRowIDRt pRt) {
            GetUsr_ByRowIDRp _rp = new GetUsr_ByRowIDRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetUsr_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTipsTranRp SetTipsTran(SetTipsTranRt pRt, bool pDepositMode, char InsertUpdate_Mode = 'I') {
            SetTipsTranRp _rp = new SetTipsTranRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wData = _info.SetTipsTran(pRt, pDepositMode, ref _msg, InsertUpdate_Mode);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetVIPRollTranInTouchRp SetVIPRollTranInTouch(SetVIPRollTranInTouchRt pRt) {
            SetVIPRollTranInTouchRp _rp = new SetVIPRollTranInTouchRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wData = _info.SetVIPRollTranInTouch(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetVIPRollTranInTouchRp GetVIPRollTranInTouch(GetVIPRollTranInTouchRt pRt) {
            GetVIPRollTranInTouchRp _rp = new GetVIPRollTranInTouchRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wRollTranInTouch = _info.GetVIPRollTranInTouch(pRt, ref _msg);


                if (_rp.wRollTranInTouch != null) {
                    //agent
                    GetVIPInTouchAgentIdentityRt _agentIdentityRt = new GetVIPInTouchAgentIdentityRt() {
                        pRowID = 0,
                        pTableRID = _rp.wRollTranInTouch.RowID,
                        pTableName = "eVIPRollTranInTouch"
                    };
                    _rp.wAgentIdentityLst = _info.GetVIPInTouchAgentIdentity(_agentIdentityRt, ref _msg).ToList();

                    //staff
                    GetVIPServiceStaffRt _StaffRt = new GetVIPServiceStaffRt() {
                        pRowID = 0,
                        pTableRID = _rp.wRollTranInTouch.RowID,
                        pTableName = "eVIPRollTranInTouch"
                    };
                    _rp.wStaffLst = _info.GetVIPServiceStaff(_StaffRt, ref _msg).ToList();
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }



        public GetVIPServiceListRp GetVIPServiceList(GetVIPServiceListRt pRt) {
            GetVIPServiceListRp _rp = new GetVIPServiceListRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetVIPServiceList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetVIPServiceStaffListRp GetVIPServiceStaffList(GetVIPServiceStaffListRt pRt) {
            GetVIPServiceStaffListRp _rp = new GetVIPServiceStaffListRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetVIPServiceStaffList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetVIPRollTranRp GetVIPRollTran(GetVIPRollTranRt pRt) {
            GetVIPRollTranRp _rp = new GetVIPRollTranRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetVIPRollTran(pRt, ref _msg);
                if (_rp.wLst.Count == 0)
                    _rp.wRecordCount = 0;
                else
                    _rp.wRecordCount = _rp.wLst.FirstOrDefault().wRecordCount;

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetVIPServiceDtlRp GetVIPServiceDtl(GetVIPServiceDtlRt pRt) {
            GetVIPServiceDtlRp _rp = new GetVIPServiceDtlRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetVIPServiceDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetVIPServiceDtlByLstFilterRp GetVIPServiceDtlByLstFilter(GetVIPServiceListRt pRt) {
            GetVIPServiceDtlByLstFilterRp _rp = new GetVIPServiceDtlByLstFilterRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetVIPServiceDtlByLstFilter(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetVIPServiceRp GetVIPService(GetVIPServiceRt pRt) {
            GetVIPServiceRp _rp = new GetVIPServiceRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetVIPService(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SUNVIP_SetVIPServiceRecordRp SUNVIP_SetVIPServiceRecord(SUNVIP_SetVIPServiceRecordRt pRt) {
            SUNVIP_SetVIPServiceRecordRp _rp = new SUNVIP_SetVIPServiceRecordRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wData = _info.SUNVIP_SetVIPServiceRecord(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetVIPInTouchAgentIdentityRp GetVIPInTouchAgentIdentity(GetVIPInTouchAgentIdentityRt pRt) {
            GetVIPInTouchAgentIdentityRp _rp = new GetVIPInTouchAgentIdentityRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetVIPInTouchAgentIdentity(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetVIPServiceStaffRp GetVIPServiceStaff(GetVIPServiceStaffRt pRt) {
            GetVIPServiceStaffRp _rp = new GetVIPServiceStaffRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetVIPServiceStaff(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranInTouchLstRp GetRollTranInTouchLst(GetRollTranInTouchLstRt pRt) {
            GetRollTranInTouchLstRp _rp = new GetRollTranInTouchLstRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetRollTranInTouchLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollTranInTouchLst_HistoryRp GetRollTranInTouchLst_History(GetRollTranInTouchLst_HistoryRt pRt) {
            GetRollTranInTouchLst_HistoryRp _rp = new GetRollTranInTouchLst_HistoryRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetRollTranInTouchLst_History(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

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
                Data.AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }

            return _rp;
        }

        public ResponseModels.Report.GetExcelExportRp ExcelExport(Data.RequestModels.GetExcelExportRt rt) {
            ResponseModels.Report.GetExcelExportRp _rp = new ResponseModels.Report.GetExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                Data.AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                Data.AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = Data.AcsUtils.GetExceptionMsg(_ex);
            }

            return _rp;
        }
        #endregion

        public GetVIPRealTimeWorkRecordListRp GetVIPRealTimeWorkRecordList(GetVIPRealTimeWorkRecordListRt pRt) {
            GetVIPRealTimeWorkRecordListRp _rp = new GetVIPRealTimeWorkRecordListRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetVIPRealTimeWorkRecordList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetVIPServiceAgentListRp GetVIPServiceAgentList(GetVIPServiceStaffListRt pRt) {
            GetVIPServiceAgentListRp _rp = new GetVIPServiceAgentListRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetVIPServiceAgentList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SUNVIP_SetVIPRealTimeWorkRecordRp SUNVIP_SetVIPRealTimeWorkRecord(SUNVIP_SetVIPRealTimeWorkRecordRt pRt) {
            SUNVIP_SetVIPRealTimeWorkRecordRp _rp = new SUNVIP_SetVIPRealTimeWorkRecordRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wData = _info.SUNVIP_SetVIPRealTimeWorkRecord(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }





    }
}