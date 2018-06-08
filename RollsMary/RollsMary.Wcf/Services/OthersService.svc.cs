using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.Infos.Others;
using RollsMary.Data.RequestModels.Others;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Wcf.Helpers;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Others;
using System;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "OthersService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select OthersService.svc or OthersService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class OthersService : IOthersService {

        public GetIOUWarnSMSRp GetIOUWarnSMS(GetIOUWarnSMSRt pRt) {
            GetIOUWarnSMSRp _rp = new GetIOUWarnSMSRp();

            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetIOUWarnSMS(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUWarnListRp GetIOUWarnList(GetIOUWarnListRt pRt) {
            GetIOUWarnListRp _rp = new GetIOUWarnListRp();
            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetIOUWarnList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUWarnListRollexRp GetIOUWarnListRollex(GetIOUWarnListRollexRt pRt) {
            GetIOUWarnListRollexRp _rp = new GetIOUWarnListRollexRp();
            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetIOUWarnListRollex(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetIOUWarn(SetIOUWarnRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rtn = _info.SetIOUWarn(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public string SetSMS(SetSMSRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rtn = _info.SetSMS(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetUsrSMSTelRp GetUsrSMSTel(GetUsrSMSTelRt pRt) {
            GetUsrSMSTelRp _rp = new GetUsrSMSTelRp();
            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetUsrSMSTel(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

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
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "OthersService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }

        public ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            ResponseModels.Report.GetExcelExportRp _rp = new ResponseModels.Report.GetExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "OthersService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "OthersService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public GetRemittanceTranListRp GetRemittanceTranList(GetRemittanceTranListRt pRt) {
            GetRemittanceTranListRp _rp = new GetRemittanceTranListRp();

            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetRemittanceTranList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetRemittanceTran(SetRemittanceTranRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.ReturnRowIDList = _info.SetRemittanceTran(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _rtn;
        }

        public SetRemittanceExchangeRp SetRemittanceExchange(SetRemittanceExchangeRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            SetRemittanceExchangeRp _rtn = new SetRemittanceExchangeRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.SetRemittanceExchange(pRt, ref _ErrCode, ref _msg);
                _rtn.ErrCode = _ErrCode;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetRemittanceTran_ByRowIDRp GetRemittanceTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetRemittanceTran_ByRowIDRp _rp = new GetRemittanceTran_ByRowIDRp();

            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetRemittanceTran_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentLevelByUpLvsRp GetAgentLevelByUpLvs(GetAgentLevelByUpLvsRt pRt) {
            GetAgentLevelByUpLvsRp _rp = new GetAgentLevelByUpLvsRp();
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetAgentLevelByUpLvs(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRollingDailyDynamicRp GetRollingDailyDynamic(GetRollingDailyDynamicRt pRt) {
            GetRollingDailyDynamicRp _rp = new GetRollingDailyDynamicRp();
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetRollingDailyDynamic(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRollingDailyShareRp GetRollingDailyShare(GetRollingDailyShareRt pRt) {
            GetRollingDailyShareRp _rp = new GetRollingDailyShareRp();
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetRollingDailyShare(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public ResponseModels.Master.GetCompanyRp GetCompany(RollsMary.Data.RequestModels.Master.GetCompanyRt pRt) {
            ResponseModels.Master.GetCompanyRp _rp = new ResponseModels.Master.GetCompanyRp();
            string _msg = string.Empty;
            try {
                RollsMary.Data.Infos.Master.MasterInfo _info = new RollsMary.Data.Infos.Master.MasterInfo();
                _rp.wLst = _info.GetCompany(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCurrencyRateRp GetCurrencyRate(GetCurrencyRateRt pRt) {
            GetCurrencyRateRp _rp = new GetCurrencyRateRp();
            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetCurrencyRate(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            int? pErrCode = 0;
            string _msg = string.Empty;
            try {
                RollsMary.Data.Infos.SMS.SMSInfo _info = new RollsMary.Data.Infos.SMS.SMSInfo();
                _rp.msg = _info.SetProcessSMS(pRt, ref pErrCode, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetProcessSMSToQueProcs(SetProcessSMSToQueProcsRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            int? pErrCode = 0;
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.msg = _info.SetProcessSMSToQueProcs(pRt, ref pErrCode, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetProcessSMSToQueProcsV2(SetProcessSMSToQueProcsV2Rt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            int? pErrCode = 0;
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.msg = _info.SetProcessSMSToQueProcsV2(pRt, ref pErrCode, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        //public GetCustomerTelebetLogCheckExitRp GetCustomerTelebetLogCheckExit(GetCustomerTelebetLogCheckExitRt pRt) {
        //    GetCustomerTelebetLogCheckExitRp _rp = new GetCustomerTelebetLogCheckExitRp();
        //    string _msg = String.Empty;

        //    try {
        //        OthersInfo _info = new OthersInfo();
        //        _rp.wLst = _info.GetCustomerTelebetLogCheckExit(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //        _rp.wRecordCount = _rp.wLst.Count;
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }
        //    return _rp;
        //}

        //public GetAgentBPlayRollInfoRp GetAgentBPlayRollInfo(GetAgentBPlayRollInfoRt pRt) {
        //    GetAgentBPlayRollInfoRp _rp = new GetAgentBPlayRollInfoRp();
        //    string _msg = String.Empty;

        //    try {
        //        OthersInfo _info = new OthersInfo();
        //        _rp.wLst = _info.GetAgentBPlayRollInfo(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //        _rp.wRecordCount = _rp.wLst.Count;
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }
        //    return _rp;
        //}

        //public GetTelbCapitalTranRp GetTelbCapitalTran(GetTelbCapitalTranRt pRt) {
        //    GetTelbCapitalTranRp _rp = new GetTelbCapitalTranRp();
        //    string _msg = String.Empty;

        //    try {
        //        OthersInfo _info = new OthersInfo();
        //        _rp.wLst = _info.GetTelbCapitalTran(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //        _rp.wRecordCount = _rp.wLst.Count;
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }
        //    return _rp;
        //}

        //public GetTelbIOUTranRp GetTelbIOUTran(GetTelbIOUTranRt pRt) {
        //    GetTelbIOUTranRp _rp = new GetTelbIOUTranRp();
        //    string _msg = String.Empty;

        //    try {
        //        OthersInfo _info = new OthersInfo();
        //        _rp.wLst = _info.GetTelbIOUTran(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //        _rp.wRecordCount = _rp.wLst.Count;
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }
        //    return _rp;
        //}

        public GetRollingDaily_FilterListRp GetRollingDaily_FilterList(GetRollingDaily_FilterListRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetRollingDaily_FilterListRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetRollingDaily_FilterList(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetJunketLstRp GetJunketLst(GetJunketLstRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetJunketLstRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetJunketLst(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count();
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetJunket_ByRowIDRp GetJunket_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetJunket_ByRowIDRp _rp = new GetJunket_ByRowIDRp();
            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetJunket_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetJunket(SetJunketRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rtn = _info.SetJunket(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetCustExternalRollDtlRp GetCustExternalRollDtl(GetCustExternalRollDtlRt pRt) {
            GetCustExternalRollDtlRp _rp = new GetCustExternalRollDtlRp();

            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetCustExternalRollDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustExternalRollLogRp GetCustExternalRollLog(GetCustExternalRollLogRt pRt) {
            GetCustExternalRollLogRp _rp = new GetCustExternalRollLogRp();

            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetCustExternalRollLog(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcessCustExternalRollRp SetProcessCustExternalRoll(SetProcessCustExternalRollRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            long? _CustomerRid = 0;
            long? _CustExternalRollRid = 0;
            SetProcessCustExternalRollRp _rp = new SetProcessCustExternalRollRp();
            try {
                OthersInfo _info = new OthersInfo();
                SetProcessCustExternalRollModel _dm = pRt.wLst.FirstOrDefault();

                // Step 1 Call Bookcoins API pass fundout amount
                _info.CallBookCoinsFundOut(_dm, ref _ErrCode, ref _msg);

                // Step 2 Reject BUY_CHIP Request
                if (_ErrCode == 0 || _msg == "REPEAT_TRADE") {
                    _info.SetProcessCustExternalRoll(pRt, ref _ErrCode, ref _msg, ref _CustomerRid, ref _CustExternalRollRid);
                }
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }


        public SetLIMOBookingRp SetLIMOBooking(SetLIMOBookingRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;

            SetLIMOBookingRp _rp = new SetLIMOBookingRp();
            try {
                OthersInfo _info = new OthersInfo();
                _info.SetLIMOBooking(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetUsrSMSTel_ByAgentCodeInRp GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSTel_ByAgentCodeInRt pRt) {
            GetUsrSMSTel_ByAgentCodeInRp _rp = new GetUsrSMSTel_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetUsrSMSTel_ByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #region Event

        public GetEventRp GetEvent(GetEventRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetEventRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetEvent(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count();
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetEvent_ByRowIDRp GetEvent_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetEvent_ByRowIDRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetEvent_ByRowID(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetEventDtl_ByEventRidRp GetEventDtl_ByEventRid(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetEventDtl_ByEventRidRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetEventDtl_ByEventRid(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetEventGift_ByEventRidRp GetEventGift_ByEventRid(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetEventGift_ByEventRidRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetEventGift_ByEventRid(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }
        public GetEventRuleRp GetEventRule() {
            string _msg = String.Empty;
            var _rtn = new GetEventRuleRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetEventRule(ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetGift_ByGiftTypeRp GetGift_ByGiftType(GetGift_ByGiftTypeRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetGift_ByGiftTypeRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetGift_ByGiftType(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetGiftTranRp GetGiftTran(GetGiftTranRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetGiftTranRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetGiftTran(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetGiftTran_ByRowIDRp GetGiftTran_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            string _msg = String.Empty;
            GetGiftTran_ByRowIDRp _rtn = new GetGiftTran_ByRowIDRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetGiftTran_ByRowID(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetGiftTran_ByAgentCodeInRp GetGiftTran_ByAgentCodeIn(GetGiftTran_ByAgentCodeInRt pRt) {
            string _msg = String.Empty;
            GetGiftTran_ByAgentCodeInRp _rtn = new GetGiftTran_ByAgentCodeInRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetGiftTran_ByAgentCodeIn(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetGiftTranRedemptionRp GetGiftTranRedemption(GetGiftTranRedemptionRt pRt) {
            string _msg = String.Empty;
            GetGiftTranRedemptionRp _rtn = new GetGiftTranRedemptionRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetGiftTranRedemption(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetGiftTranRedemptionLstRp GetGiftTranRedemptionLst(GetGiftTranRedemptionLstRt pRt) {
            string _msg = String.Empty;
            GetGiftTranRedemptionLstRp _rtn = new GetGiftTranRedemptionLstRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetGiftTranRedemptionLst(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetEventGift_ByEventDtlRidRp GetEventGift_ByEventDtlRid(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            string _msg = String.Empty;
            GetEventGift_ByEventDtlRidRp _rtn = new GetEventGift_ByEventDtlRidRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetEventGift_ByEventDtlRid(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetEvent_ByExpireDtRp GetEvent_ByExpireDt(GetEvent_ByExpireDtRt pRt) {
            string _msg = String.Empty;
            var _rtn = new GetEvent_ByExpireDtRp();
            try {
                OthersInfo _info = new OthersInfo();
                _rtn.wLst = _info.GetEvent_ByExpireDt(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count();
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public SetProcessEventRp SetProcessEvent(SetProcessEventRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;

            SetProcessEventRp _rp = new SetProcessEventRp();
            try {
                OthersInfo _info = new OthersInfo();
                _info.SetProcessEvent(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetGiftTranRedemptionCentreRp SetGiftTranRedemptionCentre(SetGiftTranRedemptionCentreRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;

            SetGiftTranRedemptionCentreRp _rp = new SetGiftTranRedemptionCentreRp();
            try {
                OthersInfo _info = new OthersInfo();
                _info.SetGiftTranRedemptionCentre(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetCalGiftTran_AgentRp SetCalGiftTran_Agent(SetCalGiftTran_AgentRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;

            SetCalGiftTran_AgentRp _rp = new SetCalGiftTran_AgentRp();
            try {
                OthersInfo _info = new OthersInfo();
                _info.SetCalGiftTran_Agent(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
        #endregion

        public GetMDCreditAgentInfoRp GetMDCreditAgentInfo(GetMDCreditAgentInfoRt pRt) {
            GetMDCreditAgentInfoRp _rp = new GetMDCreditAgentInfoRp();

            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetMDCreditAgentInfo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMDCashAgentInfoRp GetMDCashAgentInfo(GetMDCashAgentInfoRt pRt) {
            GetMDCashAgentInfoRp _rp = new GetMDCashAgentInfoRp();

            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetMDCashAgentInfo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMDTeamTargetInfoRp GetMDTeamTargetInfo(GetMDTeamTargetInfoRt pRt) {
            GetMDTeamTargetInfoRp _rp = new GetMDTeamTargetInfoRp();

            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetMDTeamTargetInfo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetTargetRollingRp GetTargetRolling(GetTargetRollingRt pRt) {
            GetTargetRollingRp _rp = new GetTargetRollingRp();
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetTargetRolling(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetTargetRollingRp SetTargetRolling(SetTargetRollingRt pRt) {
            SetTargetRollingRp _rp = new SetTargetRollingRp();
            int? _ErrCode = 0;
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.SetTargetRolling(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetShiftUserLstRp GetShiftUserLst(GetShiftUserLstRt pRt) {
            GetShiftUserLstRp _rp = new GetShiftUserLstRp();
            string _msg = String.Empty;

            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetShiftUserLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetShiftUserLstRp SetShiftUserLst(SetShiftUserLstRt pRt) {
            SetShiftUserLstRp _rp = new SetShiftUserLstRp();
            int? _ErrCode = 0;
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.SetShiftUserLst(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");// + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetOfflineOALstRp GetOfflineOALst(GetOfflineOALstRt pRt) {
            GetOfflineOALstRp _rp = new GetOfflineOALstRp();
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetOfflineOALst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetOfflineOARp GetOfflineOA(GetOfflineOARt pRt) {
            GetOfflineOARp _rp = new GetOfflineOARp();
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetOfflineOA(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetOfflineOARp SetOfflineOA(SetOfflineOARt pRt) {
            SetOfflineOARp _rp = new SetOfflineOARp();
            string _msg = string.Empty;
            int? _errCode = 0;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.SetOfflineOA(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIISOfflineBatchLstRp GetIISOfflineBatchLst() {
            GetIISOfflineBatchLstRp _rp = new GetIISOfflineBatchLstRp();
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetIISOfflineBatchLst(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUTranOALstRp GetIOUTranOALst(GetIOUTranOALstRt pRt) {
            GetIOUTranOALstRp _rp = new GetIOUTranOALstRp();
            string _msg = string.Empty;
            try {
                OthersInfo _info = new OthersInfo();
                _rp.wLst = _info.GetIOUTranOALst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

    }
}