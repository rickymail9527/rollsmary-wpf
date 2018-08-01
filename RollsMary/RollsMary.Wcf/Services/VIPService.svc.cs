using Newtonsoft.Json;
using RollsMary.Data.Infos.VIP;
using RollsMary.Data.RequestModels.VIP;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.VIP;
using System;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class VIPService : IVIPService {
        public GetTipsTranFilterRp GetTipsTranFilter(GetTipsTranFilterRt pRt) {
            GetTipsTranFilterRp _rp = new GetTipsTranFilterRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wLst = _info.GetTipsTranFilter(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Select(a => a.wRecordCount).FirstOrDefault();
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

        public SetTipsTranRp SetTipsTran(SetTipsTranRt pRt, bool pDepositMode) {
            SetTipsTranRp _rp = new SetTipsTranRp();
            string _msg = String.Empty;

            try {
                VIPInfo _info = new VIPInfo();
                _rp.wData = _info.SetTipsTran(pRt, pDepositMode, ref _msg);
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





    }
}