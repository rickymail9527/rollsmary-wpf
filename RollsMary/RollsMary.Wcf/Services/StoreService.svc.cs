using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.DataContext.StoreContext;
using RollsMary.Data.Infos.Store;
using RollsMary.Data.RequestModels.Store;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Store;
using System;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "StoreService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select StoreService.svc or StoreService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class StoreService : IStoreService {

        public GetChipTranRp GetChipTran(GetChipTranRt pRt) {
            GetChipTranRp _rp = new GetChipTranRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetChipTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentChipsByCageRp GetAgentChipsByCage(GetAgentChipsByCageRt pRt) {
            GetAgentChipsByCageRp _rp = new GetAgentChipsByCageRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetAgentChipsByCage(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUOutstandingByAgentRp GetIOUOutstandingByAgent(GetIOUOutstandingByAgentRt pRt) {
            GetIOUOutstandingByAgentRp _rp = new GetIOUOutstandingByAgentRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetIOUOutstandingByAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUOutstandingByAgent_IOUStoreRp GetIOUOutstandingByAgent_IOUStore(GetIOUOutstandingByAgentRt pRt) {
            GetIOUOutstandingByAgent_IOUStoreRp _rp = new GetIOUOutstandingByAgent_IOUStoreRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetIOUOutstandingByAgent_IOUStore(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetChipIIOURefNo_ByAgentRp GetChipIIOURefNo_ByAgent(GetChipIIOURefNo_ByAgentRt pRt) {
            GetChipIIOURefNo_ByAgentRp _rp = new GetChipIIOURefNo_ByAgentRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetChipIIOURefNo_ByAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetChipIIOURefNo_ByAgentAllRp GetChipIIOURefNo_ByAgentAll(GetChipIIOURefNo_ByAgentRt pRt) {
            GetChipIIOURefNo_ByAgentAllRp _rp = new GetChipIIOURefNo_ByAgentAllRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetChipIIOURefNo_ByAgentAll(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_StoreRp GetCapitalTran_Store(GetCapitalTran_StoreRt pRt) {
            GetCapitalTran_StoreRp _rp = new GetCapitalTran_StoreRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetCapitalTran_Store(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_Store_RowIDRp GetCapitalTran_Store_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCapitalTran_Store_RowIDRp _rp = new GetCapitalTran_Store_RowIDRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetCapitalTran_Store_RowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_Store_RefNoRp GetCapitalTran_Store_RefNo(GetCapitalTran_Store_RefNoRt pRt) {
            GetCapitalTran_Store_RefNoRp _rp = new GetCapitalTran_Store_RefNoRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetCapitalTran_Store_RefNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMonthlyInterestWorkListRp GetMonthlyInterestWorkList(GetMonthlyInterestWorkListRt pRt) {
            GetMonthlyInterestWorkListRp _rp = new GetMonthlyInterestWorkListRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetMonthlyInterestWorkList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMonthlyInterestWorkPartialPointListRp GetMonthlyInterestWorkPartialPointList(GetMonthlyInterestWorkPartialPointListRt pRt) {
            GetMonthlyInterestWorkPartialPointListRp _rp = new GetMonthlyInterestWorkPartialPointListRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetMonthlyInterestWorkPartialPointList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcessMonthlyInterestRp SetProcessMonthlyInterest(SetProcessMonthlyInterestRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            SetProcessMonthlyInterestRp _rp = new SetProcessMonthlyInterestRp();

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.SetProcessMonthlyInterest(pRt, ref _ErrCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                //  _rp = (_ex.Message ?? "") + (_msg ?? "");
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOU_OSListRp GetIOU_OSList(GetIOU_OSListRt pRt) {
            GetIOU_OSListRp _rp = new GetIOU_OSListRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetIOU_OSList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.Marker.GetAgentByCodeInRp GetAgentByCodeIn(RollsMary.Data.RequestModels.GetAgentByCodeInRt pRt) {
            ResponseModels.Marker.GetAgentByCodeInRp _rp = new ResponseModels.Marker.GetAgentByCodeInRp();
            try {
                RollsMary.Data.Infos.Marker.MarkerInfo _info = new RollsMary.Data.Infos.Marker.MarkerInfo();
                _rp.m_result = _info.GetAgentByCodeIn(pRt);
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.m_result = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetChipTran_RowIDRp GetChipTran_RowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetChipTran_RowIDRp _rp = new GetChipTran_RowIDRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetChipTran_RowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetChipTran_RefNoRp GetChipTran_RefNo(GetChipTran_RefNoRt pRt) {
            GetChipTran_RefNoRp _rp = new GetChipTran_RefNoRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetChipTran_RefNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetChipTranWithSameRefNoRp GetChipTranWithSameRefNo(GetChipTranWithSameRefNoRt pRt) {
            GetChipTranWithSameRefNoRp _rp = new GetChipTranWithSameRefNoRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wRecordCount = _info.GetChipTranWithSameRefNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRecordCount = 0;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetAgentAuthByCodeInRp GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt) {
            GetAgentAuthByCodeInRp _rp = new GetAgentAuthByCodeInRp();
            string _msg = string.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetAgentAuthByCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUTran_ByRowID_StoreRp GetIOUTran_ByRowID_Store(GetIOUTran_ByRowID_StoreRt pRt) {
            GetIOUTran_ByRowID_StoreRp _rp = new GetIOUTran_ByRowID_StoreRp();
            string _msg = string.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetIOUTran_ByRowID_Store(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetChipTran_BySearchRp GetChipTran_BySearch(GetChipTran_BySearchRt pRt) {
            GetChipTran_BySearchRp _rp = new GetChipTran_BySearchRp();
            string _msg = string.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetChipTran_BySearch(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCapitalTranWithSameRefNoRp GetCapitalTranWithSameRefNo(GetCapitalTranWithSameRefNoRt pRt) {
            GetCapitalTranWithSameRefNoRp _rp = new GetCapitalTranWithSameRefNoRp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetCapitalTranWithSameRefNo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_ByAgent_HoldRp GetCapitalTran_ByAgent_Hold(GetCapitalTranRt pRt) {
            GetCapitalTran_ByAgent_HoldRp _rp = new GetCapitalTran_ByAgent_HoldRp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetCapitalTran_ByAgent_Hold(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_ByAgent_MthRp GetCapitalTran_ByAgent_Mth(GetCapitalTranRt pRt) {
            GetCapitalTran_ByAgent_MthRp _rp = new GetCapitalTran_ByAgent_MthRp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetCapitalTran_ByAgent_Mth(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_ByAgent_StoreRp GetCapitalTran_ByAgent_Store(GetCapitalTranRt pRt) {
            GetCapitalTran_ByAgent_StoreRp _rp = new GetCapitalTran_ByAgent_StoreRp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetCapitalTran_ByAgent_Store(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUAllowFreeze_ByAgentRp GetIOUAllowFreeze_ByAgent(GetCapitalTranRt pRt) {
            GetIOUAllowFreeze_ByAgentRp _rp = new GetIOUAllowFreeze_ByAgentRp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetIOUAllowFreeze_ByAgent(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_ByAgent_FreezeRp GetCapitalTran_ByAgent_Freeze(GetCapitalTranRt pRt) {
            GetCapitalTran_ByAgent_FreezeRp _rp = new GetCapitalTran_ByAgent_FreezeRp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetCapitalTran_ByAgent_Freeze(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_ByAgent_GroupMRp GetCapitalTran_ByAgent_GroupM(GetCapitalTranRt pRt) {
            GetCapitalTran_ByAgent_GroupMRp _rp = new GetCapitalTran_ByAgent_GroupMRp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetCapitalTran_ByAgent_GroupM(pRt, ref _msg).ToList();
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
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "StoreService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "StoreService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public GetIOUTran_RptAustRp GetIOUTran_RptAust(GetIOUTran_RptAustRt pRt) {
            GetIOUTran_RptAustRp _rp = new GetIOUTran_RptAustRp();
            try {
                StoreInfo _info = new StoreInfo();
                _rp.m_result = _info.GetIOUTran_RptAust(pRt);
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.m_result = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetPrintData_IOUTranRp GetPrintData_IOUTran(GetPrintData_IOUTranRt pRt) {
            GetPrintData_IOUTranRp _rp = new GetPrintData_IOUTranRp();
            string _msg = string.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wResult = _info.GetPrintData_IOUTran(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentHoldAmount_ByCurrCodeRp GetAgentHoldAmount_ByCurrCode(GetAgentChipsByCageRt pRt) {
            GetAgentHoldAmount_ByCurrCodeRp _rp = new GetAgentHoldAmount_ByCurrCodeRp();
            string _msg = string.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetAgentHoldAmount_ByCurrCode(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCreditTranCapitalAmtRp GetCreditTranCapitalAmt(GetCreditTranCapitalAmtRt pRt) {
            GetCreditTranCapitalAmtRp _rp = new GetCreditTranCapitalAmtRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetCreditTranCapitalAmt(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetChipTranDtlTelebetRp SetChipTranDtlTelebet(SetChipTranDtlTelebetRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            SetChipTranDtlTelebetRp _rp = new SetChipTranDtlTelebetRp();

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.SetChipTranDtlTelebet(pRt, ref _ErrCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetChipTranMapping_ByAgentRp GetChipTranMapping_ByAgent(GetChipTranMapping_ByAgentRt pRt) {
            GetChipTranMapping_ByAgentRp _rp = new GetChipTranMapping_ByAgentRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetChipTranMapping_ByAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetChipTranMapping_ByChipTranRIDRp GetChipTranMapping_ByChipTranRID(GetChipTranMapping_ByChipTranRIDRt pRt) {
            GetChipTranMapping_ByChipTranRIDRp _rp = new GetChipTranMapping_ByChipTranRIDRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetChipTranMapping_ByChipTranRID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetGroupMarkerInfo_ByAgentRp GetGroupMarkerInfo_ByAgent(GetGroupMarkerInfo_ByAgentRt pRt) {
            GetGroupMarkerInfo_ByAgentRp _rp = new GetGroupMarkerInfo_ByAgentRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wRtn = _info.GetGroupMarkerInfo_ByAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRtn = null;
            }

            return _rp;
        }

        public GetRollTranForGroupMarkerInfoRp GetRollTranForGroupMarkerInfo(GetRollTranForGroupMarkerInfoRt pRt) {
            GetRollTranForGroupMarkerInfoRp _rp = new GetRollTranForGroupMarkerInfoRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetRollTranForGroupMarkerInfo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetWinLossDtlForGroupMarkerInfoRp GetWinLossDtlForGroupMarkerInfo(GetWinLossDtlForGroupMarkerInfoRt pRt) {
            GetWinLossDtlForGroupMarkerInfoRp _rp = new GetWinLossDtlForGroupMarkerInfoRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetWinLossDtlForGroupMarkerInfo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetPropsChipTranRp SetPropsChipTran(SetPropsChipTranRt pRt) {
            SetPropsChipTranRp _rp = new SetPropsChipTranRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wData = _info.SetPropsChipTran(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }

        public GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt) {
            GetTelebetTranDtlRp _rp = new GetTelebetTranDtlRp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetTelebetTranDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTelebetTranDtlRp SetTelebetTranDtl(SetTelebetTranDtlRt pRt) {
            SetTelebetTranDtlRp _rp = new SetTelebetTranDtlRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wData = _info.SetTelebetTranDtl(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

                // 凍單更新成功後CALL SCM
                //if (_rp.msg == "OK" && pRt.pFunctionCD == "CAPITALTRAN_H_DTL") {
                //    GetTelebetTranLstRp _tranLstRp = new GetTelebetTranLstRp();
                //    _tranLstRp.wLst = _info.GetTelebetTranLst(new GetTelebetTranLstRt { pRowID = pRt.pData.wTelebetTranRid }, ref _msg);
                //    _tranLstRp.wLst.FirstOrDefault().wSysStage = '2';

                //    _info.SetTelebetTran(new SetTelebetTranRt { bActionType = 'U', pData = _tranLstRp.wLst.FirstOrDefault() }, ref _errCode, ref _msg);

                //    // Call SCM to fund in 
                //    GetTelebetTranInfo_StoreRp _infoRp = new GetTelebetTranInfo_StoreRp();
                //    _infoRp.wData = _info.GetTelebetTranInfo_Store(new GetTelebetTranInfo_StoreRt { pCompNo = pRt.pData.wCompNo, pCageCodeIn = pRt.pData.wCageCodeIn, pCustomerRID = _tranLstRp.wLst.FirstOrDefault().wCustomerRid, pTelebetTranDtlRid = pRt.pData.RowID }, ref _msg).FirstOrDefault();

                //    SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();
                //    _v2RespModel = _info.CallPreFundInComplete(_infoRp.wData, pRt.pData.RowID);

                //    if (_v2RespModel.errCd == 0) {
                //        _tranLstRp.wLst = _info.GetTelebetTranLst(new GetTelebetTranLstRt { pRowID = pRt.pData.wTelebetTranRid }, ref _msg);
                //        _tranLstRp.wLst.FirstOrDefault().wSessionID = _v2RespModel.memberSessionId;
                //        _tranLstRp.wLst.FirstOrDefault().wSysStage = '3';

                //        _info.SetTelebetTran(new SetTelebetTranRt { bActionType = 'U', pData = _tranLstRp.wLst.FirstOrDefault() }, ref _errCode, ref _msg);
                //    }

                //}
                if (_rp.msg == "OK" && pRt.pFunctionCD == "CAPITALTRAN_H_DTL" && pRt.pIsEastBetNewFlow == "N") {
                    SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();
                    _v2RespModel = _info.CallPreFundInUpdate(pRt.pData.RowID);
                    if (_v2RespModel.errCd == 0) {
                        GetTelebetTranDtlResult _telebetTranDtl = new GetTelebetTranDtlResult();

                        GetTelebetTranDtlRt _telbTranDtlRt = new GetTelebetTranDtlRt();
                        _telbTranDtlRt.pRowID = pRt.pData.RowID;
                        _telbTranDtlRt.pTelebetTranRid = pRt.pData.wTelebetTranRid;

                        _telebetTranDtl = _info.GetTelebetTranDtl(_telbTranDtlRt, ref _msg).FirstOrDefault();
                        _telebetTranDtl.wAgentTotCustCurTableBal_HKD = _v2RespModel.agentTotCustCurTableBal_HKD ?? 0;
                        _telebetTranDtl.wAgentTotCustCurTableBal_CNY = _v2RespModel.agentTotCustCurTableBal_CNY ?? 0;
                        _telebetTranDtl.wAgentTotCustCurTableBal_PHP = _v2RespModel.agentTotCustCurTableBal_PHP ?? 0;

                        SetTelebetTranDtlRt _newTranDtlRt = new SetTelebetTranDtlRt();
                        _newTranDtlRt.pData = _telebetTranDtl;

                        _rp.wData = _info.SetTelebetTranDtl(_newTranDtlRt, ref _errCode, ref _msg);
                        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                    }
                }
                if (_rp.msg == "OK" && ((pRt.pFunctionCD == "FINANCIAL_CENTRE" && pRt.pIsEastBetNewFlow == "Y" && string.IsNullOrEmpty(pRt.pData.wBPlayRefNo)) ||
                    (pRt.pFunctionCD == "CAPITALTRAN_H_DTL" && pRt.pIsEastBetNewFlow == "Y"))) {
                    //203
                    GetTelebetTranLstRp _tranLstRp = new GetTelebetTranLstRp();
                    _tranLstRp.wLst = _info.GetTelebetTranLst(new GetTelebetTranLstRt { pRowID = pRt.pData.wTelebetTranRid, pCompNo = 0, pCustomerRID = 0, pCageCodeIn = "" }, ref _msg);

                    //if (_tranLstRp.wLst.FirstOrDefault().wSysStage != "201") {
                    _tranLstRp.wLst.FirstOrDefault().wSysStage = "202";

                    SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();
                    _v2RespModel = _info.CallPreFundInComplete_EasyBet(pRt.pData.RowID, _tranLstRp.wLst.FirstOrDefault());
                    if (_v2RespModel.errCd == 0) {
                        _tranLstRp.wLst.FirstOrDefault().wSysStage = "203";
                        _tranLstRp.wLst.FirstOrDefault().wSessionID = _v2RespModel.memberSessionId ?? 0;

                        GetTelebetTranDtlResult _telebetTranDtl = new GetTelebetTranDtlResult();

                        GetTelebetTranDtlRt _telbTranDtlRt = new GetTelebetTranDtlRt();
                        _telbTranDtlRt.pRowID = pRt.pData.RowID;
                        _telbTranDtlRt.pTelebetTranRid = pRt.pData.wTelebetTranRid;

                        _telebetTranDtl = _info.GetTelebetTranDtl(_telbTranDtlRt, ref _msg).FirstOrDefault();
                        _telebetTranDtl.wAgentTotCustCurTableBal_HKD = _v2RespModel.agentTotCustCurTableBal_HKD ?? 0;
                        _telebetTranDtl.wAgentTotCustCurTableBal_CNY = _v2RespModel.agentTotCustCurTableBal_CNY ?? 0;
                        _telebetTranDtl.wAgentTotCustCurTableBal_PHP = _v2RespModel.agentTotCustCurTableBal_PHP ?? 0;
                        _telebetTranDtl.wCustCurTableBal = _v2RespModel.custCurTableBal ?? 0;

                        SetTelebetTranDtlRt _newTranDtlRt = new SetTelebetTranDtlRt();
                        _newTranDtlRt.pData = _telebetTranDtl;

                        _rp.wData = _info.SetTelebetTranDtl(_newTranDtlRt, ref _errCode, ref _msg);
                        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                    }

                    _info.SetTelebetTran(new SetTelebetTranRt { bActionType = 'U', pData = _tranLstRp.wLst.FirstOrDefault() }, ref _errCode, ref _msg);
                    //}
                }
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }

        public string SetBatchMonthlyInterest(SetProcessMonthlyInterestRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _info.SetBatchMonthlyInterest(pRt, ref _ErrCode, ref _msg);

            } catch (Exception _ex) {
                //  _rp = (_ex.Message ?? "") + (_msg ?? "");
                _msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _msg;
        }

        public SetChipTranMappingRp SetChipTranMapping(SetChipTranMappingRt pRt) {
            SetChipTranMappingRp _rp = new SetChipTranMappingRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.SetChipTranMapping(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetProcessTelebetAgentWalletTranRp SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt) {
            SetProcessTelebetAgentWalletTranRp _rp = new SetProcessTelebetAgentWalletTranRp();
            string _msg = String.Empty;
            int? _errCode = -1;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.ReturnRowID = _info.SetProcessTelebetAgentWalletTran(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = -1;
            }

            return _rp;
        }

        public GetTelebetAgentWalletTranByRowIDRp GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt) {
            GetTelebetAgentWalletTranByRowIDRp _rp = new GetTelebetAgentWalletTranByRowIDRp();

            string _msg = String.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetTelebetAgentWalletTranByRowID(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetIVRActionVerifyRequestDtlByRid_StoreRp GetIVRActionVerifyRequestDtlByRid_Store(GetIVRActionVerifyRequestDtlByRid_StoreRt pRt) {
            GetIVRActionVerifyRequestDtlByRid_StoreRp _rp = new GetIVRActionVerifyRequestDtlByRid_StoreRp();

            string _msg = String.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetIVRActionVerifyRequestDtlByRid_Store(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {

                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetIVRActionVerifyRequestDtlRp SetIVRActionVerifyRequestDtl(SetIVRActionVerifyRequestDtlRt pRt) {
            SetIVRActionVerifyRequestDtlRp _rp = new SetIVRActionVerifyRequestDtlRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.RowId = _info.SetIVRActionVerifyRequestDtl(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.RowId = -1;
            }
            return _rp;
        }

        public GetAgentIsCreateQualifiedRp GetAgentIsCreateQualified(GetAgentIsCreateQualifiedRt pRt) {
            GetAgentIsCreateQualifiedRp _rp = new GetAgentIsCreateQualifiedRp();
            string _msg = string.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wResult = _info.GetAgentIsCreateQualified(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp CheckAgentIsCreateQualified(CheckAgentIsCreateQualifiedRt pRt) {
            ResponseModels.SetBaseRp _rp = new ResponseModels.SetBaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                StoreInfo _info = new StoreInfo();
                _info.CheckAgentIsCreateQualified(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetBPlayTranDtl_StoreRp GetBPlayTranDtl_Store(GetBPlayTranDtl_StoreRt pRt) {
            GetBPlayTranDtl_StoreRp _rp = new GetBPlayTranDtl_StoreRp();
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetBPlayTranDtl_Store(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rp = new GetBlackListInfoByMatchKeyV2Rp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetBlackListInfoByMatchKeyV2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }



        public GetAgentDailyCashOutRp GetAgentDailyCashOut(GetAgentDailyCashOutRt pRt) {
            GetAgentDailyCashOutRp _rp = new GetAgentDailyCashOutRp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetAgentDailyCashOut(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        //public GetUsrSMSTel_CountTelRp GetUsrSMSTel_CountTel(GetUsrSMSTel_CountTelRt pRt) {
        //    GetUsrSMSTel_CountTelRp _rp = new GetUsrSMSTel_CountTelRp();

        //    string _msg = String.Empty;

        //    try {
        //        StoreInfo _info = new StoreInfo();
        //        _rp.wLst = _info.GetUsrSMSTel_CountTel(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //        _rp.wRecordCount = _rp.wLst.Count;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}


        #region "SUNERP"

        public SendOpTeleBetMonitoringSMSRp SendOpTeleBetMonitoringSMS(SendOpTeleBetMonitoringSMSRt pRt) {
            SendOpTeleBetMonitoringSMSRp _rp = new SendOpTeleBetMonitoringSMSRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                StoreInfo _info = new StoreInfo();
                _info.SendOpTeleBetMonitoringSMS(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetAgentOverdueMarkerSummaryByAgentCodeInRp GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt) {
            GetAgentOverdueMarkerSummaryByAgentCodeInRp _rp = new GetAgentOverdueMarkerSummaryByAgentCodeInRp();
            string _msg = String.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetAgentOverdueMarkerSummaryByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentProfileHoldChipTranListRp GetAgentProfileHoldChipTranList(GetAgentProfileHoldChipTranListRt pRt) {
            GetAgentProfileHoldChipTranListRp _rp = new GetAgentProfileHoldChipTranListRp();
            string _msg = String.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetAgentProfileHoldChipTranList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetTelebetPropsChipTranByRowIdRp SetTelebetPropsChipTranByRowId(SetTelebetPropsChipTranByRowIdRt pRt) {
            SetTelebetPropsChipTranByRowIdRp _rp = new SetTelebetPropsChipTranByRowIdRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _info.SetTelebetPropsChipTranByRowId(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetTelebetPropsChipTranListByRowIDRp GetTelebetPropsChipTranListByRowID(GetTelebetPropsChipTranListByRowIDRt pRt) {
            GetTelebetPropsChipTranListByRowIDRp _rp = new GetTelebetPropsChipTranListByRowIDRp();

            string _msg = String.Empty;

            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetTelebetPropsChipTranListByRowID(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetProgramCentreAgentRp GetProgramCentreAgent(GetProgramCentreAgentRt pRt) {
            GetProgramCentreAgentRp _rp = new GetProgramCentreAgentRp();
            string _msg = null;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetProgramCentreAgent(pRt, out _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.msg = string.Format("{0}{1}", (_ex.Message ?? string.Empty), (_msg ?? string.Empty));
                _rp.wLst = null;
            }

            return _rp;
        }
        
        public GetRollingApplication_ByAgentCodeInRp GetRollingApplication_ByAgentCodeIn(GetRollingApplication_ByAgentCodeInRt pRt) {
            GetRollingApplication_ByAgentCodeInRp _rp = new GetRollingApplication_ByAgentCodeInRp();
            string _msg = null;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetRollingApplication_ByAgentCodeIn(pRt, out _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.msg = string.Format("{0}{1}", (_ex.Message ?? string.Empty), (_msg ?? string.Empty));
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingApplicationAgent_ByAPPRIDRp GetRollingApplicationAgent_ByAPPRID(GetRollingApplicationAgent_ByAPPRIDRt pRt) {
            GetRollingApplicationAgent_ByAPPRIDRp _rp = new GetRollingApplicationAgent_ByAPPRIDRp();
            string _msg = null;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wLst = _info.GetRollingApplicationAgent_ByAPPRID(pRt, out _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst?.Count();
            } catch (Exception _ex) {
                _rp.msg = string.Format("{0}{1}", (_ex.Message ?? string.Empty), (_msg ?? string.Empty));
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion "SUNERP"

        public SendSunERPSMSResultRp SendSunERPSMSResult(SendSunERPSMSResultRt pRt) {
            SendSunERPSMSResultRp _rp = new SendSunERPSMSResultRp();
            string _msg = String.Empty;
            try {
                StoreInfo _info = new StoreInfo();
                _rp.wResult = _info.SendSunERPSMSResult(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");

            }
            return _rp;
        }

        
    }
}