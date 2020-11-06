using CRM.Data.Helpers;
using CRM.Data.Infos.Report;
using CRM.Data.RequestModels.Report;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Report;
using Newtonsoft.Json;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using System;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class ReportService : IReportService {
        public GetTravelAgencyList_ReportRp GetTravelAgencyList(GetTravelAgencyList_ReportRt pRt) {
            GetTravelAgencyList_ReportRp response = new GetTravelAgencyList_ReportRp();
            string msg = String.Empty;
            try {
                var info = new ReportInfo();
                response.wLst = info.GetTravelAgencyList(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }
            return response;
        }

        public GetExpenseType_ReportRp GetExpenseType(GetExpenseType_ReportRt pRt) {
            GetExpenseType_ReportRp reponse = new GetExpenseType_ReportRp();
            string msg = String.Empty;

            try {
                var info = new ReportInfo();
                reponse.wLst = info.GetExpenseType(pRt, ref msg);
                reponse.wRecordCount = reponse.wLst.Count;
                reponse.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                reponse.msg = (e.Message ?? "") + (msg ?? "");
                reponse.wLst = null;
            }

            return reponse;
        }

        public GetHotel_ReportRp GetHotel(GetHotel_ReportRt pRt) {
            GetHotel_ReportRp response = new GetHotel_ReportRp();
            string msg = String.Empty;

            try {
                var info = new ReportInfo();
                response.wLst = info.GetHotel(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception _ex) {
                response.msg = (_ex.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetRoute_ReportRp GetRoute(GetRoute_ReportRt pRt) {
            var response = new GetRoute_ReportRp();
            string msg = String.Empty;

            try {
                var info = new ReportInfo();
                response.wLst = info.GetRoute(pRt, ref msg);
                response.wRecordCount = response.wLst.Count;
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;

            } catch (Exception e) {
                response.msg = (e.Message ?? "") + (msg ?? "");
                response.wLst = null;
            }

            return response;
        }

        public GetCRMReportLstRp GetCRMReportLst(GetCRMReportLstRt pRt) {
            var response = new GetCRMReportLstRp();
            try {
                string msg = string.Empty;
                var info = new ReportInfo();
                var list = info.GetCRMReportLst(pRt, ref msg);
                response.msg = string.IsNullOrWhiteSpace(msg) ? "OK" : msg;
                response.wLst = response.msg == "OK" ? list : null;
            } catch (RequestException e) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                if (string.IsNullOrWhiteSpace(e.errorLog))
                    _exParam += ",@ip=" + e.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetCRMReportLst", e, _exParam);
                response.msg = e.Message;
                response.wLst = null;
            } catch (Exception e) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetCRMReportLst", e, _exParam);
                response.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                response.msgInfo = AcsUtils.GetExceptionMsg(e);
                response.wLst = null;
            }

            return response;
        }

        public GetFilterParamLstRp GetFilterParamLst(GetFilterParamLstRt pRt) {
            var response = new GetFilterParamLstRp();
            try {
                string msg = String.Empty;
                var info = new ReportInfo();
                var list = info.GetFilterParamList(pRt, ref msg);
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
                response.wLst = response.msg == "OK" ? list : null;
            } catch (RequestException e) {
                string param = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                if (string.IsNullOrWhiteSpace(e.errorLog))
                    param += ",@ip=" + e.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetFilterParamLst", e, param);
                response.msg = e.Message;
                response.wLst = null;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetFilterParamLst", e, string.Format("@rt={0}", JsonConvert.SerializeObject(pRt)));
                response.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                response.msgInfo = AcsUtils.GetExceptionMsg(e);
                response.wLst = null;
            }

            return response;
        }

        public GetServiceCounter_ReportRp GetServiceCounter(GetServiceCounterRt pRt) {
            var response = new GetServiceCounter_ReportRp();
            try {
                string msg = String.Empty;
                var info = new ReportInfo();
                var list = info.GetServiceCounter(pRt, ref msg);
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
                response.wLst = response.msg == "OK" ? list : null;
            } catch (RequestException e) {
                string param = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                if (string.IsNullOrWhiteSpace(e.errorLog))
                    param += ",@ip=" + e.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetServiceCounter", e, param);
                response.msg = e.Message;
                response.wLst = null;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetServiceCounter", e, string.Format("@rt={0}", JsonConvert.SerializeObject(pRt)));
                response.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                response.msgInfo = AcsUtils.GetExceptionMsg(e);
                response.wLst = null;
            }

            return response;
        }

        public GetEventLstRp GetEventLst(GetEventLstRt pRt) {
            var response = new GetEventLstRp();
            try {
                string msg = string.Empty;
                var info = new ReportInfo();
                var list = info.GetEventLst(pRt, ref msg);
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
                response.wLst = response.msg == "OK" ? list : null;
            } catch (RequestException e) {
                string param = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                if (string.IsNullOrWhiteSpace(e.errorLog))
                    param += ",@ip=" + e.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetEventLst", e, param);
                response.msg = e.Message;
                response.wLst = null;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetEventLst", e, string.Format("@rt={0}", JsonConvert.SerializeObject(pRt)));
                response.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                response.msgInfo = AcsUtils.GetExceptionMsg(e);
                response.wLst = null;
            }

            return response;
        }

        public GetCompanyLstRp GetCompanyLst(GetCompanyLstRt pRt) {
            var response = new GetCompanyLstRp();
            try {
                string msg = string.Empty;
                var info = new ReportInfo();
                var list = info.GetCompanyLst(pRt, ref msg);
                response.msg = string.IsNullOrEmpty(msg) ? "OK" : msg;
                response.wLst = response.msg == "OK" ? list : null;
            } catch (RequestException e) {
                string param = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                if (string.IsNullOrWhiteSpace(e.errorLog))
                    param += ",@ip=" + e.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetCompanyLst", e, param);
                response.msg = e.Message;
                response.wLst = null;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetCompanyLst", e, string.Format("@rt={0}", JsonConvert.SerializeObject(pRt)));
                response.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                response.msgInfo = AcsUtils.GetExceptionMsg(e);
                response.wLst = null;
            }

            return response;
        }

        public GetAccessTokenRp GetAccessToken(GetAccessTokenRt pRt) {
            var response = new GetAccessTokenRp();
            try {
                if (string.IsNullOrEmpty(pRt.pParam)) {
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
                }

                var _info = new ReportInfo();
                string _msg = string.Empty;
                response.bToken = _info.GetAccessToken(pRt, ref _msg);
                response.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_GetAccessToken", _ex, _exParam);
                response.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return response;
        }

        public GetExcelReportRp GetExcelReport(GetExcelReportRt pRt) {
            var response = new GetExcelReportRp();
            try {
                string msg;
                var info = new ReportInfo();
                response.pData = info.GetExcelReport(pRt.wReportToken, out msg);
                response.msg = msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_ExcelExport", _re, _exParam);
                response.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ReportService_ExcelExport", _ex, _exParam);
                response.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                response.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return response;
        }
    }
}
