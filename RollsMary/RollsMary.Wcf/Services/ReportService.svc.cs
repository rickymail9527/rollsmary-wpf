using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.Infos;
using RollsMary.Data.RequestModels.Report;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Report;
using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "ReportService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select ReportService.svc or ReportService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class ReportService : IReportService {

        public ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt) {
            ResponseModels.GenAccessTokenRp _rp = new ResponseModels.GenAccessTokenRp();
            try {
                if (string.IsNullOrEmpty(rt.pParam)) {
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
                }
                UtilInfo _info = new UtilInfo();
                string _msg = string.Empty;
                _rp.bToken = _info.GenAccessToken(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                return _rp;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }

        public GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            GetExcelExportRp _rp = new GetExcelExportRp();
            try {
                ReportInfo _ri = new ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public GetActiveRptRp ActiveRpt(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            GetActiveRptRp _rp = new GetActiveRptRp();
            try {
                ReportInfo _ri = new ReportInfo();
                _rp.pData = _ri.GetActiveReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_ActiveRpt", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {

                if (_ex.Message.StartsWith("RptMDWinLossV5")) {
                    _rp.msgInfo = _ex.Message.Substring(14);
                } else {
                    _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);

                }
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_ActiveRpt", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }

        public GetParamListRp GetParamList(GetParamListRt rt) {
            GetParamListRp _rp = new GetParamListRp();
            try {
                string _msg = String.Empty;
                ReportInfo _info = new ReportInfo();
                List<GetParamListResult> _value = _info.GetParamList(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetParamList", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetParamList", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }

        public GetReportListRp GetReportList(GetReportListRt rt) {
            GetReportListRp _rp = new GetReportListRp();
            try {
                string _msg = String.Empty;
                ReportInfo _info = new ReportInfo();
                List<GetReportListResult> _value = _info.GetReportList(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetReportList", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetReportList", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }

        public GetReportGrpListRp GetReportGrpList(GetReportListRt rt) {
            GetReportGrpListRp _rp = new GetReportGrpListRp();
            try {
                string _msg = String.Empty;
                ReportInfo _info = new ReportInfo();
                List<GetReportGrpListResult> _value = _info.GetReportGrpList(rt, ref _msg);
                _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
                _rp.mLst = _value;
                if (!_msg.Equals(ResultMsg.OK.ToString())) {
                    _rp.mLst = null;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam = ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetReportGrpList", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetReportGrpList", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }

        public GetReportAccountingOptLstRp GetReportAccountingOptLst(Data.RequestModels.OnlyBaseRt rt) {
            GetReportAccountingOptLstRp _rp = new GetReportAccountingOptLstRp();
            try {
                string _msg = String.Empty;
                Data.Infos.Accounting.AccountingInfo _info = new Data.Infos.Accounting.AccountingInfo();
                List<Data.DataContext.AccountingContext.GetReportAccountingOptLst_REPORTResult> _value = _info.GetReportAccountingOptLst_REPORT(rt, ref _msg);
                _rp.msg = _msg;
                _rp.mLst = _value;

            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetReportAccountingOptLst", _ex, _exParam);
                _rp.mLst = null;
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                throw _ex;
            }
            return _rp;
        }

        public OPDB_GetReportOperateCompOptLst_REPORTRp OPDB_GetReportOperateCompOptLst_REPORT() {
            OPDB_GetReportOperateCompOptLst_REPORTRp _rp = new OPDB_GetReportOperateCompOptLst_REPORTRp();
            try {
                string _msg = String.Empty;
                ReportInfo _info = new ReportInfo();
                List<Data.WS_OPDB.OPDB_GetReportOperateCompOptLst_REPORTResult> _value = _info.OPDB_GetReportOperateCompOptLst_REPORT(ref _msg);
                _rp.msg = _msg;
                _rp.mLst = _value;

            } catch (Exception _ex) {
                string _exParam = string.Empty;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "OPDB_GetReportOperateCompOptLst_REPORT", _ex, _exParam);
                _rp.mLst = null;
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                throw _ex;
            }
            return _rp;
        }

        public GetCompNameList_ByCompNoListRp GetCompNameList_ByCompNoList(GetCompNameList_ByCompNoListRt rt) {
            GetCompNameList_ByCompNoListRp _rp = new GetCompNameList_ByCompNoListRp();
            try {
                ReportInfo _info = new ReportInfo();
                List<GetCompNameList_ByCompNoListResult> _list = _info.GetCompNameList_ByCompNoList(rt);
                _rp.mLst = _list;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "GetCompNameList_ByCompNoList", _ex, string.Empty);
                throw _ex;
            }
            return _rp;
        }

        public GetTeamMemberList_MarketingRp GetTeamMemberList_Marketing(GetTeamMemberList_MarketingRt pRt) {
            GetTeamMemberList_MarketingRp _rp = new GetTeamMemberList_MarketingRp();
            string _msg = string.Empty;
            try {
                ReportInfo _info = new ReportInfo();
                _rp.wLst = _info.GetTeamMemberList_Marketing(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetTeamListByUsrIdRp GetTeamListByUsrId(GetTeamListByUsrIdRt pRt) {
            GetTeamListByUsrIdRp _rp = new GetTeamListByUsrIdRp();
            string _msg = string.Empty;
            try {
                ReportInfo _info = new ReportInfo();
                _rp.wLst = _info.GetTeamListByUsrId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRptGiftTicketLstRp GetRptGiftTicketLst(Data.RequestModels.OnlyBaseRt rt) {
            GetRptGiftTicketLstRp _rp = new GetRptGiftTicketLstRp();
            string _msg = string.Empty;
            try {
                ReportInfo _info = new ReportInfo();
                _rp.wLst = _info.GetRptGiftTicketLst(rt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
    }
}