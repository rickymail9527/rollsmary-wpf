using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.Infos.Agent;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Agent;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Helpers;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels;
using RollsMary.Wcf.ResponseModels.Agent;
using SwaggerWcf.Attributes;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "AgentService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select AgentService.svc or AgentService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    [SwaggerWcf("/AgentService.svc")]
    [SwaggerWcfTag("AgentService")]

    public class AgentService : IAgentService {

        [SwaggerWcfTag("AgentService")]
        [SwaggerWcfResponse(HttpStatusCode.OK, "Agent (戶口) Permit Data found")]
        [SwaggerWcfResponse(HttpStatusCode.NotFound, "Service Not Found")]
        [SwaggerWcfResponse(HttpStatusCode.InternalServerError, "Internal error (錯誤)", true)]
        public GetAgentSummary_PermitRp GetAgentSummary_Permit(GetAgentSummary_PermitRt pRt) {
            GetAgentSummary_PermitRp _rp = new GetAgentSummary_PermitRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wData = _info.GetAgentSummary_Permit(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        [SwaggerWcfTag("AgentService")]
        [SwaggerWcfResponse(HttpStatusCode.OK, "Agent (戶口) found")]
        [SwaggerWcfResponse(HttpStatusCode.NotFound, "Service Not Found")]
        [SwaggerWcfResponse(HttpStatusCode.InternalServerError, "Internal error (錯誤)", true)]
        public GetAgentSummary_ExistRp GetAgentSummary_Exist(GetAgentSummaryRt pRt) {
            GetAgentSummary_ExistRp _rp = new GetAgentSummary_ExistRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wData = _info.GetAgentSummary_Exist(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        [SwaggerWcfTag("AgentService")]
        public GetAgentSummaryRp GetAgentSummary(GetAgentSummaryRt pRt) {
            GetAgentSummaryRp _rp = new GetAgentSummaryRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wData = _info.GetAgentSummary(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentSummary_RollingLvRp GetAgentSummary_RollingLv(GetAgentSummary_RollingLvRt pRt) {
            GetAgentSummary_RollingLvRp _rp = new GetAgentSummary_RollingLvRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wData = _info.GetAgentSummary_RollingLv(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentFollowGroupDetailRp GetAgentFollowGroupDetail(RollsMary.Data.RequestModels.GetByAgentCodeIn pRt) {
            GetAgentFollowGroupDetailRp _rp = new GetAgentFollowGroupDetailRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentFollowGroupDetail(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentFollowGroupDetailResult>();
            }

            return _rp;
        }

        public GetAgentByAgentCodeRp GetAgentByAgentCode(GetAgentByAgentCodeRt pRt) {
            GetAgentByAgentCodeRp _rp = new GetAgentByAgentCodeRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wData = _info.GetAgentByAgentCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentAuthByCodeInRp GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt) {
            GetAgentAuthByCodeInRp _rp = new GetAgentAuthByCodeInRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentAuthByCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentSummary_AgentAuthResult>();
            }

            return _rp;
        }

        public GetCustWinLossTranListRp GetCustWinLossTranList(GetCustWinLossTranListRt pRt) {
            GetCustWinLossTranListRp _rp = new GetCustWinLossTranListRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustWinLossTranList(pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pStartDate, pRt.pEndDate, pRt.pPlayType, pRt.pChipType, pRt.pLocation, pRt.pCompNo, pRt.pCurrCode, pRt.pStartDT, pRt.pEndDT, pRt.bSort, pRt.bPageSize, pRt.bPageNum, ref _msg, pRt.pWithHiddenPlay).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.SUNERP.AgentContext.GetCustWinLossTranListResult>();
            }

            return _rp;
        }

        public GetPokerCustWinLossTranListRp GetPokerCustWinLossTranList(GetPokerCustWinLossTranListRt pRt) {
            GetPokerCustWinLossTranListRp _rp = new GetPokerCustWinLossTranListRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetPokerCustWinLossTranList(pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pStartDate, pRt.pEndDate, pRt.bSort, pRt.bPageSize, pRt.bPageNum, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetPokerCustWinLossTranListResult>();
            }

            return _rp;
        }


        public GetCustWinLossTranList_MDDRp GetCustWinLossTranList_MDD(GetCustWinLossTranList_MDDRt pRt) {
            GetCustWinLossTranList_MDDRp _rp = new GetCustWinLossTranList_MDDRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustWinLossTranList_MDD(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetCustWinLossTranList_MDDResult>();
            }

            return _rp;
        }




        public GetAgentCardInfoListRp GetAgentCardInfoList(GetAgentCardInfoListRt pRt) {
            GetAgentCardInfoListRp _rp = new GetAgentCardInfoListRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentCardInfoList(pRt.pAgentCodeIn, pRt.pCardCodeIn, pRt.pYear, pRt.pMonth, pRt.bSort, pRt.bPageSize, pRt.bPageNum, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentCardInfoResult>();
            }

            return _rp;
        }

        public GetAgentCardInfo_MDDListRp GetAgentCardInfo_MDDList(GetAgentCardInfo_MDDRt pRt) {
            GetAgentCardInfo_MDDListRp _rp = new GetAgentCardInfo_MDDListRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentCardInfo_MDDList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentCardInfo_MDDResult>();
            }

            return _rp;
        }



        public GetAgentSummary_AmountByCageRp GetAgentSummary_AmountByCage(GetAgentSummary_AmountByCageRt pRt) {
            GetAgentSummary_AmountByCageRp _rp = new GetAgentSummary_AmountByCageRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_AmountByCage(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentSummary_AmountByCageResult>();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            }

            return _rp;
        }

        public GetAgentSummary_ALLIOUTraceRp GetAgentSummary_ALLIOUTrace(GetAgentSummary_ALLIOUTraceRt pRt) {
            GetAgentSummary_ALLIOUTraceRp _rp = new GetAgentSummary_ALLIOUTraceRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_ALLIOUTrace(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentSummary_AllIOUTraceResult>();
            }

            return _rp;
        }

        public GetAgentRemarkHistoryRp GetAgentRemarkHistoryList(GetAgentRemarkHistoryRt rt) {
            GetAgentRemarkHistoryRp _rp = new GetAgentRemarkHistoryRp();
            try {
                string _msg = String.Empty;
                AgentInfo _info = new AgentInfo();

                _rp.mLst = _info.GetAgentRemarkHistoryList(rt.pAgentCodeIn, rt.pUserRid, rt.pCompNo, rt.pForFunc, rt.pLocation, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentRemarkHis", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentRemarkHis", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }

        public GetAgentRemarkHisForAgentSummay_MDDRp GetAgentRemarkHisForAgentSummay_MDD(GetAgentRemarkHisForAgentSummay_MDDRt pRt) {
            GetAgentRemarkHisForAgentSummay_MDDRp _rp = new GetAgentRemarkHisForAgentSummay_MDDRp();
            try {
                string _msg = String.Empty;
                AgentInfo _info = new AgentInfo();

                _rp.mLst = _info.GetAgentRemarkHisForAgentSummay_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "GetAgentRemarkHisForAgentSummay_MDD", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(pRt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "GetAgentRemarkHisForAgentSummay_MDD", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }


        public GetAgentSummary_AllIOUTrace_MDDRp GetAgentSummary_AllIOUTrace_MDD(GetAgentSummary_AllIOUTrace_MDDRt pRt) {
            GetAgentSummary_AllIOUTrace_MDDRp _rp = new GetAgentSummary_AllIOUTrace_MDDRp();
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_AllIOUTrace_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentSummary_AllIOUTrace_MDDResult>();
            }

            return _rp;
        }

        public GetAgentCreditTran_MDDRp GetAgentCreditTran_MDDList(GetAgentCreditTran_MDDRt pRt) {
            GetAgentCreditTran_MDDRp _rp = new GetAgentCreditTran_MDDRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentCreditTran_MDDList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentCreditTran_MDDResult>();
            }

            return _rp;
        }

        #region AgentRemark

        public GetAgentRemarkHisLstRp GetAgentRemarkHisLst(GetAgentRemarkHisLstRt rt) {
            GetAgentRemarkHisLstRp _rp = new GetAgentRemarkHisLstRp();
            try {
                string _msg = String.Empty;
                AgentInfo _info = new AgentInfo();

                _rp.mLst = _info.GetAgentRemarkHisLst(rt, ref _msg); ;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentRemarkHis", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentRemarkHis", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }

        public GetAgentRemark_ByRowIDRp GetAgentRemark_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetAgentRemark_ByRowIDRp _rp = new GetAgentRemark_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentRemark_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetActionUpdateTelRequestAgentRp SetActionUpdateTelRequestAgent(SetActionUpdateTelRequestAgentRt pRt) {
            SetActionUpdateTelRequestAgentRp _rp = new SetActionUpdateTelRequestAgentRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                AgentInfo _info = new AgentInfo();
                _info.SetActionUpdateTelRequestAgent(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetAgentRemark(SetAgentRemarkRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                AgentInfo _info = new AgentInfo();
                _rtn.ReturnRowID = _info.SetAgentRemark(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _rtn;
        }

        #endregion AgentRemark

        #region AgentLst

        public GetAgentLst_ByRowIDRp GetAgentLst_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetAgentLst_ByRowIDRp _rp = new GetAgentLst_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentLst_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgent_ByKeyRp GetAgent_ByKey(GetAgentByKeyRt pRt) {
            GetAgent_ByKeyRp _rp = new GetAgent_ByKeyRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wResult = _info.GetAgent_ByKey(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetAgent_ByFollowRp GetAgent_ByFollow(GetAgent_ByFollowRt pRt) {
            GetAgent_ByFollowRp _rp = new GetAgent_ByFollowRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wResult = _info.GetAgent_ByFollow(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public SetAgentRp SetAgent(SetAgentRt pRt) {
            SetAgentRp _rp = new SetAgentRp();
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wResult = _info.SetAgent(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.wResult = null;
                if (_ex.Message == _msg) {
                    _rp.msg = _msg;
                } else {
                    _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                }
            }

            return _rp;
        }

        #endregion AgentLst

        #region "Customer"

        public GetCustomerLstRp GetCustomerLst(GetCustomerLstRt pRt) {
            GetCustomerLstRp _rp = new GetCustomerLstRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustomerLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCustomerFilterRp GetCustomerFilter(GetCustomerLstRt pRt) {
            GetCustomerFilterRp _rp = new GetCustomerFilterRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustomerFilter(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCustomer_ByRowIDRp GetCustomer_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCustomer_ByRowIDRp _rp = new GetCustomer_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustomer_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetCustomer(SetCustomerRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                AgentInfo _info = new AgentInfo();
                _rtn.ReturnRowID = _info.SetCustomer(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _rtn;
        }

        public GetCustomerAgentCodeInRp GetCustomerAgentCodeIn(GetCustomerAgentCodeInRt pRt) {
            GetCustomerAgentCodeInRp _rp = new GetCustomerAgentCodeInRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustomerAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }
        public GetCustomerAgentCodeIn_MDDRp GetCustomerAgentCodeIn_MDD(GetCustomerAgentCodeIn_MDDRt pRt) {
            GetCustomerAgentCodeIn_MDDRp _rp = new GetCustomerAgentCodeIn_MDDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustomerAgentCodeIn_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }


        public SetCustomerMergerRp SetCustomerMerger(SetCustomerMergerRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            SetCustomerMergerRp _rtn = new SetCustomerMergerRp();

            try {
                AgentInfo _info = new AgentInfo();
                _rtn.rtn = _info.SetCustomerMerger(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.rtn = 0;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rtn;
        }

        public GetChkDuplicateCustomerRp GetChkDuplicateCustomer(GetChkDuplicateCustomerRt pRt) {
            GetChkDuplicateCustomerRp _rp = new GetChkDuplicateCustomerRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wRecordCount = _info.GetChkDuplicateCustomer(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRecordCount = 0;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCheckAllCustomerRp GetCheckAllCustomer(GetCheckAllCustomerRt pRt) {
            GetCheckAllCustomerRp _rp = new GetCheckAllCustomerRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wRecordCount = _info.GetCheckAllCustomer(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRecordCount = 0;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCustomerUC_AgentRp GetCustomerUC(GetCustomerUC_AgentRt pRt) {
            GetCustomerUC_AgentRp _rp = new GetCustomerUC_AgentRp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wCustomerLst = _info.GetCustomer_UserControl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wCustomerLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wCustomerLst = null;
            }

            return _rp;
        }

        public GetAgentRoveCntByAgentCodeInRp GetAgentRoveCntByAgentCodeIn(GetAgentRoveCntByAgentCodeInRt pRt) {
            GetAgentRoveCntByAgentCodeInRp _rp = new GetAgentRoveCntByAgentCodeInRp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.pCount = _info.GetAgentRoveCntByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.pCount = 0;
            }

            return _rp;
        }

        #endregion "Customer"

        #region "AgentRove"

        public GetAgentRoveListRp GetAgentRoveList(GetAgentRoveListRt pRt) {
            GetAgentRoveListRp _rp = new GetAgentRoveListRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentRoveList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentRove_ByRowIDRp GetAgentRove_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetAgentRove_ByRowIDRp _rp = new GetAgentRove_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentRove_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetAgentRove(SetAgentRoveRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                AgentInfo _info = new AgentInfo();
                _rtn.ReturnRowID = _info.SetAgentRove(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        public GetAgentRoveSameCodeRp GetAgentRoveSameCode(GetAgentRoveSameCodeRt pRt) {
            GetAgentRoveSameCodeRp _rp = new GetAgentRoveSameCodeRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentRoveSameCode(pRt.pAgentCodeOld, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        #endregion "AgentRove"

        #region "RoveTran"

        public GetRoveTranListRp GetRoveTranList(GetRoveTranListRt pRt) {
            GetRoveTranListRp _rp = new GetRoveTranListRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRoveTranList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRoveTran_ByRowIDRp GetRoveTran_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetRoveTran_ByRowIDRp _rp = new GetRoveTran_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRoveTran_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetRoveTran(SetRoveTranRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                AgentInfo _info = new AgentInfo();
                _rtn.ReturnRowID = _info.SetRoveTran(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        #endregion "RoveTran"

        public GetNewAgentCodeListRp GetNewAgentCodeList(GetNewAgentCodeListRt pRt) {
            GetNewAgentCodeListRp _rp = new GetNewAgentCodeListRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetNewAgentCodeList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentListRp GetAgentList(GetAgentListRt pRt) {
            GetAgentListRp _rp = new GetAgentListRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        #region Comment

        //public CreateAgentRp CreateAgent(CreateAgentRt rt) {
        //    CreateAgentRp _rp = new CreateAgentRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);
        //        string _msg = String.Empty;
        //        int? _rtn = -1;
        //        AgentInfo _info = new AgentInfo();
        //        var _return = _info.CreateAgent(rt.pAgent, rt, ref _rtn, ref _msg);
        //        _rp.mLst = _return;
        //        _rp.msg = DaoFactory.Instance.ReturnSuccessMsg(_rtn ?? -1, _msg);
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateAgent", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateAgent", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public OnlyMsgRp UpdateAgent(CreateAgentRt rt) {
        //    OnlyMsgRp _rp = new OnlyMsgRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);
        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        var _result = _info.UpdateAgent(rt.bMainCompNo ?? 0, "U", rt.pAgent, rt, ref _msg);
        //        _rp.msg = DaoFactory.Instance.ReturnSuccessMsg(_result, _msg);
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_UpdateAgent", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_UpdateAgent", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public OnlyMsgRp DeleteAgent(CreateAgentRt rt) {
        //    OnlyMsgRp _rp = new OnlyMsgRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);
        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        var _result = _info.UpdateAgent(rt.bMainCompNo ?? 0, "D", rt.pAgent, rt, ref _msg);
        //        _rp.msg = DaoFactory.Instance.ReturnSuccessMsg(_result, _msg);
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_DeleteAgent", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_DeleteAgent", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        //public GetAgentExistsRp GetAgentExists(GetAgentExistsRt rt) {
        //    GetAgentExistsRp _rp = new GetAgentExistsRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        List<spqGetAgentExistsResult> _value = _info.GetAgentExists(rt, ref _msg);
        //        _msg = ResultMsg.OK.ToString();
        //        _rp.mLst = _value;
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentExists", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentExists", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }

        //    return _rp;
        //}

        //public GetMAgentSameCodeRp GetMAgentSameCode(GetMAgentSameCodeRt rt) {
        //    GetMAgentSameCodeRp _rp = new GetMAgentSameCodeRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        List<mAgent> _value = _info.GetMAgentSameCode(rt.pAgentCode, rt.pAgentCode_Old, rt, ref _msg);
        //        _msg = ResultMsg.OK.ToString();
        //        _rp.mLst = _value;
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetMAgentSameCode", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetMAgentSameCode", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetAgentAnyTranRp GetAgentAnyTran(GetAgentAnyTranRt rt) {
        //    GetAgentAnyTranRp _rp = new GetAgentAnyTranRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        var _value = _info.GetAgentAnyTran(rt.pAgentCodeIn, rt.pIsBalanceMode, rt, ref _msg);
        //        _msg = ResultMsg.OK.ToString();
        //        _rp.mLst = _value;
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentAnyTran", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentAnyTran", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetMAgentRp GetMAgent(GetMAgentRt rt) {
        //    GetMAgentRp _rp = new GetMAgentRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        var _value = _info.GetMAgent(rt.pRowId, rt, ref _msg);
        //        _msg = ResultMsg.OK.ToString();
        //        _rp.mAgent = _value;
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetMAgent", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mAgent = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetMAgent", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mAgent = null;
        //    }
        //    return _rp;
        //}
        //public GetAgentLstRp GetAgentLst(AgentRt rt) {
        //    GetAgentLstRp _rp = new GetAgentLstRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);
        //        System.Diagnostics.Debug.WriteLine(string.Format("@rt={0}", JsonConvert.SerializeObject(rt)));
        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        List<spqGetVwAgentResult> _value = _info.GetAgentList(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (_value != null && _value.Count > 0)
        //            _rp.wRecordCount = _value.FirstOrDefault().wRecordCount;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetLevelSetRp GetLevelSet(OnlyBaseRt rt) {
        //    GetLevelSetRp _rp = new GetLevelSetRp();
        //    try {
        //        //Utils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        List<vwLevelSet> _value = _info.GetLevelSet(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetLevelSetRp", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetLevelSetRp", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}

        //public GetAgentLangLstRp GetAgentLangLst(OnlyBaseRt rt) {
        //    GetAgentLangLstRp _rp = new GetAgentLangLstRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        List<mAgentLang> _value = _info.GetAgentLangLst(rt, ref _msg);
        //        _msg = DaoFactory.Instance.ReturnSuccessMsg(0, _msg);
        //        _rp.mLst = _value;
        //        if (!_msg.Equals(ResultMsg.OK.ToString())) {
        //            _rp.mLst = null;
        //        }
        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentLangLst", _re, _exParam);
        //        _rp.msg = _re.Message;
        //        _rp.mLst = null;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentLangLst", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //        _rp.mLst = null;
        //    }
        //    return _rp;
        //}
        //public OnlyMsgRp CreateUpdAgentRemarkHis(CreateUpdAgentRemarkHisRt rt) {
        //    OnlyMsgRp _rp = new OnlyMsgRp();
        //    try {
        //        AcsUtils.UpdateLoginToken(rt.bUsrId, rt.bIp, rt.bToken);

        //        string _msg = String.Empty;
        //        AgentInfo _info = new AgentInfo();
        //        var _value = _info.InsUpdAgentRemarkHis(rt.pAgentRemarkHis, rt.bMainCompNo, rt, ref _msg);
        //        if (_value) {
        //            _msg = ResultMsg.OK.ToString();
        //        }

        //        _rp.msg = _msg;
        //    }
        //    catch (RequestException _re) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //        if (string.IsNullOrWhiteSpace(_re.errorLog))
        //            _exParam += ",@ip=" + _re.errorLog;
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdAgentRemarkHis", _re, _exParam);
        //        _rp.msg = _re.Message;
        //    }
        //    catch (Exception _ex) {
        //        string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
        //       AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_CreateUpdAgentRemarkHis", _ex, _exParam);
        //        _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
        //        _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
        //    }
        //    return _rp;
        //}

        #endregion Comment

        public GetAgentAnyTranRp GetAgentAnyTran(GetAgentAnyTranRt pRt) {
            GetAgentAnyTranRp _rp = new GetAgentAnyTranRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                bool bIsOperateNewDbFlow = _info.IsOperateNewDbFlow();
                _rp.wResult = _info.GetAgentAnyTran(pRt.pAgentCodeIn, pRt.pIsBalanceMode, bIsOperateNewDbFlow, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentLangRp GetAgentLang(RollsMary.Data.RequestModels.OnlyBaseRt pRt) {
            GetAgentLangRp _rp = new GetAgentLangRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentLang(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentExistsRp GetAgentExists(GetAgentExistsRt pRt) {
            GetAgentExistsRp _rp = new GetAgentExistsRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentExists(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSameCodeRp GetAgentSameCode(GetAgentSameCodeRt pRt) {
            GetAgentSameCodeRp _rp = new GetAgentSameCodeRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSameCode(pRt.pAgentCode, pRt.pAgentCodeOld, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetEliteCustInfoRp GetEliteCustInfo(GetEliteCustInfoRt pRt) {
            GetEliteCustInfoRp _rp = new GetEliteCustInfoRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetEliteCustInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt) {
            RollsMary.Wcf.ResponseModels.GenAccessTokenRp _rp = new RollsMary.Wcf.ResponseModels.GenAccessTokenRp();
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
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "AgentService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp ActiveRpt(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp _rp = new RollsMary.Wcf.ResponseModels.Report.GetActiveRptRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetActiveReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "AgentService_ActiveRpt", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "AgentService_ActiveRpt", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public RollsMary.Wcf.ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            RollsMary.Wcf.ResponseModels.Report.GetExcelExportRp _rp = new RollsMary.Wcf.ResponseModels.Report.GetExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "AgentService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "AgentService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        #region AgentSummary Credit

        public GetAgentSummary_UpLvInfoRp GetAgentSummary_UpLvInfo(GetAgentSummary_UpLvInfoRt pRt) {
            GetAgentSummary_UpLvInfoRp _rp = new GetAgentSummary_UpLvInfoRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_UpLvInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummaryCredit_UpLvlRp GetAgentSummaryCredit_UpLvl(GetAgentSummary_CreditRt pRt) {
            GetAgentSummaryCredit_UpLvlRp _rp = new GetAgentSummaryCredit_UpLvlRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_UpLvl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummaryCredit_UpLvl_DtlRp GetAgentSummaryCredit_UpLvl_Dtl(GetAgentSummary_CreditRt pRt) {
            GetAgentSummaryCredit_UpLvl_DtlRp _rp = new GetAgentSummaryCredit_UpLvl_DtlRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_UpLvl_Dtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummaryCredit_UpLvl_AgentLevelRp GetAgentSummaryCredit_UpLvl_AgentLevel(GetAgentSummary_CreditRt pRt) {
            GetAgentSummaryCredit_UpLvl_AgentLevelRp _rp = new GetAgentSummaryCredit_UpLvl_AgentLevelRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_UpLvl_AgentLevel(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetMonthlyInterestRp GetMonthlyInterest(GetMonthlyInterestRt pRt) {
            GetMonthlyInterestRp _rp = new GetMonthlyInterestRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetMonthlyInterest(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt) {
            GetAgentCapitalRp _rp = new GetAgentCapitalRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentCapital(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentCredit_AgentSummaryRp GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt) {
            GetAgentCredit_AgentSummaryRp _rp = new GetAgentCredit_AgentSummaryRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentCredit_AgentSummary(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCapitalTranDtlRp GetCapitalTranDtl(GetCapitalTranDtlRt pRt) {
            GetCapitalTranDtlRp _rp = new GetCapitalTranDtlRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCapitalTranDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        #endregion AgentSummary Credit

        #region AgentSummary RollingAmt

        public GetAgentSummary_RollingAmtRp GetAgentSummary_RollingAmt(GetAgentSummary_RollingAmtRt pRt) {
            GetAgentSummary_RollingAmtRp _rp = new GetAgentSummary_RollingAmtRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_RollingAmt(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentSummary_RollingAmtResult>();
            }

            return _rp;
        }

        public GetAgentSummary_RollingAmtDtlRp GetAgentSummary_RollingAmtDtl(GetAgentSummary_RollingAmtDtlRt pRt) {
            GetAgentSummary_RollingAmtDtlRp _rp = new GetAgentSummary_RollingAmtDtlRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_RollingAmtDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentSummary_RollingAmtDtlResult>();
            }

            return _rp;
        }

        #endregion AgentSummary RollingAmt

        #region "AgentSummary_CompAll 集團概況"

        public GetAgentSummary_AmountByCurrCodeRp GetAgentSummary_AmountByCurrCode(GetAgentSummary_AmountByCurrCodeRt pRt) {
            GetAgentSummary_AmountByCurrCodeRp _rp = new GetAgentSummary_AmountByCurrCodeRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_AmountByCurrCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_BAmountByCurrCodeRp GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt) {
            GetAgentSummary_BAmountByCurrCodeRp _rp = new GetAgentSummary_BAmountByCurrCodeRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_BAmountByCurrCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_HoldChipAmtByCurrCodeRp GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt) {
            GetAgentSummary_HoldChipAmtByCurrCodeRp _rp = new GetAgentSummary_HoldChipAmtByCurrCodeRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_HoldChipAmtByCurrCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetChipTranRp GetChipTran(GetChipTranRt pRt) {
            GetChipTranRp _rp = new GetChipTranRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetChipTran(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_ChipTran_DtlRp GetAgentSummary_ChipTran_Dtl(GetAgentSummary_ChipTran_DtlRt pRt) {
            GetAgentSummary_ChipTran_DtlRp _rp = new GetAgentSummary_ChipTran_DtlRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_ChipTran_Dtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetIOUPenalty_Grp_AgentRp GetIOUPenalty_Grp_Agent(GetIOUPenalty_Grp_AgentRt pRt) {
            GetIOUPenalty_Grp_AgentRp _rp = new GetIOUPenalty_Grp_AgentRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetIOUPenalty_Grp_Agent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetIOUPenalty_Grp_AgentTypeRp GetIOUPenalty_Grp_AgentType(GetIOUPenalty_Grp_AgentTypeRt pRt) {
            GetIOUPenalty_Grp_AgentTypeRp _rp = new GetIOUPenalty_Grp_AgentTypeRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetIOUPenalty_Grp_AgentType(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetIOUPenalty_ByMTypeRp GetIOUPenalty_ByMType(GetIOUPenalty_ByMTypeRt pRt) {
            GetIOUPenalty_ByMTypeRp _rp = new GetIOUPenalty_ByMTypeRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetIOUPenalty_ByMType(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetExpTranByAgentCageRp GetExpTranByAgentCage(GetExpTranByAgentCageRt pRt) {
            GetExpTranByAgentCageRp _rp = new GetExpTranByAgentCageRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetExpTranByAgentCage(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetExpTranSummaryByAgentCageRp GetExpTranSummaryByAgentCage(GetExpTranSummaryByAgentCageRt pRt) {
            GetExpTranSummaryByAgentCageRp _rp = new GetExpTranSummaryByAgentCageRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetExpTranSummaryByAgentCage(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetExpTran_DtlRp GetExpTran_Dtl(GetExpTran_DtlRt pRt) {
            GetExpTran_DtlRp _rp = new GetExpTran_DtlRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetExpTran_Dtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCapitalTran_StoreRp GetCapitalTran_Store(GetCapitalTran_StoreRt pRt) {
            GetCapitalTran_StoreRp _rp = new GetCapitalTran_StoreRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCapitalTran_Store(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_CapitalTran_DtlRp GetAgentSummary_CapitalTran_Dtl(GetAgentSummary_CapitalTran_DtlRt pRt) {
            GetAgentSummary_CapitalTran_DtlRp _rp = new GetAgentSummary_CapitalTran_DtlRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_CapitalTran_Dtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_IOUStatusDtl2Rp GetAgentSummary_IOUStatusDtl2(GetAgentSummary_IOUStatusDtl2Rt pRt) {
            GetAgentSummary_IOUStatusDtl2Rp _rp = new GetAgentSummary_IOUStatusDtl2Rp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_IOUStatusDtl2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRollChkSum_ByCurrCodeRp GetRollChkSum_ByCurrCode(GetRollChkSum_ByCurrCodeRt pRt) {
            GetRollChkSum_ByCurrCodeRp _rp = new GetRollChkSum_ByCurrCodeRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRollChkSum_ByCurrCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRollChkSum_ByCurrCode_InstantRp GetRollChkSum_ByCurrCode_Instant(GetRollChkSum_ByCurrCode_InstantRt pRt) {
            GetRollChkSum_ByCurrCode_InstantRp _rp = new GetRollChkSum_ByCurrCode_InstantRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRollChkSum_ByCurrCode_Instant(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        #endregion "AgentSummary_CompAll 集團概況"

        public GetBFExpenseRp GetBFExpense(GetBFExpenseRt pRt) {
            GetBFExpenseRp _rp = new GetBFExpenseRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetBFExpense(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetBFExpenseWithCurrCodeRp GetBFExpenseWithCurrCode(GetBFExpenseWithCurrCodeRt pRt) {
            GetBFExpenseWithCurrCodeRp _rp = new GetBFExpenseWithCurrCodeRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetBFExpenseWithCurrCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetExpenseDtl_BFRp GetExpenseDtl_BF(GetExpenseDtl_BFRt pRt) {
            GetExpenseDtl_BFRp _rp = new GetExpenseDtl_BFRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetExpenseDtl_BF(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetExpenseDtl_EXPRp GetExpenseDtl_EXP(GetExpenseDtl_EXPRt pRt) {
            GetExpenseDtl_EXPRp _rp = new GetExpenseDtl_EXPRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetExpenseDtl_EXP(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetExpenseDtl_CurrMTHRp GetExpenseDtl_CurrMTH(GetExpenseDtl_CurrMTHRt pRt) {
            GetExpenseDtl_CurrMTHRp _rp = new GetExpenseDtl_CurrMTHRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetExpenseDtl_CurrMTH(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }



        public GetUsrSMSGroupSetRp GetUsrSMSGroupSet(GetUsrSMSRt pRt) {
            GetUsrSMSGroupSetRp _rp = new GetUsrSMSGroupSetRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetUsrSMSGroupSet(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetUsrSMSTel_ByAgentCodeInRp GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSRt pRt) {
            GetUsrSMSTel_ByAgentCodeInRp _rp = new GetUsrSMSTel_ByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetUsrSMSTel_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetUsrSMSTel_ByUserRp GetUsrSMSTel_ByUser(GetUsrSMSRt pRt) {
            GetUsrSMSTel_ByUserRp _rp = new GetUsrSMSTel_ByUserRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetUsrSMSTel_ByUser(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetDocumentByRefRidRp GetDocumentByRefRid(GetDocumentByRefRidRt pRt) {
            GetDocumentByRefRidRp _rp = new GetDocumentByRefRidRp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetDocumentByRefRid(pRt);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRollingByYearMthRp GetRollingByYearMth(GetRollingByYearMthRt pRt) {
            GetRollingByYearMthRp _rp = new GetRollingByYearMthRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRollingByYearMth(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetDocument_AgentRp SetDocument_Agent(SetDocument_AgentRt pRt) {
            SetDocument_AgentRp _rp = new SetDocument_AgentRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.SetDocument(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetDocument_AgentRp SetDocumentWithAgentContract_Agent(SetDocumentWithAgentContractRt pRt) {
            SetDocument_AgentRp _rp = new SetDocument_AgentRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.SetDocumentWithAgentContract(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentCredit_AgentCodeInRp GetAgentCredit_AgentCodeIn(GetAgentByCodeInRt pRt) {
            GetAgentCredit_AgentCodeInRp _rp = new GetAgentCredit_AgentCodeInRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentCredit_AgentCodeIn(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetJunketLstRp GetJunketLst() {
            GetJunketLstRp _rp = new GetJunketLstRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetJunketLst(ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetAgentJunketRp GetAgentJunket(GetByAgentCodeIn pRt) {
            GetAgentJunketRp _rp = new GetAgentJunketRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentJunket(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetAgentJunketSalesRp GetAgentJunketSales(GetByAgentCodeIn pRt) {
            GetAgentJunketSalesRp _rp = new GetAgentJunketSalesRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentJunketSales(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetAgentJunket_ByRowIDRp GetAgentJunket_ByRowID(GetByRowIdRt pRt) {
            GetAgentJunket_ByRowIDRp _rp = new GetAgentJunket_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wResult = _info.GetAgentJunket_ByRowID(pRt, ref _msg).FirstOrDefault();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wResult = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetAgentJunketSales_ByRowIDRp GetAgentJunketSales_ByRowID(GetByRowIdRt pRt) {
            GetAgentJunketSales_ByRowIDRp _rp = new GetAgentJunketSales_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wResult = _info.GetAgentJunketSales_ByRowID(pRt, ref _msg).FirstOrDefault();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wResult = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetAgentJunket(SetAgentJunketRt pRt) {
            ResponseModels.SetBaseRp _rp = new ResponseModels.SetBaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.ReturnRowID = _info.SetAgentJunket(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = 0;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetAgentJunketSales(SetAgentJunketSalesRt pRt) {
            ResponseModels.SetBaseRp _rp = new ResponseModels.SetBaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.ReturnRowID = _info.SetAgentJunketSales(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = 0;
            }

            return _rp;
        }

        public GetAgentSummary_CustomerByAgentCodeRp GetAgentSummary_CustomerByAgentCode(GetAgentSummary_CustomerByAgentCodeRt pRt) {
            GetAgentSummary_CustomerByAgentCodeRp _rp = new GetAgentSummary_CustomerByAgentCodeRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_CustomerByAgentCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_PaymentSolutionRp GetAgentSummary_PaymentSolution(GetAgentSummary_PaymentSolutionRt pRt) {
            GetAgentSummary_PaymentSolutionRp _rp = new GetAgentSummary_PaymentSolutionRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_PaymentSolution(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_PaymentSolutionDtlRp GetAgentSummary_PaymentSolutionDtl(GetAgentSummary_PaymentSolutionDtlRt pRt) {
            GetAgentSummary_PaymentSolutionDtlRp _rp = new GetAgentSummary_PaymentSolutionDtlRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_PaymentSolutionDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_TripPointRp GetAgentSummary_TripPoint(GetAgentSummary_TripPointRt pRt) {
            GetAgentSummary_TripPointRp _rp = new GetAgentSummary_TripPointRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_TripPoint(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentCompanyStoreCardRp GetAgentCompanyStoreCard(GetAgentCompanyStoreCardRt pRt) {
            GetAgentCompanyStoreCardRp _rp = new GetAgentCompanyStoreCardRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentCompanyStoreCard(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentExpCreditRp GetAgentExpCredit(GetAgentExpCreditRt pRt) {
            GetAgentExpCreditRp _rp = new GetAgentExpCreditRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentExpCredit(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }
        //2019-10-18 OP#34202 Add消費總額度
        public GetAgentPointExpCreditRp GetAgentPointExpCredit(GetAgentPointExpCreditRt pRt) {
            GetAgentPointExpCreditRp _rp = new GetAgentPointExpCreditRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentPointExpCredit(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetDLAgentExpCreditRp GetDLAgentExpCredit(GetDLAgentExpCreditRt pRt) {
            GetDLAgentExpCreditRp _rp = new GetDLAgentExpCreditRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetDLAgentExpCredit(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentExtByAgentCodeInRp GetAgentExtByAgentCodeIn(GetAgentExtByAgentCodeInRt pRt) {
            GetAgentExtByAgentCodeInRp _rp = new GetAgentExtByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentExtByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public string SetAgentExpCredit(SetAgentExpCreditRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            long? _RecRowID = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn = _info.SetAgentExpCredit(pRt, ref _RecRowID, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public string SetAgentExt(SetAgentExtRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            long? _RecRowID = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn = _info.SetAgentExt(pRt, ref _RecRowID, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetBTM_Api_EmptyCardRp GetBTM_Api_EmptyCard(GetBTM_Api_EmptyCardRt pRt) {
            //string _rtn = string.Empty;
            GetBTM_Api_EmptyCardRp _resObj = new GetBTM_Api_EmptyCardRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _resObj.wData = _info.GetBTM_Api_EmptyCard(pRt, ref _msg);
                //_resObj = JsonConvert.DeserializeObject<GetBTM_Api_EmptyCardRp>(_rtn);
                //if (_resObj.ResponseCode.Contains("1"))
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _resObj;
        }

        public string GetBTM_Api_CreateCard(GetBTM_Api_CreateCardRt pRt) {
            string _rtn = string.Empty;
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn = _info.GetBTM_Api_CreateCard(pRt, ref _msg);
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public string SetNegativeStoreSendEmail(SetNegativeStoreSendEmailRt pRt) {
            string _msg = "OK";
            try {
                AgentInfo _info = new AgentInfo();
                _info.SetNegativeStoreSendEmail(pRt, ref _msg);
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _msg;
        }

        //#region "SMS"
        //public SetSMSAgentWelcomeRp SetSMSAgentWelcome(SetSMSAgentWelcomeRt pRt) {
        //    SetSMSAgentWelcomeRp _rp = new SetSMSAgentWelcomeRp();
        //    string _msg = string.Empty;
        //    try {
        //        AgentInfo _info = new AgentInfo();
        //        _rp.wLst = _info.SetSMSAgentWelcome(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //        _rp.wRecordCount = _rp.wLst.Count();
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wRecordCount = 0;
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}
        //#endregion "SMS"

        public GetAgentSummary_RollingAmtByCompRp GetAgentSummary_RollingAmtByComp(GetAgentSummary_RollingAmtByCompRt pRt) {
            GetAgentSummary_RollingAmtByCompRp _rp = new GetAgentSummary_RollingAmtByCompRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_RollingAmtByComp(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_RollingAmtByComp_InstantRp GetAgentSummary_RollingAmtByComp_Instant(GetAgentSummary_RollingAmtByComp_InstantRt pRt) {
            GetAgentSummary_RollingAmtByComp_InstantRp _rp = new GetAgentSummary_RollingAmtByComp_InstantRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_RollingAmtByComp_Instant(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetChipTranByCompRp GetChipTranByComp(GetChipTranByCompRt pRt) {
            GetChipTranByCompRp _rp = new GetChipTranByCompRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetChipTranByComp(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_MthInterestByCompRp GetAgentSummary_MthInterestByComp(GetAgentSummary_MthInterestByCompRt pRt) {
            GetAgentSummary_MthInterestByCompRp _rp = new GetAgentSummary_MthInterestByCompRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_MthInterestByComp(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCapitalTranDtl_ByCompRp GetCapitalTranDtl_ByComp(GetCapitalTranDtl_ByCompRt pRt) {
            GetCapitalTranDtl_ByCompRp _rp = new GetCapitalTranDtl_ByCompRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCapitalTranDtl_ByComp(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentCommDrinkDtl_AgentRp GetAgentCommDrinkDtl_Agent(GetAgentCommDrinkDtl_AgentRt pRt) {
            GetAgentCommDrinkDtl_AgentRp _rp = new GetAgentCommDrinkDtl_AgentRp();
            string _msg = string.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentCommDrinkDtl_Agent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCreditControlLabelDisplay_ByAgentCodeInRp GetCreditControlLabelDisplay_ByAgentCodeIn(GetCreditControlLabelDisplay_ByAgentCodeInRt pRt) {
            GetCreditControlLabelDisplay_ByAgentCodeInRp _rp = new GetCreditControlLabelDisplay_ByAgentCodeInRp();
            string _msg = string.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCreditControlLabelDisplay_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentTypeRatioRp GetAgentTypeRatio(GetAgentTypeRatioRt pRt) {
            GetAgentTypeRatioRp _rp = new GetAgentTypeRatioRp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentTypeRatio(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentTypeRatioV2Rp GetAgentTypeRatioV2(GetAgentTypeRatioV2Rt pRt) {
            GetAgentTypeRatioV2Rp _rp = new GetAgentTypeRatioV2Rp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentTypeRatioV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentSummary_CreditRollRatioRp GetAgentSummary_CreditRollRatio(GetAgentSummary_CreditRollRatioRt pRt) {
            GetAgentSummary_CreditRollRatioRp _rp = new GetAgentSummary_CreditRollRatioRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_CreditRollRatio(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetLargeSizeImagesRp GetLargeSizeImages() {
            GetLargeSizeImagesRp _rp = new GetLargeSizeImagesRp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetLargeSizeImages();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRt pRt) {
            GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp _rp = new GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp();
            string _msg = string.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_MDBossRp GetAgentSummary_MDBoss(GetAgentSummary_MDBossRt pRt) {
            GetAgentSummary_MDBossRp _rp = new GetAgentSummary_MDBossRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_MDBoss(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetQuestByAgentCodeInRp GetQuestByAgentCodeIn(GetQuestByAgentCodeInRt pRt) {
            GetQuestByAgentCodeInRp _rp = new GetQuestByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetQuestByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRoveListRp GetRoveList(GetRoveListRt pRt) {
            GetRoveListRp _rp = new GetRoveListRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRoveList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRoveDtlListRp GetRoveDtlList(GetRoveDtlListRt pRt) {
            GetRoveDtlListRp _rp = new GetRoveDtlListRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRoveDtlList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetRoveRp SetRove(SetRoveRt pRt) {
            string _msg = String.Empty;
            SetRoveRp _rtn = new SetRoveRp();

            try {
                AgentInfo _info = new AgentInfo();
                _info.SetRove(pRt, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wResult = null;
            }

            return _rtn;
        }

        public GetAgentFollowRp GetAgentFollow(GetAgentFollowRt pRt) {
            GetAgentFollowRp _rp = new GetAgentFollowRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentFollow(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentFollowDtlRp GetAgentFollowDtl(GetAgentFollowDtlRt pRt) {
            GetAgentFollowDtlRp _rp = new GetAgentFollowDtlRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentFollowDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentFollowDtl_ByAgentCodeInRp GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt) {
            GetAgentFollowDtl_ByAgentCodeInRp _rp = new GetAgentFollowDtl_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentFollowDtl_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetStaffFollowDtlRp GetStaffFollowDtl(GetStaffFollowDtlRt pRt) {
            GetStaffFollowDtlRp _rp = new GetStaffFollowDtlRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetStaffFollowDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetStaffFollowLstRp GetStaffFollowLst(GetStaffFollowLstRt pRt) {
            GetStaffFollowLstRp _rp = new GetStaffFollowLstRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetStaffFollowLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeamList_AgentRp GetTeamList_Agent(GetTeamList_AgentRt pRt) {
            GetTeamList_AgentRp _rp = new GetTeamList_AgentRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetTeamList_Agent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeamMemberListByAgentRp GetTeamMemberListByAgent(GetTeamMemberListByAgentRt pRt) {
            GetTeamMemberListByAgentRp _rp = new GetTeamMemberListByAgentRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetTeamMemberListByAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTeamMemberList_AgentRp GetTeamMemberList_Agent(GetTeamMemberList_AgentRt pRt) {
            GetTeamMemberList_AgentRp _rp = new GetTeamMemberList_AgentRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetTeamMemberList_Agent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetAgentFollowInfoRp SetAgentFollowInfo(SetAgentFollowInfoRt pRt) {
            SetAgentFollowInfoRp _rtn = new SetAgentFollowInfoRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wResult = _info.SetAgentFollowInfo(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wResult = null;
            }
            return _rtn;
        }

        public SetStaffFollowInfoRp SetStaffAgentFollow(SetStaffFollowInfoRt pRt) {
            SetStaffFollowInfoRp _rtn = new SetStaffFollowInfoRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wResult = _info.SetStaffAgentFollow(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wResult = null;
            }
            return _rtn;
        }

        #region "CustBlackList"

        public GetCustBlackListListRp GetCustBlackListList(GetCustBlackListListRt pRt) {
            GetCustBlackListListRp _rp = new GetCustBlackListListRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustBlackListList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCustBlackList_ByRowIDRp GetCustBlackList_ByRowId(GetByRowIdRt pRt) {
            GetCustBlackList_ByRowIDRp _rp = new GetCustBlackList_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustBlackList_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetBaseRp SetCustBlackList(SetCustBlackListRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                AgentInfo _info = new AgentInfo();
                _rtn.ReturnRowID = _info.SetCustBlackList(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }
        #endregion

        public MergeRoveTranRp MergeRoveTran(MergeRoveTranRt pRt) {
            MergeRoveTranRp _rtn = new MergeRoveTranRp();
            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.RowID = _info.MergeRoveTran(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.RowID = -1;
            }
            return _rtn;
        }

        public GetRoveCountryMappingRp GetRoveCountryMapping() {
            GetRoveCountryMappingRp _rp = new GetRoveCountryMappingRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRoveCountryMapping(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCreditControlAgentRp GetCreditControlAgent(GetCreditControlAgentRt pRt) {
            GetCreditControlAgentRp _rp = new GetCreditControlAgentRp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCreditControlAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentContactRp GetAgentContact(GetAgentContactRt pRt) {
            GetAgentContactRp _rp = new GetAgentContactRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentContact(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetAgentContact(SetAgentContactRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            long? _RecRowID = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn = _info.SetAgentContact(pRt, ref _RecRowID, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetAgentRemarkHis_ByUsrRIDRp GetAgentRemarkHis_ByUsrRID(GetAgentRemarkHis_ByUsrRIDRt rt) {
            GetAgentRemarkHis_ByUsrRIDRp _rp = new GetAgentRemarkHis_ByUsrRIDRp();
            try {
                string _msg = String.Empty;
                AgentInfo _info = new AgentInfo();

                _rp.mLst = _info.GetAgentRemarkHis_ByUsrRID(rt, ref _msg); ;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "GetAgentRemarkHis_ByUsrRId", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "GetAgentRemarkHis_ByUsrRId", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }

        public GetCustomerChipTranInfoRp GetCustomerChipTranInfo(GetCustomerChipTranInfoRt pRt) {
            GetCustomerChipTranInfoRp _rp = new GetCustomerChipTranInfoRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustomerChipTranInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomerBalChipTranDtlRp GetCustomerBalChipTranDtl(GetCustomerBalChipTranDtlRt pRt) {
            GetCustomerBalChipTranDtlRp _rp = new GetCustomerBalChipTranDtlRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustomerBalChipTranDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustomerWalletInfoRp GetCustomerWalletInfo(GetCustomerWalletInfoRt pRt) {
            GetCustomerWalletInfoRp _rp = new GetCustomerWalletInfoRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustomerWalletInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentContactMethodLstByAgentRp GetAgentContactMethodLstByAgent(GetAgentContactMethodLstByAgentRt pRt) {
            GetAgentContactMethodLstByAgentRp _rp = new GetAgentContactMethodLstByAgentRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentContactMethodLstByAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentContactMethodRp GetAgentContactMethod(GetAgentContactMethodRt pRt) {
            GetAgentContactMethodRp _rp = new GetAgentContactMethodRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentContactMethod(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetAgentContactMethodRp SetAgentContactMethod(SetAgentContactMethodRt pRt) {
            SetAgentContactMethodRp _rtn = new SetAgentContactMethodRp();
            int? _ErrCode = 0;
            string _msg = String.Empty;
            long? _RecRowID = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wResult = _info.SetAgentContactMethod(pRt, ref _RecRowID, ref _ErrCode, ref _msg).FirstOrDefault();
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public SetGroupMarkerSetRp SetGroupMarkerSet(SetGroupMarkerSetRt pRt) {
            SetGroupMarkerSetRp _rtn = new SetGroupMarkerSetRp();
            int? _ErrCode = 0;
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();

                foreach (var d in pRt.pData) {
                    var r = _info.GetAgentByAgentCode(new GetAgentByAgentCodeRt() { pAgentCode = d.wAgentCode, pLineGrp = d.LineGrp }, ref _msg);
                    if (r != null) d.wAgentCodeIn = r.wAgentCodeIn;
                    else throw new Exception("Agent Code not found");
                }

                _rtn.wResult = _info.SetGroupMarkerSet(pRt, ref _ErrCode, ref _msg).FirstOrDefault();
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _ErrCode;

            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetGroupMarkerSetRp GetGroupMarkerSet(GetGroupMarkerSetRt pRt) {
            GetGroupMarkerSetRp _rtn = new GetGroupMarkerSetRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wLst = _info.GetGroupMarkerSet(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public GetAgentSummary_ExpTranRp GetAgentSummary_ExpTran(GetAgentSummary_ExpTranRt pRt) {
            GetAgentSummary_ExpTranRp _rtn = new GetAgentSummary_ExpTranRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wLst = _info.GetAgentSummary_ExpTran(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }
        public GetAgentCommentRp GetAgentComment(GetAgentCommentRt pRt) {
            GetAgentCommentRp _rtn = new GetAgentCommentRp();
            int? _ErrCode = 0;
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wLst = _info.GetAgentComment(pRt, ref _ErrCode, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }
        public SUNCRM_GetAgentPerformanceRp SUNCRM_GetAgentPerformance(GetAgentCRMDashboardByKeyRt pRt) {
            SUNCRM_GetAgentPerformanceRp _rtn = new SUNCRM_GetAgentPerformanceRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wLst = _info.SUNCRM_GetAgentPerformance(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public SUNCRM_GetAgentPerformance_RollingRp SUNCRM_GetAgentPerformance_Rolling(GetAgentCRMDashboardByKeyRt pRt) {
            SUNCRM_GetAgentPerformance_RollingRp _rtn = new SUNCRM_GetAgentPerformance_RollingRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wLst = _info.SUNCRM_GetAgentPerformance_Rolling(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public SUNCRM_GetAgentLastActivityRp SUNCRM_GetAgentLastActivity(GetAgentCRMDashboardByKeyRt pRt) {
            SUNCRM_GetAgentLastActivityRp _rtn = new SUNCRM_GetAgentLastActivityRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wLst = _info.SUNCRM_GetAgentLastActivity(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }





        public GetCRMAgentCheckInRp GetCRMAgentCheckIn(GetCRMAgentCheckInRt pRt) {
            GetCRMAgentCheckInRp _rtn = new GetCRMAgentCheckInRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wResult = _info.GetCRMAgentCheckIn(pRt, ref _msg).FirstOrDefault();
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wResult = null;
            }
            return _rtn;
        }

        public GetAgentWinLossByYearsRp GetAgentWinLossByYears(GetAgentWinLossByYearsRt pRt) {
            GetAgentWinLossByYearsRp _rtn = new GetAgentWinLossByYearsRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wLst = _info.GetAgentWinLossByYears(pRt, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public GetAgentIdentityLstRp GetAgentIdentityLst(GetAgentIdentityLstRt pRt) {
            GetAgentIdentityLstRp _rp = new GetAgentIdentityLstRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentIdentityLst(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetAgentIdentity(SetAgentIdentityRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn = _info.SetAgentIdentity(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetAgentPerferenceRp GetAgentPerference(GetAgentPerferenceRt pRt) {
            GetAgentPerferenceRp _rp = new GetAgentPerferenceRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentPerference(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentMeetUpRp GetAgentMeetUp(GetAgentMeetUpRt pRt) {
            GetAgentMeetUpRp _rp = new GetAgentMeetUpRp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentMeetUp(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentContractLstRp GetAgentContractLst(GetAgentContractLstRt pRt) {
            GetAgentContractLstRp _rp = new GetAgentContractLstRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentContractLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRoveIdentity_ByTranNoRp GetRoveIdentity_ByTranNo(GetRoveIdentity_ByTranNoRt pRt) {
            GetRoveIdentity_ByTranNoRp _rp = new GetRoveIdentity_ByTranNoRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRoveIdentity_ByTranNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRoveIdentity_ByRefRIDRp GetRoveIdentity_ByRefRID(GetRoveIdentity_ByRefRIDRt pRt) {
            GetRoveIdentity_ByRefRIDRp _rp = new GetRoveIdentity_ByRefRIDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRoveIdentity_ByRefRID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCustomerMemberClubRp GetCustomerMemberClub(GetCustomerMemberClubRt pRt) {
            GetCustomerMemberClubRp _rp = new GetCustomerMemberClubRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustomerMemberClub(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public string SetCustomerMemberClub(SetCustomerMemberClubRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.msg = _info.SetCustomerMemberClub(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);

            return _msg;
        }

        public GetAgentAccountTypeTranListRp GetAgentAccountTypeTranList(GetAgentAccountTypeTranListRt pRt) {
            GetAgentAccountTypeTranListRp _rp = new GetAgentAccountTypeTranListRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentAccountTypeTranList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.FirstOrDefault().wRecordCount ?? 0;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetExpenseTotalAmountRp GetExpenseTotalAmount(GetByAgentCodeIn pRt) {
            GetExpenseTotalAmountRp _rp = new GetExpenseTotalAmountRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetExpenseTotalAmount(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        //public GetAgentSummary_CheckInDetailRp GetAgentSummary_CheckInDetail(GetByAgentCodeIn pRt) {
        //    GetExpenseTotalAmountRp _rp = new GetExpenseTotalAmountRp();
        //    string _msg = string.Empty;
        //    try {
        //        AgentInfo _info = new AgentInfo();
        //        _rp.wLst = _info.GetAgentSummary_CheckInDetail(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //        AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
        //    }
        //    return _rp;
        //}

        [SwaggerWcfTag("AgentService2")]
        [SwaggerWcfResponse(HttpStatusCode.OK, "MD Agent (戶口) Data found")]
        [SwaggerWcfResponse(HttpStatusCode.NotFound, "Service Not Found")]
        [SwaggerWcfResponse(HttpStatusCode.InternalServerError, "Internal error (錯誤)", true)]
        public GetMDAgentList_MDDRp GetMDAgentList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentList_MDDRp _rp = new GetMDAgentList_MDDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetMDAgentList_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetMDAgentNewAssignList_MDDRp GetMDAgentNewAssignList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentNewAssignList_MDDRp _rp = new GetMDAgentNewAssignList_MDDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetMDAgentNewAssignList_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetMDAgentTransferList_MDDRp GetMDAgentTransferList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentTransferList_MDDRp _rp = new GetMDAgentTransferList_MDDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetMDAgentTransferList_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }
        public GetAgentSummary_CheckInDetailRp GetAgentSummary_CheckInDetail(GetByAgentCodeIn pRt) {
            GetAgentSummary_CheckInDetailRp _rp = new GetAgentSummary_CheckInDetailRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_CheckInDetail(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;


            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentPreferenceByAgentRp GetAgentPreferenceByAgent(GetByAgentCodeIn pRt) {
            GetAgentPreferenceByAgentRp _rp = new GetAgentPreferenceByAgentRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentPreferenceByAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;


            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentContactSituationByAgentRp GetAgentContactSituationByAgent(GetByAgentCodeIn pRt) {
            GetAgentContactSituationByAgentRp _rp = new GetAgentContactSituationByAgentRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentContactSituationByAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new Data.DataContext.AgentContext.GetAgentContactSituationByAgentResult();
            }

            return _rp;
        }

        public GetAgentContactLstRp GetAgentContactLst(GetAgentContactLstRt pRt) {
            GetAgentContactLstRp _rp = new GetAgentContactLstRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentContactLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentContactLstResult>();
            }

            return _rp;
        }

        public GetAgentContactByAgentRp GetAgentContactByAgent(GetAgentContactByAgentRt pRt) {
            GetAgentContactByAgentRp _rp = new GetAgentContactByAgentRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentContactByAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAgentContactByAgentResult>();
            }

            return _rp;
        }

        public GetAgentCommentSituationByAgentRp GetAgentCommentSituationByAgent(GetByAgentCodeIn pRt) {
            GetAgentCommentSituationByAgentRp _rp = new GetAgentCommentSituationByAgentRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentCommentSituationByAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new Data.DataContext.AgentContext.GetAgentCommentSituationByAgentResult();
            }

            return _rp;
        }

        public GetComplaintLstRp GetComplaintLst(GetComplaintLstRt pRt) {
            GetComplaintLstRp _rp = new GetComplaintLstRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetComplaintLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetComplaintLstResult>();
            }

            return _rp;
        }

        public GetComplaintByAgentRp GetComplaintByAgent(GetComplaintByAgentRt pRt) {
            GetComplaintByAgentRp _rp = new GetComplaintByAgentRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetComplaintByAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetComplaintByAgentResult>();
            }

            return _rp;
        }

        public GetAdviceLstRp GetAdviceLst(GetAdviceLstRt pRt) {
            GetAdviceLstRp _rp = new GetAdviceLstRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAdviceLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAdviceLstResult>();
            }

            return _rp;
        }

        public GetAdviceByAgentRp GetAdviceByAgent(GetAdviceByAgentRt pRt) {
            GetAdviceByAgentRp _rp = new GetAdviceByAgentRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAdviceByAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<Data.DataContext.AgentContext.GetAdviceByAgentResult>();
            }

            return _rp;
        }

        public GetDocumentByRefRid_MDDRp GetDocumentByRefRid_MDD(GetDocumentByRefRid_MDDRt pRt) {
            GetDocumentByRefRid_MDDRp _rp = new GetDocumentByRefRid_MDDRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetDocumentByRefRid_MDD(pRt);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;

        }

        public GetMDWinLossMthDtl_MDDRp GetMDWinLossMthDtl_MDD(GetMDWinLossMthDtl_MDDRt pRt) {
            GetMDWinLossMthDtl_MDDRp _rp = new GetMDWinLossMthDtl_MDDRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetMDWinLossMthDtl_MDD(pRt);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentCreditLabelRp GetAgentCreditLabel(RollsMary.Data.RequestModels.GetByAgentCodeIn pRt) {
            GetAgentCreditLabelRp _rp = new GetAgentCreditLabelRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentCreditLabel(pRt);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetAgentContactByAgentCodeInRp GetAgentContactByAgentCodeIn(GetByAgentCodeIn pRt) {
            GetAgentContactByAgentCodeInRp _rp = new GetAgentContactByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentContactByAgentCodeIn(pRt);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCRMAgentSMSPreferenceRp GetCRMAgentSMSPreference(GetCRMAgentSMSPreferenceRt pRt) {
            GetCRMAgentSMSPreferenceRp _rp = new GetCRMAgentSMSPreferenceRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCRMAgentSMSPreference(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCRMAgentSMSPreferenceRp SetCRMAgentSMSPreference(SetCRMAgentSMSPreferenceRt pRt) {
            SetCRMAgentSMSPreferenceRp _rtn = new SetCRMAgentSMSPreferenceRp();
            int? _ErrCode = 0;
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wResult = _info.SetCRMAgentSMSPreference(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _ErrCode;

            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetSMSAgentFollowRp GetSMSAgentFollow(GetSMSAgentFollowRt pRt) {
            GetSMSAgentFollowRp _rp = new GetSMSAgentFollowRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetSMSAgentFollow(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustWinLossTranLogRp GetCustWinLossTranLog(GetCustWinLossTranLogRt pRt) {
            GetCustWinLossTranLogRp _rp = new GetCustWinLossTranLogRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustWinLossTranLog(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCustWinLossTranEditLogRp GetCustWinLossTranEditLog(GetCustWinLossTranEditLogRt pRt) {
            GetCustWinLossTranEditLogRp _rp = new GetCustWinLossTranEditLogRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetCustWinLossTranEditLog(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetDocumentByIdRp GetDocumentById(long pRowID) {
            GetDocumentByIdRp _rp = new GetDocumentByIdRp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wRtn = _info.GetDocumentById(pRowID);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRtn = null;
            }

            return _rp;
        }

        public GetImagesWithoutThumbRp GetImagesWithoutThumb() {
            GetImagesWithoutThumbRp _rp = new GetImagesWithoutThumbRp();
            SetDocument_AgentRp _SetDocRp = new SetDocument_AgentRp();
            DateTime _startTime = DateTime.UtcNow.AddHours(8);

            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetImagesWithoutThumb();
                AcsUtils.WriteEvtLog("GetImagesWithoutThum", "Start time : " + _startTime + " Count : " + _rp.wLst.Count);
                GetDocumentByIdRp _DocRp = new GetDocumentByIdRp();
                _rp.wRecordCount = _rp.wLst.Count;
                if (_rp.wLst.Count > 0) {
                    foreach (var _img in _rp.wLst) {
                        _DocRp.wRtn = _info.GetDocumentById(_img.RowID ?? 0);
                        _SetDocRp.wLst = _info.SetDocumentWithThumbnail_Resize(_DocRp.wRtn, ref _ErrCode, ref _msg);
                        _SetDocRp.wRecordCount = _rp.wLst.Count;
                        _SetDocRp.ErrCode = _ErrCode;
                        _SetDocRp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                    }
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                AcsUtils.WriteEvtLog("GetImagesWithoutThum", "Start time : " + _startTime + " Count : " + _rp.wLst.Count + " EndTime : " + DateTime.UtcNow.AddHours(8));
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentSummary_ExpTran_ByExpCategoryRp GetAgentSummary_ExpTran_ByExpCategory(GetAgentSummary_ExpTran_ByExpCategoryRt pRt) {
            GetAgentSummary_ExpTran_ByExpCategoryRp _rp = new GetAgentSummary_ExpTran_ByExpCategoryRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummary_ExpTran_ByExpCategory(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentAccountTypeTranV2LstRp GetAgentAccountTypeTranV2Lst(GetAgentAccountTypeTranV2LstRt pRt) {
            GetAgentAccountTypeTranV2LstRp _rp = new GetAgentAccountTypeTranV2LstRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentAccountTypeTranV2Lst(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUTran_ByGuidRp GetIOUTran_ByGuid(GetIOUTran_ByGuidRt pRt) {
            GetIOUTran_ByGuidRp _rp = new GetIOUTran_ByGuidRp();
            string _msg = string.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetIOUTran_ByGuid(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummaryCredit_UpLvl_V3Rp GetAgentSummaryCredit_UpLvl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt) {
            GetAgentSummaryCredit_UpLvl_V3Rp _rp = new GetAgentSummaryCredit_UpLvl_V3Rp();
            string _msg = string.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_UpLvl_V3(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetIOUContractNoRp GetIOUContractNo(GetIOUContractNoRt pRt) {
            GetIOUContractNoRp _rp = new GetIOUContractNoRp();
            string _msg = string.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetIOUContractNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetSMSIntroduceFollowStaffTemplateTypeRp GetSMSIntroduceFollowStaffTemplateType(GetSMSIntroduceFollowStaffTemplateTypeRt pRt) {
            GetSMSIntroduceFollowStaffTemplateTypeRp _rp = new GetSMSIntroduceFollowStaffTemplateTypeRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetSMSIntroduceFollowStaffTemplateType(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rp GetAgentFollowDtl_SMS_WELCOME_LVL4TO9(GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rt pRt) {
            GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rp _rp = new GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentFollowDtl_SMS_WELCOME_LVL4TO9(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCRMBookingSummaryForAgentRp GetCRMBookingSummaryForAgent(GetCRMBookingSummaryForAgentRt pRt) {
            var _rp = new GetCRMBookingSummaryForAgentRp();
            var _msg = string.Empty;

            try {
                var _info = new AgentInfo();
                _rp.wLst = _info.GetCRMBookingSummaryForAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.wLst = null;
                _rp.msg = (e.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public ProcessAgentTypeImportRp ProcessAgentTypeImport(ProcessAgentTypeImportRt pRt) {
            ProcessAgentTypeImportRp _rp = new ProcessAgentTypeImportRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.ProcessAgentTypeImport(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentTypeImportListRp GetAgentTypeImportList(GetAgentTypeImportListRt pRt) {
            GetAgentTypeImportListRp _rp = new GetAgentTypeImportListRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentTypeImportList(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentTypeImportDtlRp GetAgentTypeImportDtl(GetAgentTypeImportDtlRt pRt) {
            GetAgentTypeImportDtlRp _rp = new GetAgentTypeImportDtlRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentTypeImportDtl(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentFollowHistoryRp GetAgentFollowHistory(GetAgentFollowHistoryRt pRt) {
            GetAgentFollowHistoryRp _rp = new GetAgentFollowHistoryRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentFollowHistory(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Select(d => d.wRecordCount).FirstOrDefault();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetFollowUserByUsrIdRp GetFollowUserByUsrId(GetFollowUserByUsrIdRt pRt) {
            GetFollowUserByUsrIdRp _rp = new GetFollowUserByUsrIdRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetFollowUserByUsrId(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentAuthAccessLstRp GetAgentAuthAccessLst(GetAgentAuthAccessLstRt pRt) {
            GetAgentAuthAccessLstRp _rp = new GetAgentAuthAccessLstRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentAuthAccessLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp SetAgentAuthAccess(SetAgentAuthAccessRt pRt) {
            ResponseModels.SetBaseRp _rp = new ResponseModels.SetBaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _info.SetAgentAuthAccess(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = 0;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp GenAgentSpecialCreateSMS(GenAgentSpecialCreateSMSRt pRt) {
            ResponseModels.SetBaseRp _rp = new ResponseModels.SetBaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _info.GenAgentSpecialCreateSMS(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetIOURejectLogRp GetIOURejectLog(GetIOURejectLogRt pRt) {
            GetIOURejectLogRp _rp = new GetIOURejectLogRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetIOURejectLog(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetIOURejectLogRp SetIOURejectLog(SetIOURejectLogRt pRt) {
            SetIOURejectLogRp _rp = new SetIOURejectLogRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wResult = _info.SetIOURejectLog(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wResult.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetUsr_ByRowIDForAgentRp GetUsr_ByRowId(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetUsr_ByRowIDForAgentRp _rp = new GetUsr_ByRowIDForAgentRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetUsr_ByRowIdForAgent(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }



        public SetBaseRp SetProcessAgentStatusChangeSMS(SetProcessAgentStatusChangeSMSRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _info.SetProcessAgentStatusChangeSMS(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = 0;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp CheckAgentIsCreateQualified(CheckAgentIsCreateQualifiedRt pRt) {
            ResponseModels.SetBaseRp _rp = new ResponseModels.SetBaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _info.CheckAgentIsCreateQualified(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetApiGoogleTranslateRp SetApiGoogleTranslate(SetApiGoogleTranslateRt pRt) {
            SetApiGoogleTranslateRp _rp = new SetApiGoogleTranslateRp();
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wTargetStr = _info.SetApiGoogleTranslate(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetRemittanceTranListRp GetRemittanceTranList(GetRemittanceTranListRt pRt) {
            GetRemittanceTranListRp _rp = new GetRemittanceTranListRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRemittanceTranList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }


            return _rp;
        }

        public GetRemittanceLabelRp GetRemittanceLabel(GetByAgentCodeIn pRt) {
            GetRemittanceLabelRp _rp = new GetRemittanceLabelRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetRemittanceLabel(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }


            return _rp;
        }

        #region SUNERP

        public GetAgentSummaryProfileNotifyByAgentCodeInRp GetAgentSummaryProfileNotifyByAgentCodeIn(GetAgentSummaryProfileNotifyByAgentCodeInRt pRt) {
            GetAgentSummaryProfileNotifyByAgentCodeInRp _rp = new GetAgentSummaryProfileNotifyByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentSummaryProfileNotifyByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion


        public SetAgentAppsAuthAccessRp SetAgentAppsAuthAccess(SetAgentAppsAuthAccessRt pRt) {
            SetAgentAppsAuthAccessRp _rp = new SetAgentAppsAuthAccessRp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wResult = _info.SetAgentAppsAuthAccess(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;

        }

        public SendTelbAgentWebPasswordSMSRp SendTelbAgentWebPasswordSMS(SendTelbAgentWebPasswordSMSRt pRt) {
            SendTelbAgentWebPasswordSMSRp _rp = new SendTelbAgentWebPasswordSMSRp();

            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _info.SendTelbAgentWebPasswordSMS(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;

        }

        public SendTelbAgentResetWebPasswordSMSRp SendTelbAgentResetWebPasswordSMS(SendTelbAgentResetWebPasswordSMSRt pRt) {
            SendTelbAgentResetWebPasswordSMSRp _rp = new SendTelbAgentResetWebPasswordSMSRp();

            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _info.SendTelbAgentResetWebPasswordSMS(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;

        }

        public GetAgentAppsAuthAccessRp GetAgentAppsAuthAccess(GetAgentAppsAuthAccessRt pRt) {
            GetAgentAppsAuthAccessRp _rp = new GetAgentAppsAuthAccessRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wResult = _info.GetAgentAppsAuthAccess(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");

            }

            return _rp;

        }

        public ResponseModels.SetBaseRp SetProcessAgentAccountType(SetProcessAgentAccountTypeRt pRt) {
            ResponseModels.SetBaseRp _rp = new ResponseModels.SetBaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _info.SetProcessAgentAccountType(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = 0;
            }

            return _rp;
        }

        public SetProcessManualAgentAccountTypeV4Rp SetProcessManualAgentAccountTypeV4(SetProcessManualAgentAccountTypeV4Rt pRt) {
            SetProcessManualAgentAccountTypeV4Rp _rp = new SetProcessManualAgentAccountTypeV4Rp();
            int? _ErrCode = 0;
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.SetProcessManualAgentAccountTypeV4(pRt, ref _ErrCode, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }


            return _rp;
        }

        public GetAgentAccTypeInfoByAgentCodeInV4Rp GetAgentAccTypeInfoByAgentCodeInV4(GetAgentAccTypeInfoByAgentCodeInV4Rt pRt) {
            GetAgentAccTypeInfoByAgentCodeInV4Rp _rp = new GetAgentAccTypeInfoByAgentCodeInV4Rp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentAccTypeInfoByAgentCodeInV4(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }


            return _rp;
        }

        public GetAgentUpLvlAccountTypeByAgentCodeInRp GetAgentUpLvlAccountTypeByAgentCodeIn(GetByAgentCodeIn pRt) {
            GetAgentUpLvlAccountTypeByAgentCodeInRp _rp = new GetAgentUpLvlAccountTypeByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentUpLvlAccountTypeByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }


            return _rp;
        }

        public GetAgentAccountTypeLabelRp GetAgentAccountTypeLabel(GetAgentAccountTypeLabelRt pRt) {
            GetAgentAccountTypeLabelRp _rp = new GetAgentAccountTypeLabelRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentAccountTypeLabel(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }


            return _rp;
        }

        #region "BlackList"

        public GetBlackListListRp GetBlackListList(GetBlackListListRt pRt) {
            GetBlackListListRp _rp = new GetBlackListListRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetBlackListList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetBlackList_ByRowIDRp GetBlackList_ByRowID(GetByRowIdRt pRt) {
            GetBlackList_ByRowIDRp _rp = new GetBlackList_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetBlackList_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetBaseRp SetBlackList(SetBlackListRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                AgentInfo _info = new AgentInfo();
                _rtn.ReturnRowID = _info.SetBlackList(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        public GetBlackListImportDtlRp GetBlackListImportDtl(GetBlackListImportDtlRt pRt) {
            GetBlackListImportDtlRp _rp = new GetBlackListImportDtlRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetBlackListImportDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetBlackListImportLstRp GetBlackListImportLst(GetBlackListImportLstRt pRt) {
            GetBlackListImportLstRp _rp = new GetBlackListImportLstRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetBlackListImportLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetBlackListImportRp SetBlackListImport(SetBlackListImportRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            SetBlackListImportRp _rtn = new SetBlackListImportRp();

            try {
                AgentInfo _info = new AgentInfo();
                _rtn.wLst = _info.SetBlackListImport(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.wRecordCount = _rtn.wLst.Count();
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rtn;
        }

        public GetBlackListByIDNoInEmployeeBlackListRp GetBlackListByIDNoInEmployeeBlackList(GetBlackListByIDNoInEmployeeBlackListRt pRt) {
            GetBlackListByIDNoInEmployeeBlackListRp _rp = new GetBlackListByIDNoInEmployeeBlackListRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetBlackListByIDNoInEmployeeBlackList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }
        #endregion

        public GetAgentTypeLabelEliteRp GetAgentTypeLabelElite(GetAgentTypeLabelEliteRt pRt) {
            GetAgentTypeLabelEliteRp _rp = new GetAgentTypeLabelEliteRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentTypeLabelElite(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.SetBaseRp ImmediatelyAgentAccountTypeUpDownV4(ImmediatelyAgentAccountTypeUpDownV4Rt pRt) {
            ResponseModels.SetBaseRp _rp = new ResponseModels.SetBaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _info.ImmediatelyAgentAccountTypeUpDownV4(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = 0;
            }

            return _rp;
        }

        public CheckAgentIsCategoryInActiveWhiteListRp CheckAgentIsCategoryInActiveWhiteList(CheckAgentIsCategoryInActiveWhiteListRt pRt) {
            CheckAgentIsCategoryInActiveWhiteListRp _rp = new CheckAgentIsCategoryInActiveWhiteListRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.CheckAgentIsCategoryInActiveWhiteList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetAgentAccTypeLogRp GetAgentAccTypeLog(GetAgentAccTypeLogRt pRt) {
            GetAgentAccTypeLogRp _rp = new GetAgentAccTypeLogRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetAgentAccTypeLog(pRt, ref _msg);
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
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetBlackListInfoByMatchKeyV2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt) {
            GetDocumentByCategoryTypeRp _rp = new GetDocumentByCategoryTypeRp();
            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetDocumentByCategoryType(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                byte[] byteArray = null;
                //if (_rp.wLst.Count > 0) {
                //foreach (GetDocumentByCategoryTypeResult wResult in _rp.wLst) {
                //    Binary bin = wResult.wFileData;
                //    _rp.wByteFileLst.Add(bin.ToArray());
                //}
                //}
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public CheckAgentAccAppFormVisibilityRp CheckAgentAccAppFormVisibility(CheckAgentAccAppFormVisibilityRt pRt) {
            CheckAgentAccAppFormVisibilityRp _rp = new CheckAgentAccAppFormVisibilityRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wAccAppFormVisibility = _info.CheckAgentAccAppFormVisibility(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");

            }

            return _rp;

        }

        public GetLookUpItemListByTypesRp GetLookUpItemListByTypes(GetLookUpItemListByTypesRt pRt) {
            GetLookUpItemListByTypesRp _rp = new GetLookUpItemListByTypesRp();
            string _msg = string.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wResult = _info.GetLookUpItemListByTypes(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wResult.Sum(r => r.Value.Count);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetProcessImportManualAgentAccountTypeV4Rp SetProcessImportManualAgentAccountTypeV4(SetProcessImportManualAgentAccountTypeV4Rt pRt) {
            SetProcessImportManualAgentAccountTypeV4Rp _rp = new SetProcessImportManualAgentAccountTypeV4Rp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.SetProcessImportManualAgentAccountTypeV4(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetSunPosExpTranListRp GetSunPosExpTranList(GetSunPosExpTranListRt pRt) {
            GetSunPosExpTranListRp _rp = new GetSunPosExpTranListRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetSunPosExpTranList(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSunPosExpTranSummaryByAgentCageRp GetSunPosExpTranSummaryByAgentCage(GetSunPosExpTranSummaryByAgentCageRt pRt) {
            GetSunPosExpTranSummaryByAgentCageRp _rp = new GetSunPosExpTranSummaryByAgentCageRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetSunPosExpTranSummaryByAgentCage(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSunPosExpTranDtlRp GetSunPosExpTranDtl(GetSunPosExpTranDtlRt pRt) {
            GetSunPosExpTranDtlRp _rp = new GetSunPosExpTranDtlRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetSunPosExpTranDtl(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public SetUnlockFinanceAppAgentTelRp SetUnlockFinanceAppAgentTel(SetUnlockFinanceAppAgentTelRt pRt) {
            SetUnlockFinanceAppAgentTelRp _rp = new SetUnlockFinanceAppAgentTelRp();

            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.SetUnlockFinanceAppAgentTel(pRt, ref _ErrCode, ref _msg).ToList();
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetFinanceAppsAgentTelLockRp GetFinanceAppsAgentTelLock(GetFinanceAppsAgentTelLockRt pRt) {
            GetFinanceAppsAgentTelLockRp _rp = new GetFinanceAppsAgentTelLockRp();

            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetFinanceAppsAgentTelLock(pRt, ref _ErrCode, ref _msg).ToList();
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public CheckAccountInfoApplicationByAgentCodeInRp CheckAccountInfoApplicationByAgentCodeIn(CheckAccountInfoApplicationByAgentCodeInRt pRt) {
            CheckAccountInfoApplicationByAgentCodeInRp _rp = new CheckAccountInfoApplicationByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.CheckAccountInfoApplicationByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public ResponseModels.SetBaseRp SetProcessAccountInfoApplication(SetProcessAccountInfoApplicationRt pRt) {
            ResponseModels.SetBaseRp _rp = new ResponseModels.SetBaseRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AgentInfo _info = new AgentInfo();
                _info.SetProcessAccountInfoApplication(pRt, ref _ErrCode, ref _msg);
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = 0;
            }

            return _rp;
        }

        public string SetTranLogDetail(SetTranLogDetailRt pRt) {
            string _rtn = String.Empty;

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                AgentInfo _info = new AgentInfo();
                _rtn = _info.SetTranLogDetail(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetTranLogDetailRp GetTranLogDetail(GetTranLogDetailRt pRt) {
            GetTranLogDetailRp _rp = new GetTranLogDetailRp();

            string _msg = String.Empty;

            try {
                AgentInfo _info = new AgentInfo();
                _rp.wLst = _info.GetTranLogDetail(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
    }
}
