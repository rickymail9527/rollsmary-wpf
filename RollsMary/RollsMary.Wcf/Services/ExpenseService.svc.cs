using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.Infos.Expense;
using RollsMary.Data.RequestModels.Expense;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Expense;
using System;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "ExpenseService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select ExpenseService.svc or ExpenseService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class ExpenseService : IExpenseService {

        #region ExpTranCard

        public GetExpTranCardRp GetExpTranCard(GetExpTranCardRt pRt) {
            GetExpTranCardRp _rp = new GetExpTranCardRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.mLst = _info.GetExpTranCard(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public GetExpTranCard_ByRowIDRp GetExpTranCard_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetExpTranCard_ByRowIDRp _rp = new GetExpTranCard_ByRowIDRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.wLst = _info.GetExpTranCard_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetExpTranCardRp SetExpTranCard(SetExpTranCardRt pRt) {
            SetExpTranCardRp _rtn = new SetExpTranCardRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            //   string _rtn = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rtn.wLst = _info.SetExpTranCard(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetCompCageListRp GetCompCageLst(RollsMary.Data.RequestModels.GetCompCageRt pRt) {
            GetCompCageListRp _rp = new GetCompCageListRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.mLst = _info.GetCompCageLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        #endregion ExpTranCard

        #region BFTran

        public GetBFTranRp GetBFTran(GetBFTranRt pRt) {
            GetBFTranRp _rp = new GetBFTranRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.mLst = _info.GetBFTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public GetBFTran_ByRowIDRp GetBFTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetBFTran_ByRowIDRp _rp = new GetBFTran_ByRowIDRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.wResult = _info.GetBFTran_ByRowID(pRt, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public GetBFTranRtn_ByBFRIDRp GetBFTranRtn_ByBFRID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetBFTranRtn_ByBFRIDRp _rp = new GetBFTranRtn_ByBFRIDRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.mLst = _info.GetBFTranRtn_ByBFRID(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public GetBFTranOutStandingRp GetBFTranOutStanding(GetBFTranOutStandingRt pRt) {
            GetBFTranOutStandingRp _rp = new GetBFTranOutStandingRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.wResult = _info.GetBFTranOutStanding(pRt, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public string SetBFTran(SetBFTranRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rtn = _info.SetBFTran(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        #endregion BFTran

        public GetExpenseManagementRp GetExpenseManagement(RollsMary.Data.RequestModels.OnlyBaseRt pRt) {
            GetExpenseManagementRp _rp = new GetExpenseManagementRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.mLst = _info.GetExpenseManagement(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public decimal? GetExpDefault(GetExpDefaultRt pRt) {
            string _msg = String.Empty;
            decimal? _rtn = null;
            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rtn = _info.GetExpDefault(pRt, ref _msg);
            } catch (Exception) {
            }

            return _rtn;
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
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ExpenseService_GenAccessToken", _ex, _exParam);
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
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ExpenseService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "ExpenseService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public GetBFTran_ByRowIDRp GetBFTranByRowId(Data.RequestModels.GetByRowIdRt pRt) {
            GetBFTran_ByRowIDRp _rp = new GetBFTran_ByRowIDRp();
            string _msg = string.Empty;
            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.wResult = _info.GetBFTranByRowId(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wResult = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        #region AgentCard

        public GetAgentCardRp GetAgentCard(GetAgentCardRt pRt) {
            GetAgentCardRp _rp = new GetAgentCardRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.mLst = _info.GetAgentCard(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public GetAgentCard_ByRowIDRp GetAgentCard_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetAgentCard_ByRowIDRp _rp = new GetAgentCard_ByRowIDRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.wResult = _info.GetAgentCard_ByRowId(pRt, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public string SetAgentCard(SetAgentCardRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rtn = _info.SetAgentCard(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetAgentCardCreditTranRp GetAgentCardCreditTran(GetAgentCardTranRt pRt) {
            GetAgentCardCreditTranRp _rp = new GetAgentCardCreditTranRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.mLst = _info.GetAgentCardCreditTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public GetAgentCardCreditTran_ByCardCodeInRp GetAgentCardCreditTran_ByCardCodeIn(GetAgentCardTranRt pRt) {
            GetAgentCardCreditTran_ByCardCodeInRp _rp = new GetAgentCardCreditTran_ByCardCodeInRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.wResult = _info.GetAgentCardCreditTran_ByCardCodeIn(pRt, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public string SetAgentCardCreditTran(SetAgentCardCreditTranRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rtn = _info.SetAgentCardCreditTran(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public GetAgentCardCashTranRp GetAgentCardCashTran(GetAgentCardTranRt pRt) {
            GetAgentCardCashTranRp _rp = new GetAgentCardCashTranRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.mLst = _info.GetAgentCardCashTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public GetAgentCardCashTran_ByRowIDRp GetAgentCardCashTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetAgentCardCashTran_ByRowIDRp _rp = new GetAgentCardCashTran_ByRowIDRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.wResult = _info.GetAgentCardCashTran_ByRowId(pRt, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public string SetAgentCardCashTran(SetAgentCardCashTranRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rtn = _info.SetAgentCardCashTran(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        #endregion AgentCard

        #region AgentCardApplication
        public GetAgentCardApplicationRp GetAgentCardApplication(GetAgentCardApplicationRt pRt) {
            GetAgentCardApplicationRp _rp = new GetAgentCardApplicationRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.mLst = _info.GetAgentCardApplication(pRt, ref _msg);
                _rp.wRecordCount = _rp.mLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mLst = null;
            }

            return _rp;
        }

        public GetAgentCardApplication_ByRowIDRp GetAgentCardApplication_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetAgentCardApplication_ByRowIDRp _rp = new GetAgentCardApplication_ByRowIDRp();
            string _msg = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.wResult = _info.GetAgentCardApplication_ByRowId(pRt, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public string SetAgentCardApplication(SetAgentCardApplicationRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rtn = _info.SetAgentCardApplication(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }
        #endregion AgentCardApplication

        public GetOutstandingBFExpListByAgent_ExpenseRp GetOutstandingBFExpListByAgent_Expense(GetOutstandingBFExpListByAgent_ExpenseRt pRt) {
            GetOutstandingBFExpListByAgent_ExpenseRp _rp = new GetOutstandingBFExpListByAgent_ExpenseRp();
            string _msg = string.Empty;
            try {
                ExpenseInfo _info = new ExpenseInfo();
                _rp.wLst = _info.GetOutstandingBFExpListByAgent_Expense(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }


    }
}