using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using Newtonsoft.Json;
using RollsMary.Agent.AgentService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;

namespace RollsMary.Agent.Service {

    public class AgentRepository : IAgentRepository {

        private AgentServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            AgentServiceClient _client = new AgentServiceClient(_certBaseBinding, ConnectionSet.AgentEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IAgentService>(_client);
            return _client;
        }

        #region AgentSummary Credit

        public async Task<GetAgentSummary_UpLvInfoRp> GetAgentSummary_UpLvInfoAsync(GetAgentSummary_UpLvInfoRt pRt) {
            GetAgentSummary_UpLvInfoRp _rtn = new GetAgentSummary_UpLvInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentSummary_UpLvInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummaryCredit_UpLvlRp> GetAgentSummaryCredit_UpLvlAsync(GetAgentSummary_CreditRt pRt) {
            GetAgentSummaryCredit_UpLvlRp _rtn = new GetAgentSummaryCredit_UpLvlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentSummaryCredit_UpLvlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummaryCredit_UpLvl_DtlRp> GetAgentSummaryCredit_UpLvl_DtlAsync(GetAgentSummary_CreditRt pRt) {
            GetAgentSummaryCredit_UpLvl_DtlRp _rtn = new GetAgentSummaryCredit_UpLvl_DtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentSummaryCredit_UpLvl_DtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummaryCredit_UpLvl_AgentLevelRp> GetAgentSummaryCredit_UpLvl_AgentLevelAsync(GetAgentSummary_CreditRt pRt) {
            GetAgentSummaryCredit_UpLvl_AgentLevelRp _rtn = new GetAgentSummaryCredit_UpLvl_AgentLevelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentSummaryCredit_UpLvl_AgentLevelAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetMonthlyInterestRp GetMonthlyInterest(GetMonthlyInterestRt pRt) {
            GetMonthlyInterestRp _rtn = new GetMonthlyInterestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetMonthlyInterest(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMonthlyInterestRp> GetMonthlyInterestAsync(GetMonthlyInterestRt pRt) {
            GetMonthlyInterestRp _rtn = new GetMonthlyInterestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMonthlyInterestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt) {
            GetAgentCapitalRp _rtn = new GetAgentCapitalRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentCapital(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentCredit_AgentSummaryRp GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt) {
            GetAgentCredit_AgentSummaryRp _rtn = new GetAgentCredit_AgentSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentCredit_AgentSummary(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCapitalTranDtlRp GetCapitalTranDtl(GetCapitalTranDtlRt pRt) {
            GetCapitalTranDtlRp _rtn = new GetCapitalTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCapitalTranDtl(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        #endregion AgentSummary Credit

        #region "AgentSummary_CompAll 集團概況"

        public async Task<GetAgentSummary_AmountByCurrCodeRp> GetAgentSummary_AmountByCurrCodeAsync(GetAgentSummary_AmountByCurrCodeRt pRt) {
            GetAgentSummary_AmountByCurrCodeRp _rtn = new GetAgentSummary_AmountByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {

                    pRt.bUserLineGrp = LoginInfo.wLineGrp;

                    pRt.bTraceID = Func.GenTraceID();
                    Func.NLog_Trace("GetAgentSummary_AmountByCurrCodeAsync", pRt.bTraceID);

                    _rtn = await _client.GetAgentSummary_AmountByCurrCodeAsync(pRt);

                    Func.NLog_Trace("GetAgentSummary_AmountByCurrCodeAsync", pRt.bTraceID, false);

                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_BAmountByCurrCodeRp GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt) {
            GetAgentSummary_BAmountByCurrCodeRp _rtn = new GetAgentSummary_BAmountByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummary_BAmountByCurrCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_HoldChipAmtByCurrCodeRp GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt) {
            GetAgentSummary_HoldChipAmtByCurrCodeRp _rtn = new GetAgentSummary_HoldChipAmtByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummary_HoldChipAmtByCurrCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetChipTranRp GetChipTran(GetChipTranRt pRt) {
            GetChipTranRp _rtn = new GetChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetChipTran(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetChipTranRp> GetChipTranAsync(GetChipTranRt pRt) {
            GetChipTranRp _rtn = new GetChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetChipTranAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummary_ChipTran_DtlRp> GetAgentSummary_ChipTran_DtlAsync(GetAgentSummary_ChipTran_DtlRt pRt) {
            GetAgentSummary_ChipTran_DtlRp _rtn = new GetAgentSummary_ChipTran_DtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetAgentSummary_ChipTran_DtlAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetIOUPenalty_Grp_AgentRp GetIOUPenalty_Grp_Agent(GetIOUPenalty_Grp_AgentRt pRt) {
            GetIOUPenalty_Grp_AgentRp _rtn = new GetIOUPenalty_Grp_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetIOUPenalty_Grp_Agent(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetIOUPenalty_Grp_AgentTypeRp GetIOUPenalty_Grp_AgentType(GetIOUPenalty_Grp_AgentTypeRt pRt) {
            GetIOUPenalty_Grp_AgentTypeRp _rtn = new GetIOUPenalty_Grp_AgentTypeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetIOUPenalty_Grp_AgentType(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetIOUPenalty_ByMTypeRp GetIOUPenalty_ByMType(GetIOUPenalty_ByMTypeRt pRt) {
            GetIOUPenalty_ByMTypeRp _rtn = new GetIOUPenalty_ByMTypeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetIOUPenalty_ByMType(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUPenalty_ByMTypeRp> GetIOUPenalty_ByMTypeAsync(GetIOUPenalty_ByMTypeRt pRt) {
            GetIOUPenalty_ByMTypeRp _rtn = new GetIOUPenalty_ByMTypeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetIOUPenalty_ByMType(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetExpTranByAgentCageRp GetExpTranByAgentCage(GetExpTranByAgentCageRt pRt) {
            GetExpTranByAgentCageRp _rtn = new GetExpTranByAgentCageRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetExpTranByAgentCage(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCapitalTran_StoreRp GetCapitalTran_Store(GetCapitalTran_StoreRt pRt) {
            GetCapitalTran_StoreRp _rtn = new GetCapitalTran_StoreRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCapitalTran_Store(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_StoreRp> GetCapitalTran_StoreAsync(GetCapitalTran_StoreRt pRt) {
            GetCapitalTran_StoreRp _rtn = new GetCapitalTran_StoreRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCapitalTran_StoreAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummary_CapitalTran_DtlRp> GetAgentSummary_CapitalTran_DtlAsync(GetAgentSummary_CapitalTran_DtlRt pRt) {
            GetAgentSummary_CapitalTran_DtlRp _rtn = new GetAgentSummary_CapitalTran_DtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetAgentSummary_CapitalTran_DtlAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_IOUStatusDtl2Rp GetAgentSummary_IOUStatusDtl2(GetAgentSummary_IOUStatusDtl2Rt pRt) {
            GetAgentSummary_IOUStatusDtl2Rp _rtn = new GetAgentSummary_IOUStatusDtl2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummary_IOUStatusDtl2(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetRollChkSum_ByCurrCodeRp GetRollChkSum_ByCurrCode(GetRollChkSum_ByCurrCodeRt pRt) {
            GetRollChkSum_ByCurrCodeRp _rtn = new GetRollChkSum_ByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetRollChkSum_ByCurrCode(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetRollChkSum_ByCurrCode_InstantRp GetRollChkSum_ByCurrCode_Instant(GetRollChkSum_ByCurrCode_InstantRt pRt) {
            GetRollChkSum_ByCurrCode_InstantRp _rtn = new GetRollChkSum_ByCurrCode_InstantRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetRollChkSum_ByCurrCode_Instant(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        #endregion "AgentSummary_CompAll 集團概況"

        //查數易-->積分-->積分概況-->前累積分
        public GetBFExpenseRp GetBFExpense(GetBFExpenseRt pRt) {
            GetBFExpenseRp _rtn = new GetBFExpenseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetBFExpense(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetBFExpenseWithCurrCodeRp GetBFExpenseWithCurrCode(GetBFExpenseWithCurrCodeRt pRt) {
            GetBFExpenseWithCurrCodeRp _rtn = new GetBFExpenseWithCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetBFExpenseWithCurrCode(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetExpenseDtl_BFRp GetExpenseDtl_BF(GetExpenseDtl_BFRt pRt) {
            GetExpenseDtl_BFRp _rtn = new GetExpenseDtl_BFRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetExpenseDtl_BF(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetExpenseDtl_EXPRp GetExpenseDtl_EXP(GetExpenseDtl_EXPRt pRt) {
            GetExpenseDtl_EXPRp _rtn = new GetExpenseDtl_EXPRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetExpenseDtl_EXP(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }
        public GetExpenseDtl_CurrMTHRp GetExpenseDtl_CurrMTH(GetExpenseDtl_CurrMTHRt pRt) {
            GetExpenseDtl_CurrMTHRp _rtn = new GetExpenseDtl_CurrMTHRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetExpenseDtl_CurrMTH(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_ExistRp GetAgentSummary_Exist(GetAgentSummaryRt pRt) {
            GetAgentSummary_ExistRp _rtn = new GetAgentSummary_ExistRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentSummary_Exist(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_PermitRp GetAgentSummary_Permit(string pAgentCodeIn, long pUsrRid) {
            GetAgentSummary_PermitRp _rtn = new GetAgentSummary_PermitRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentSummary_Permit(new GetAgentSummary_PermitRt() {
                        pAgentCodeIn = pAgentCodeIn,
                        pUsrRid = pUsrRid
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummaryRp> GetAgentSummary(GetAgentSummaryRt pRt) {
            GetAgentSummaryRp _rtn = new GetAgentSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummaryAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummary_RollingLvRp> GetAgentSummary_RollingLv(GetAgentSummary_RollingLvRt pRt) {
            GetAgentSummary_RollingLvRp _rtn = new GetAgentSummary_RollingLvRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummary_RollingLvAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentFollowGroupDetailRp> GetAgentFollowGroupDetail(string pAgentCodeIn) {
            GetAgentFollowGroupDetailRp _rtn = new GetAgentFollowGroupDetailRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentFollowGroupDetailAsync(new GetByAgentCodeIn() { pAgentCodeIn = pAgentCodeIn });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentByAgentCodeRp> GetAgentByAgentCode(GetAgentByAgentCodeRt pRt) {
            GetAgentByAgentCodeRp _rtn = new GetAgentByAgentCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentByAgentCodeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentAuthByCodeInRp> GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt) {
            GetAgentAuthByCodeInRp _rtn = new GetAgentAuthByCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentAuthByCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentRemarkHistoryRp> GetAgentRemarkHistoryListAsync(GetAgentRemarkHistoryRt pRt) {
            GetAgentRemarkHistoryRp _rtn = new GetAgentRemarkHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentRemarkHistoryListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetAgentRemarkHistoryRp GetAgentRemarkHistoryList(GetAgentRemarkHistoryRt pRt) {
            GetAgentRemarkHistoryRp _rtn = new GetAgentRemarkHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentRemarkHistoryList(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentRemarkHisForAgentSummay_MDDRp> GetAgentRemarkHisForAgentSummay_MDD(GetAgentRemarkHisForAgentSummay_MDDRt pRt) {
            GetAgentRemarkHisForAgentSummay_MDDRp _rtn = new GetAgentRemarkHisForAgentSummay_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentRemarkHisForAgentSummay_MDDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }



        public async Task<GetCustWinLossTranListRp> GetCustWinLossTranList(GetCustWinLossTranListRt pRt) {
            GetCustWinLossTranListRp _rtn = new GetCustWinLossTranListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCustWinLossTranListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetPokerCustWinLossTranListRp> GetPokerCustWinLossTranList(GetPokerCustWinLossTranListRt pRt) {
            GetPokerCustWinLossTranListRp _rtn = new GetPokerCustWinLossTranListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetPokerCustWinLossTranListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetCustWinLossTranList_MDDRp> GetCustWinLossTranList_MDD(GetCustWinLossTranList_MDDRt pRt) {
            GetCustWinLossTranList_MDDRp _rtn = new GetCustWinLossTranList_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCustWinLossTranList_MDDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentCardInfoListRp> GetAgentCardInfoList(GetAgentCardInfoListRt pRt) {
            GetAgentCardInfoListRp _rtn = new GetAgentCardInfoListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentCardInfoListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentCardInfo_MDDListRp> GetAgentCardInfo_MDDList(GetAgentCardInfo_MDDRt pRt) {
            GetAgentCardInfo_MDDListRp _rtn = new GetAgentCardInfo_MDDListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentCardInfo_MDDListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentCreditTran_MDDRp> GetAgentCreditTran_MDDList(GetAgentCreditTran_MDDRt pRt) {
            GetAgentCreditTran_MDDRp _rtn = new GetAgentCreditTran_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCreditTran_MDDListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentSummary_AmountByCageRp> GetAgentSummary_AmountByCage(GetAgentSummary_AmountByCageRt pRt) {
            GetAgentSummary_AmountByCageRp _rtn = new GetAgentSummary_AmountByCageRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummary_AmountByCageAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentSummary_ALLIOUTraceRp> GetAgentSummary_ALLIOUTrace(GetAgentSummary_ALLIOUTraceRt pRt) {
            GetAgentSummary_ALLIOUTraceRp _rtn = new GetAgentSummary_ALLIOUTraceRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummary_ALLIOUTraceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentSummary_AllIOUTrace_MDDRp> GetAgentSummary_AllIOUTrace_MDD(GetAgentSummary_AllIOUTrace_MDDRt pRt) {
            GetAgentSummary_AllIOUTrace_MDDRp _rtn = new GetAgentSummary_AllIOUTrace_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummary_AllIOUTrace_MDDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentSummary_RollingAmtRp> GetAgentSummary_RollingAmt(GetAgentSummary_RollingAmtRt pRt) {
            GetAgentSummary_RollingAmtRp _rtn = new GetAgentSummary_RollingAmtRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummary_RollingAmtAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentSummary_RollingAmtDtlRp> GetAgentSummary_RollingAmtDtlAsync(GetAgentSummary_RollingAmtDtlRt pRt) {
            GetAgentSummary_RollingAmtDtlRp _rtn = new GetAgentSummary_RollingAmtDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummary_RollingAmtDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetAgentSummary_RollingAmtDtlRp GetAgentSummary_RollingAmtDtl(GetAgentSummary_RollingAmtDtlRt pRt) {
            GetAgentSummary_RollingAmtDtlRp _rtn = new GetAgentSummary_RollingAmtDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentSummary_RollingAmtDtl(pRt);
                } catch (Exception) {
                    throw;
                }
                return _rtn;
            }
        }

        #region Customer

        public async Task<GetCustomerLstRp> GetCustomerLst(GetCustomerLstRt pRt) {
            GetCustomerLstRp _rtn = new GetCustomerLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCustomerLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomerFilterRp> GetCustomerFilter(GetCustomerLstRt pRt) {
            GetCustomerFilterRp _rtn = new GetCustomerFilterRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCustomerFilterAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomer_ByRowIDRp> GetCustomer_ByRowId(long RowID) {
            GetCustomer_ByRowIDRp _rtn = new GetCustomer_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomer_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
        public async Task<SetActionUpdateTelRequestAgentRp> SetActionUpdateTelRequestAgent(SetActionUpdateTelRequestAgentRt pRt) {
            SetActionUpdateTelRequestAgentRp _rtn = new SetActionUpdateTelRequestAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetActionUpdateTelRequestAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetCustomer(SetCustomerRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetCustomerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomerAgentCodeInRp> GetCustomerAgentCodeIn(GetCustomerAgentCodeInRt pRt) {
            GetCustomerAgentCodeInRp _rtn = new GetCustomerAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCustomerAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomerAgentCodeIn_MDDRp> GetCustomerAgentCodeIn_MDD(GetCustomerAgentCodeIn_MDDRt pRt) {
            GetCustomerAgentCodeIn_MDDRp _rtn = new GetCustomerAgentCodeIn_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCustomerAgentCodeIn_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }



        public async Task<SetCustomerMergerRp> SetCustomerMerger(SetCustomerMergerRt pRt) {
            SetCustomerMergerRp _rtn = new SetCustomerMergerRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetCustomerMergerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetChkDuplicateCustomerRp> GetChkDuplicateCustomer(GetChkDuplicateCustomerRt pRt) {
            GetChkDuplicateCustomerRp _rtn = new GetChkDuplicateCustomerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChkDuplicateCustomerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCheckAllCustomerRp> GetCheckAllCustomer(GetCheckAllCustomerRt pRt) {
            GetCheckAllCustomerRp _rtn = new GetCheckAllCustomerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCheckAllCustomerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerUC_AgentRp> GetCustomerUC(GetCustomerUC_AgentRt pRt) {
            GetCustomerUC_AgentRp _rtn = new GetCustomerUC_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerUCAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentRoveCntByAgentCodeInRp> GetAgentRoveCntByAgentCodeIn(GetAgentRoveCntByAgentCodeInRt pRt) {
            GetAgentRoveCntByAgentCodeInRp _rtn = new GetAgentRoveCntByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentRoveCntByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Customer

        #region AgentRemark

        public async Task<GetAgentRemarkHisLstRp> GetAgentRemarkHisLst(GetAgentRemarkHisLstRt pRt) {
            GetAgentRemarkHisLstRp _rtn = new GetAgentRemarkHisLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentRemarkHisLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentRemark_ByRowIDRp> GetAgentRemark_ByRowId(long RowID) {
            GetAgentRemark_ByRowIDRp _rtn = new GetAgentRemark_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentRemark_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBaseRp> SetAgentRemark(System.Collections.Generic.List<GetAgentRemarkHis_ByRowIDResult> pCustomerData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentRemarkAsync(new SetAgentRemarkRt() { pAgentRemarkData = pCustomerData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }



        #endregion AgentRemark

        #region AgentLst

        public async Task<GetAgentLst_ByRowIDRp> GetAgentLst_ByRowId(long RowID) {
            GetAgentLst_ByRowIDRp _rtn = new GetAgentLst_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentLst_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgent_ByKeyRp> GetAgent_ByKey(long? RowID, string agentCode = null) {
            GetAgent_ByKeyRp _rtn = new GetAgent_ByKeyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgent_ByKeyAsync(new GetAgentByKeyRt() { RowID = RowID, AgentCodeIn = agentCode, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgent_ByFollowRp> GetAgent_ByFollowAsync(GetAgent_ByFollowRt pRt) {
            GetAgent_ByFollowRp _rtn = new GetAgent_ByFollowRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgent_ByFollowAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetAgentRp> SetAgent(List<GetAgent_ByKeyResult> pCustomerData, List<GetUsrSMSTel_ByUserResult> pUsrSMSTelData, List<GetUsrSMSGroupSetResult> pUsrSMSGroupSetData, List<GetAgentAccountTypeTranV2LstResult> pAgentAccountTypeLogData, char pActionType, List<GetTranLogDetailResult> pTranLogDetail) {
            SetAgentRp _rtn = new SetAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentAsync(new SetAgentRt() {
                        bIsOperateNewDbFlow = LoginInfo.wIsOperateNewDbFlow,
                        pAgentLstData = pCustomerData.ToArray(),
                        pUsrSMSTelData = pUsrSMSTelData.ToArray(),
                        pUsrSMSGroupSetData = pUsrSMSGroupSetData.ToArray(),
                        pAgentAccountTypeLogData = pAgentAccountTypeLogData.ToArray(),
                        bActionType = pActionType,
                        bMainCompNo = LoginInfo.wCompMainNo,
                        pTranLogDetail = pTranLogDetail.ToArray()
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBaseRp> SetProcessAccountInfoApplication(List<GetAgent_ByKeyResult> pCustomerData, List<GetUsrSMSTel_ByUserResult> pUsrSMSTelData, List<GetUsrSMSGroupSetResult> pUsrSMSGroupSetData, List<GetAgentAccountTypeTranV2LstResult> pAgentAccountTypeLogData,
                                                                      List<GetTranLogDetailResult> pTranLogDetail, char pActionType,
                                                                      string pAgentCodeIn, string pAlteredAgentCodeIn, string pAllAlteredStr, string pAllAlteredManageStr, string pAppliedReason,
                                                                      string pAgentExtDataJson, string pAgentAuthAccessJson, string pDataChangedFieldJson, long? pUpdBy, long? pAuthBy) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    string _agentDataJson = "";

                    SetAgentRt _agentRt = new SetAgentRt();
                    _agentRt = new SetAgentRt() {
                        bIsOperateNewDbFlow = LoginInfo.wIsOperateNewDbFlow,
                        pAgentLstData = pCustomerData.ToArray(),
                        pUsrSMSTelData = pUsrSMSTelData.ToArray(),
                        pUsrSMSGroupSetData = pUsrSMSGroupSetData.ToArray(),
                        pAgentAccountTypeLogData = pAgentAccountTypeLogData.ToArray(),
                        pTranLogDetail = pTranLogDetail.ToArray(),
                        bActionType = pActionType,
                        bMainCompNo = LoginInfo.wCompMainNo
                    };

                    _agentDataJson = JsonConvert.SerializeObject(_agentRt);

                    SetProcessAccountInfoApplicationRt _rt = new SetProcessAccountInfoApplicationRt();
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    _rt.pAgentDataJson = _agentDataJson;
                    _rt.pAgentExtDataJson = pAgentExtDataJson;
                    _rt.pAgentAuthAccessJson = pAgentAuthAccessJson;
                    _rt.pAgentCodeIn = pAgentCodeIn;
                    _rt.pAlteredAgentCodeIn = pAlteredAgentCodeIn;
                    _rt.pAllAlteredStr = pAllAlteredStr;
                    _rt.pAllAlteredManageStr = pAllAlteredManageStr;
                    _rt.pAppliedReason = pAppliedReason;
                    _rt.pDataChangedFieldJson = pDataChangedFieldJson;
                    _rt.pUpdBy = pUpdBy ?? 0;
                    _rt.pAuthBy = pAuthBy ?? 0;

                    _rtn = await _client.SetProcessAccountInfoApplicationAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBaseRp> SetProcessAccountInfoApplication_AgentExt(SetAgentExtRt pRt, string pAgentCodeIn, string pAppliedReason, long? pUpdBy, long? pAuthBy) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    string _agentExtDataJson = "";
                    _agentExtDataJson = JsonConvert.SerializeObject(pRt);

                    SetProcessAccountInfoApplicationRt _rt = new SetProcessAccountInfoApplicationRt();
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    _rt.pAgentDataJson = "";
                    _rt.pAgentExtDataJson = _agentExtDataJson;
                    _rt.pAgentCodeIn = pAgentCodeIn;
                    _rt.pAlteredAgentCodeIn = pAgentCodeIn;
                    _rt.pAllAlteredStr = "";
                    _rt.pAllAlteredManageStr = "";
                    _rt.pAppliedReason = pAppliedReason;
                    _rt.pDataChangedFieldJson = "";
                    _rt.pUpdBy = pUpdBy ?? 0;
                    _rt.pAuthBy = pAuthBy ?? 0;

                    _rtn = await _client.SetProcessAccountInfoApplicationAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        #endregion AgentLst

        #region AgentRoveLst

        public async Task<GetAgentRoveListRp> GetAgentRoveLst(GetAgentRoveListRt pRt) {
            GetAgentRoveListRp _rtn = new GetAgentRoveListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentRoveListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentRove_ByRowIDRp> GetAgentRove_ByRowId(long RowID) {
            GetAgentRove_ByRowIDRp _rtn = new GetAgentRove_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentRove_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBaseRp> SetAgentRove(System.Collections.Generic.List<GetAgentRove_ByRowIDResult> pAgentRoveData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentRoveAsync(new SetAgentRoveRt() { pAgentRoveData = pAgentRoveData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentRoveSameCodeRp> GetAgentRoveSameCode(string pAgentCodeOld) {
            GetAgentRoveSameCodeRp _rtn = new GetAgentRoveSameCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentRoveSameCodeAsync(new GetAgentRoveSameCodeRt() { pAgentCodeOld = pAgentCodeOld, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        #endregion AgentRoveLst

        #region AgentRoveTran

        public async Task<SetBaseRp> SetRoveTran(SetRoveTranRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetRoveTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }



        public async Task<GetRoveTran_ByRowIDRp> GetRoveTran_ByRowId(long RowID) {
            GetRoveTran_ByRowIDRp _rtn = new GetRoveTran_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRoveTran_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRoveTranListRp> GetRoveTranList(GetRoveTranListRt pRt) {
            GetRoveTranListRp _rtn = new GetRoveTranListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRoveTranListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion AgentRoveTran

        public async Task<GetNewAgentCodeListRp> GetNewAgentCodeList(GetNewAgentCodeListRt pRt) {
            GetNewAgentCodeListRp _rtn = new GetNewAgentCodeListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetNewAgentCodeListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentListRp> GetAgentList(GetAgentListRt pRt) {
            GetAgentListRp _rtn = new GetAgentListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentAnyTranRp> GetAgentAnyTran(GetAgentAnyTranRt pRt) {
            GetAgentAnyTranRp _rtn = new GetAgentAnyTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bIsOperateNewDbFlow = LoginInfo.wIsOperateNewDbFlow;
                    _rtn = await _client.GetAgentAnyTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentLangRp> GetAgentLang() {
            GetAgentLangRp _rtn = new GetAgentLangRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentLangAsync(new OnlyBaseRt() { bUsrId = LoginInfo.wUserId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSameCodeRp> GetAgentSameCode(string agentCode, string agentCodeOld) {
            GetAgentSameCodeRp _rtn = new GetAgentSameCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentSameCodeAsync(new GetAgentSameCodeRt() { pAgentCode = agentCode, pAgentCodeOld = agentCodeOld, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentExistsRp> GetAgentExists(string pType, string pValue, long pRowId) {
            GetAgentExistsRp _rtn = new GetAgentExistsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentExistsAsync(new GetAgentExistsRt() {
                        pType = pType,
                        pValue = pValue,
                        pRowId = pRowId,
                        bMainCompNo = LoginInfo.wCompMainNo
                    });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        //Rove
        public async Task<SetBaseRp> SetRoveTran(System.Collections.Generic.List<GetRoveListResult> pCustomerData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetRoveTranAsync(new SetRoveTranRt() { pRoveTranData = pCustomerData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GenAccessTokenRp> GenAccessToken(string pParam) {
            GenAccessTokenRp _rtn = new GenAccessTokenRp();
            using (var _client = CreateClient()) {
                try {
                    GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp, bMainCompNo = LoginInfo.wCompMainNo };
                    _rtn = await _client.GenAccessTokenAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetActiveRptRp> GetActiveReport(string pToken) {
            GetActiveRptRp _rtn = new GetActiveRptRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.ActiveRptAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<GetExcelExportRp> GetExcelExport(string pToken) {
            GetExcelExportRp _rtn = new GetExcelExportRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rtn = await _client.ExcelExportAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }


        //Usr SMS
        public async Task<GetUsrSMSGroupSetRp> GetUsrSMSGroupSetAsync(GetUsrSMSRt pRt) {
            GetUsrSMSGroupSetRp _rtn = new GetUsrSMSGroupSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrSMSGroupSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrSMSTel_ByAgentCodeInRp> GetUsrSMSTel_ByAgentCodeInAsync(GetUsrSMSRt pRt) {
            GetUsrSMSTel_ByAgentCodeInRp _rtn = new GetUsrSMSTel_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrSMSTel_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetUsrSMSTel_ByUserRp> GetUsrSMSTel_ByUserAsync(GetUsrSMSRt pRt) {
            GetUsrSMSTel_ByUserRp _rtn = new GetUsrSMSTel_ByUserRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrSMSTel_ByUserAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDocumentByRefRidRp> GetDocumentByRefRid(GetDocumentByRefRidRt pRt) {
            GetDocumentByRefRidRp _rtn = new GetDocumentByRefRidRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByRefRidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetDocument_AgentRp> SetDocumentAsync(SetDocument_AgentRt pSetDocumentRt) {
            SetDocument_AgentRp _rtn = new SetDocument_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pSetDocumentRt.pDocumentModel.Any()) {
                        if (pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt != null) {
                            if (_fileExt.Contains(pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()))
                                pSetDocumentRt.pByteFile = Share.Utils.ResampleJPG(pSetDocumentRt.pByteFile);
                        }
                    }
                    _rtn = await _client.SetDocument_AgentAsync(pSetDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetDocument_AgentRp> SetDocumentWithAgentContractAsync(SetDocumentWithAgentContractRt pSetDocumentRt) {
            SetDocument_AgentRp _rtn = new SetDocument_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pSetDocumentRt.pDocumentModel.Any()) {
                        if (pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt != null) {
                            if (_fileExt.Contains(pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()))
                                pSetDocumentRt.pByteFile = Share.Utils.ResampleJPG(pSetDocumentRt.pByteFile);
                        }
                    }
                    _rtn = await _client.SetDocumentWithAgentContract_AgentAsync(pSetDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetRollingByYearMthRp GetRollingByYearMth(GetRollingByYearMthRt pRt) {
            GetRollingByYearMthRp _rtn = new GetRollingByYearMthRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRollingByYearMth(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentCredit_AgentCodeInRp> GetAgentCredit_AgentCodeIn(GetAgentByCodeInRt pRt) {
            GetAgentCredit_AgentCodeInRp _rtn = new GetAgentCredit_AgentCodeInRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCredit_AgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetJunketLstRp> GetJunketLst() {
            GetJunketLstRp _rtn = new GetJunketLstRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetJunketLstAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentJunketRp> GetAgentJunket(GetByAgentCodeIn pRt) {
            GetAgentJunketRp _rtn = new GetAgentJunketRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentJunketAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentJunketSalesRp> GetAgentJunketSales(GetByAgentCodeIn pRt) {
            GetAgentJunketSalesRp _rtn = new GetAgentJunketSalesRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentJunketSalesAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentJunket_ByRowIDRp> GetAgentJunket_ByRowID(long RowID) {
            GetAgentJunket_ByRowIDRp _rtn = new GetAgentJunket_ByRowIDRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentJunket_ByRowIDAsync(new GetByRowIdRt() { RowID = RowID });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentJunketSales_ByRowIDRp> GetAgentJunketSales_ByRowID(long RowID) {
            GetAgentJunketSales_ByRowIDRp _rtn = new GetAgentJunketSales_ByRowIDRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentJunketSales_ByRowIDAsync(new GetByRowIdRt() { RowID = RowID });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBaseRp> SetAgentJunket(SetAgentJunketRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentJunketAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBaseRp> SetAgentJunketSales(SetAgentJunketSalesRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentJunketSalesAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentSummary_CustomerByAgentCodeRp> GetAgentSummary_CustomerByAgentCode(GetAgentSummary_CustomerByAgentCodeRt pRt) {
            GetAgentSummary_CustomerByAgentCodeRp _rtn = new GetAgentSummary_CustomerByAgentCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummary_CustomerByAgentCodeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetAgentSummary_PaymentSolutionRp GetAgentSummary_PaymentSolution(GetAgentSummary_PaymentSolutionRt pRt) {
            GetAgentSummary_PaymentSolutionRp _rtn = new GetAgentSummary_PaymentSolutionRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummary_PaymentSolution(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummary_PaymentSolutionRp> GetAgentSummary_PaymentSolutionPopUp(GetAgentSummary_PaymentSolutionRt pRt) {
            GetAgentSummary_PaymentSolutionRp _rtn = new GetAgentSummary_PaymentSolutionRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetAgentSummary_PaymentSolutionAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_PaymentSolutionDtlRp GetAgentSummary_PaymentSolutionDtl(GetAgentSummary_PaymentSolutionDtlRt pRt) {
            GetAgentSummary_PaymentSolutionDtlRp _rtn = new GetAgentSummary_PaymentSolutionDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummary_PaymentSolutionDtl(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_TripPointRp GetAgentSummary_TripPoint(GetAgentSummary_TripPointRt pRt) {
            GetAgentSummary_TripPointRp _rtn = new GetAgentSummary_TripPointRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentSummary_TripPoint(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetExpTranByAgentCageRp> GetExpTranByAgentCageTask(GetExpTranByAgentCageRt pRt) {
            GetExpTranByAgentCageRp _rtn = new GetExpTranByAgentCageRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetExpTranByAgentCageAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetExpTran_DtlRp> GetExpTran_DtlTask(GetExpTran_DtlRt pRt) {
            GetExpTran_DtlRp _rtn = new GetExpTran_DtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetExpTran_DtlAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentCompanyStoreCardRp> GetAgentCompanyStoreCard(GetAgentCompanyStoreCardRt pRt) {
            GetAgentCompanyStoreCardRp _rtn = new GetAgentCompanyStoreCardRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentCompanyStoreCardAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentExpCreditRp> GetAgentExpCredit(GetAgentExpCreditRt pRt) {
            GetAgentExpCreditRp _rtn = new GetAgentExpCreditRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentExpCreditAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentPointExpCreditRp> GetAgentPointExpCredit(GetAgentPointExpCreditRt pRt) {
            GetAgentPointExpCreditRp _rtn = new GetAgentPointExpCreditRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentPointExpCreditAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetDLAgentExpCreditRp> GetDLAgentExpCredit(GetDLAgentExpCreditRt pRt) {
            GetDLAgentExpCreditRp _rtn = new AgentService.GetDLAgentExpCreditRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetDLAgentExpCreditAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentExtByAgentCodeInRp GetAgentExtByAgentCodeIn(GetAgentExtByAgentCodeInRt pRt) {
            GetAgentExtByAgentCodeInRp _rtn = new GetAgentExtByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentExtByAgentCodeIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }




        public async Task<GetAgentExtByAgentCodeInRp> GetAgentExtByAgentCodeInAsync(GetAgentExtByAgentCodeInRt pRt) {
            GetAgentExtByAgentCodeInRp _rtn = new GetAgentExtByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentExtByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }





        public async Task<String> SetAgentExpCredit(SetAgentExpCreditRt pRt) {
            string _rtnList = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetAgentExpCreditAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<String> SetAgentExt(SetAgentExtRt pRt) {
            string _rtnList = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetAgentExtAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public GetBTM_Api_EmptyCardRp GetBTM_Api_EmptyCard(GetBTM_Api_EmptyCardRt pRt) {
            GetBTM_Api_EmptyCardRp _rtn = new GetBTM_Api_EmptyCardRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBTM_Api_EmptyCard(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public string GetBTM_Api_CreateCard(GetBTM_Api_CreateCardRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBTM_Api_CreateCard(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetNegativeStoreSendEmail(SetNegativeStoreSendEmailRt pRt) {
            string _rtn = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetNegativeStoreSendEmailAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_RollingAmtByCompRp GetAgentSummary_RollingAmtByComp(GetAgentSummary_RollingAmtByCompRt pRt) {
            GetAgentSummary_RollingAmtByCompRp _rtn = new GetAgentSummary_RollingAmtByCompRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentSummary_RollingAmtByComp(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_RollingAmtByComp_InstantRp GetAgentSummary_RollingAmtByComp_Instant(GetAgentSummary_RollingAmtByComp_InstantRt pRt) {
            GetAgentSummary_RollingAmtByComp_InstantRp _rtn = new GetAgentSummary_RollingAmtByComp_InstantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentSummary_RollingAmtByComp_Instant(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetChipTranByCompRp GetChipTranByComp(GetChipTranByCompRt pRt) {
            GetChipTranByCompRp _rtn = new GetChipTranByCompRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetChipTranByComp(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_MthInterestByCompRp GetAgentSummary_MthInterestByComp(GetAgentSummary_MthInterestByCompRt pRt) {
            GetAgentSummary_MthInterestByCompRp _rtn = new GetAgentSummary_MthInterestByCompRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentSummary_MthInterestByComp(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetCapitalTranDtl_ByCompRp GetCapitalTranDtl_ByComp(GetCapitalTranDtl_ByCompRt pRt) {
            GetCapitalTranDtl_ByCompRp _rtn = new GetCapitalTranDtl_ByCompRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetCapitalTranDtl_ByComp(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentCommDrinkDtl_AgentRp GetAgentCommDrinkDtl_Agent(GetAgentCommDrinkDtl_AgentRt pRt) {
            GetAgentCommDrinkDtl_AgentRp _rtn = new GetAgentCommDrinkDtl_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentCommDrinkDtl_Agent(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditControlLabelDisplay_ByAgentCodeInRp> GetCreditControlLabelDisplay_ByAgentCodeInAsync(GetCreditControlLabelDisplay_ByAgentCodeInRt pRt) {
            GetCreditControlLabelDisplay_ByAgentCodeInRp _rtn = new GetCreditControlLabelDisplay_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetCreditControlLabelDisplay_ByAgentCodeInAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentTypeRatioRp> GetAgentTypeRatioAsync(GetAgentTypeRatioRt pRt) {
            GetAgentTypeRatioRp _rtn = new GetAgentTypeRatioRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentTypeRatioAsync(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentTypeRatioV2Rp> GetAgentTypeRatioV2Async(GetAgentTypeRatioV2Rt pRt) {
            GetAgentTypeRatioV2Rp _rtn = new GetAgentTypeRatioV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentTypeRatioV2Async(pRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentSummary_CreditRollRatioRp> GetAgentSummary_CreditRollRatioAsync(GetAgentSummary_CreditRollRatioRt pRt) {
            GetAgentSummary_CreditRollRatioRp _rtn = new GetAgentSummary_CreditRollRatioRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentSummary_CreditRollRatioAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetLargeSizeImagesRp> GetLargeSizeImages() {
            GetLargeSizeImagesRp _rtn = new GetLargeSizeImagesRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLargeSizeImagesAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRt pRt) {
            GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp _rtn = new GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetQuestByAgentCodeInRp GetQuestByAgentCodeIn(GetQuestByAgentCodeInRt pRt) {
            GetQuestByAgentCodeInRp _rtn = new GetQuestByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetQuestByAgentCodeIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetRoveListRp> GetRoveListAsync(GetRoveListRt pRt) {
            GetRoveListRp _rtn = new GetRoveListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.pLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetRoveListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetRoveDtlListRp> GetRoveDtlListAsync(GetRoveDtlListRt pRt) {
            GetRoveDtlListRp _rtn = new GetRoveDtlListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRoveDtlListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetRoveRp> SetRove(SetRoveRt pRt) {
            SetRoveRp _rtn = new SetRoveRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetRoveAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetQuestByAgentCodeInRp> GetQuestByAgentCodeInAsync(GetQuestByAgentCodeInRt pRt) {
            GetQuestByAgentCodeInRp _rtn = new GetQuestByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetQuestByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetAgentFollowRp GetAgentFollow(GetAgentFollowRt pRt) {
            GetAgentFollowRp _rtn = new GetAgentFollowRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentFollow(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetAgentFollowDtlRp GetAgentFollowDtl(GetAgentFollowDtlRt pRt) {
            GetAgentFollowDtlRp _rtn = new GetAgentFollowDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentFollowDtl(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentFollowRp> GetAgentFollowAsync(GetAgentFollowRt pRt) {
            GetAgentFollowRp _rtn = new GetAgentFollowRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentFollowAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentFollowDtlRp> GetAgentFollowDtlAsync(GetAgentFollowDtlRt pRt) {
            GetAgentFollowDtlRp _rtn = new GetAgentFollowDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentFollowDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetStaffFollowLstRp GetStaffFollowLst(GetStaffFollowLstRt pRt) {
            GetStaffFollowLstRp _rtn = new GetStaffFollowLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetStaffFollowLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetStaffFollowDtlRp GetStaffFollowDtl(GetStaffFollowDtlRt pRt) {
            GetStaffFollowDtlRp _rtn = new GetStaffFollowDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetStaffFollowDtl(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetStaffFollowLstRp> GetStaffFollowLstAsync(GetStaffFollowLstRt pRt) {
            GetStaffFollowLstRp _rtn = new GetStaffFollowLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetStaffFollowLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetStaffFollowDtlRp> GetStaffFollowDtlAsync(GetStaffFollowDtlRt pRt) {
            GetStaffFollowDtlRp _rtn = new GetStaffFollowDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetStaffFollowDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTeamList_AgentRp> GetTeamList_Agent(GetTeamList_AgentRt pRt) {
            GetTeamList_AgentRp _rtn = new GetTeamList_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetTeamList_AgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTeamMemberListByAgentRp> GetTeamMemberListByAgent(GetTeamMemberListByAgentRt pRt) {
            GetTeamMemberListByAgentRp _rtn = new GetTeamMemberListByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetTeamMemberListByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetTeamMemberList_AgentRp> GetTeamMemberList_Agent(GetTeamMemberList_AgentRt pRt) {
            GetTeamMemberList_AgentRp _rtn = new GetTeamMemberList_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetTeamMemberList_AgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetAgentFollowInfoRp> SetAgentFollowInfo(SetAgentFollowInfoRt pRt) {
            SetAgentFollowInfoRp _rtn = new SetAgentFollowInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetAgentFollowInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetStaffFollowInfoRp> SetStaffAgentFollow(SetStaffFollowInfoRt pRt) {
            SetStaffFollowInfoRp _rtn = new SetStaffFollowInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetStaffAgentFollowAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetRoveCountryMappingRp GetRoveCountryMapping() {
            GetRoveCountryMappingRp _rtn = new GetRoveCountryMappingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRoveCountryMapping();
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }


        #region CustBlackListLst

        public async Task<GetCustBlackListListRp> GetCustBlackListLst(GetCustBlackListListRt pRt) {
            GetCustBlackListListRp _rtn = new GetCustBlackListListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCustBlackListListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustBlackList_ByRowIDRp> GetCustBlackList_ByRowId(long RowID) {
            GetCustBlackList_ByRowIDRp _rtn = new GetCustBlackList_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustBlackList_ByRowIdAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBaseRp> SetCustBlackList(System.Collections.Generic.List<GetCustBlackList_ByRowIDResult> pCustBlackListData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCustBlackListAsync(new SetCustBlackListRt() { pCustBlackListData = pCustBlackListData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        #endregion CustBlackListLst

        public async Task<MergeRoveTranRp> MergeRoveTran(MergeRoveTranRt pRt) {
            MergeRoveTranRp _rtn = new MergeRoveTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.MergeRoveTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentContactRp> GetAgentContact(GetAgentContactRt pRt) {
            GetAgentContactRp _rtn = new GetAgentContactRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentContactAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<String> SetAgentContact(SetAgentContactRt pRt) {
            string _rtnList = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetAgentContactAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetCreditControlAgentRp> GetCreditControlAgentAsync(GetCreditControlAgentRt pRt) {
            GetCreditControlAgentRp _rtn = new GetCreditControlAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCreditControlAgentAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentRemarkHis_ByUsrRIDRp> GetAgentRemarkHis_ByUsrRIDAsync(GetAgentRemarkHis_ByUsrRIDRt pRt) {
            GetAgentRemarkHis_ByUsrRIDRp _rtn = new GetAgentRemarkHis_ByUsrRIDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentRemarkHis_ByUsrRIDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetCustomerChipTranInfoRp> GetCustomerChipTranInfo(GetCustomerChipTranInfoRt pRt) {
            GetCustomerChipTranInfoRp _rtn = new GetCustomerChipTranInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCustomerChipTranInfoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetCustomerBalChipTranDtlRp GetCustomerBalChipTranDtl(GetCustomerBalChipTranDtlRt pRt) {
            GetCustomerBalChipTranDtlRp _rtn = new GetCustomerBalChipTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetCustomerBalChipTranDtl(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetCustomerWalletInfoRp GetCustomerWalletInfo(GetCustomerWalletInfoRt pRt) {
            GetCustomerWalletInfoRp _rtn = new GetCustomerWalletInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetCustomerWalletInfo(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetAgentContactMethodLstByAgentRp GetAgentContactMethodLstByAgent(GetAgentContactMethodLstByAgentRt pRt) {
            GetAgentContactMethodLstByAgentRp _rtn = new GetAgentContactMethodLstByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentContactMethodLstByAgent(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetAgentContactMethodRp GetAgentContactMethod(GetAgentContactMethodRt pRt) {
            GetAgentContactMethodRp _rtn = new GetAgentContactMethodRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentContactMethod(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public SetAgentContactMethodRp SetAgentContactMethod(SetAgentContactMethodRt pRt) {
            SetAgentContactMethodRp _rtn = new SetAgentContactMethodRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetAgentContactMethod(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetGroupMarkerSetRp> GetGroupMarkerSetAsync(GetGroupMarkerSetRt pRt) {
            GetGroupMarkerSetRp _rtn = new GetGroupMarkerSetRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetGroupMarkerSetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public SetGroupMarkerSetRp SetGroupMarkerSet(SetGroupMarkerSetRt pRt) {
            SetGroupMarkerSetRp _rtn = new SetGroupMarkerSetRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetGroupMarkerSet(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummary_ExpTranRp> GetAgentSummary_ExpTranAsync(GetAgentSummary_ExpTranRt pRt) {
            GetAgentSummary_ExpTranRp _rtn = new GetAgentSummary_ExpTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummary_ExpTranAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }
        public GetAgentCommentRp GetAgentComment(GetAgentCommentRt pRt) {
            GetAgentCommentRp _rtn = new GetAgentCommentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetAgentComment(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<SUNCRM_GetAgentPerformanceRp> SUNCRM_GetAgentPerformanceAsync(GetAgentCRMDashboardByKeyRt pRt) {
            SUNCRM_GetAgentPerformanceRp _rtn = new SUNCRM_GetAgentPerformanceRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SUNCRM_GetAgentPerformanceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<SUNCRM_GetAgentPerformance_RollingRp> SUNCRM_GetAgentPerformance_RollingAsync(GetAgentCRMDashboardByKeyRt pRt) {
            SUNCRM_GetAgentPerformance_RollingRp _rtn = new SUNCRM_GetAgentPerformance_RollingRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SUNCRM_GetAgentPerformance_RollingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<SUNCRM_GetAgentLastActivityRp> SUNCRM_GetAgentLastActivityAsync(GetAgentCRMDashboardByKeyRt pRt) {
            SUNCRM_GetAgentLastActivityRp _rtn = new SUNCRM_GetAgentLastActivityRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SUNCRM_GetAgentLastActivityAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }


        public async Task<GetCRMAgentCheckInRp> GetCRMAgentCheckInAsync(GetCRMAgentCheckInRt pRt) {
            GetCRMAgentCheckInRp _rtn = new GetCRMAgentCheckInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCRMAgentCheckInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentIdentityLstRp> GetAgentIdentityLst(GetAgentIdentityLstRt pRt) {
            GetAgentIdentityLstRp _rtn = new GetAgentIdentityLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentIdentityLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<string> SetAgentIdentity(SetAgentIdentityRt pRt) {
            string _rtnList = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnList = await _client.SetAgentIdentityAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtnList;
        }

        public async Task<GetAgentWinLossByYearsRp> GetAgentWinLossByYears(GetAgentWinLossByYearsRt pRt) {
            GetAgentWinLossByYearsRp _rtn = new GetAgentWinLossByYearsRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentWinLossByYearsAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentPerferenceRp> GetAgentPerference(GetAgentPerferenceRt pRt) {
            GetAgentPerferenceRp _rtn = new GetAgentPerferenceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentPerferenceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentMeetUpRp> GetAgentMeetUp(GetAgentMeetUpRt pRt) {
            GetAgentMeetUpRp _rtn = new GetAgentMeetUpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentMeetUpAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentSummary_MDBossRp> GetAgentSummary_MDBoss(GetAgentSummary_MDBossRt pRt) {
            GetAgentSummary_MDBossRp _rtn = new GetAgentSummary_MDBossRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bMainCageCodeIn = LoginInfo.wCageMainCodeIn;
                    _rtn = await _client.GetAgentSummary_MDBossAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetAgentContractLstRp> GetAgentContractLst(GetAgentContractLstRt pRt) {
            GetAgentContractLstRp _rtn = new GetAgentContractLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentContractLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentFollowDtl_ByAgentCodeInRp> GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt) {
            GetAgentFollowDtl_ByAgentCodeInRp _rtn = new GetAgentFollowDtl_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentFollowDtl_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetRoveIdentity_ByTranNoRp> GetRoveIdentity_ByTranNoAsync(GetRoveIdentity_ByTranNoRt pRt) {
            GetRoveIdentity_ByTranNoRp _rtn = new GetRoveIdentity_ByTranNoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRoveIdentity_ByTranNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetRoveIdentity_ByRefRIDRp> GetRoveIdentity_ByRefRIDAsync(GetRoveIdentity_ByRefRIDRt pRt) {
            GetRoveIdentity_ByRefRIDRp _rtn = new GetRoveIdentity_ByRefRIDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRoveIdentity_ByRefRIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public GetRoveListRp GetRoveList(GetRoveListRt pRt) {
            GetRoveListRp _rtn = new GetRoveListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.pLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetRoveList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomerMemberClubRp> GetCustomerMemberClub(GetCustomerMemberClubRt pRt) {
            GetCustomerMemberClubRp _rp = new GetCustomerMemberClubRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetCustomerMemberClubAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<string> SetCustomerMemberClub(SetCustomerMemberClubRt pRt) {
            string _msg = String.Empty;
            using (var _client = CreateClient()) {
                try {
                    _msg = await _client.SetCustomerMemberClubAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _msg;
        }

        public async Task<GetAgentAccountTypeTranListRp> GetAgentAccountTypeTranList(GetAgentAccountTypeTranListRt pRt) {
            GetAgentAccountTypeTranListRp _rp = new GetAgentAccountTypeTranListRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentAccountTypeTranListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetExpenseTotalAmountRp> GetExpenseTotalAmount(GetByAgentCodeIn pRt) {
            GetExpenseTotalAmountRp _rp = new GetExpenseTotalAmountRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetExpenseTotalAmountAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDAgentList_MDDRp> GetMDAgentList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentList_MDDRp _rp = new GetMDAgentList_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDAgentList_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDAgentNewAssignList_MDDRp> GetMDAgentNewAssignList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentNewAssignList_MDDRp _rp = new GetMDAgentNewAssignList_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDAgentNewAssignList_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetMDAgentTransferList_MDDRp> GetMDAgentTransferList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentTransferList_MDDRp _rp = new GetMDAgentTransferList_MDDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMDAgentTransferList_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentSummary_CheckInDetailRp> GetAgentSummary_CheckInDetail(GetByAgentCodeIn pRt) {
            GetAgentSummary_CheckInDetailRp _rp = new GetAgentSummary_CheckInDetailRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentSummary_CheckInDetailAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentPreferenceByAgentRp> GetAgentPreferenceByAgent(GetByAgentCodeIn pRt) {
            GetAgentPreferenceByAgentRp _rp = new GetAgentPreferenceByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentPreferenceByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentContactSituationByAgentRp> GetAgentContactSituationByAgent(GetByAgentCodeIn pRt) {
            GetAgentContactSituationByAgentRp _rp = new GetAgentContactSituationByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentContactSituationByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentContactLstRp> GetAgentContactLst(GetAgentContactLstRt pRt) {
            GetAgentContactLstRp _rp = new GetAgentContactLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentContactLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentContactByAgentRp> GetAgentContactByAgent(GetAgentContactByAgentRt pRt) {
            GetAgentContactByAgentRp _rp = new GetAgentContactByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentContactByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentCommentSituationByAgentRp> GetAgentCommentSituationByAgent(GetByAgentCodeIn pRt) {
            GetAgentCommentSituationByAgentRp _rp = new GetAgentCommentSituationByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentCommentSituationByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetComplaintLstRp> GetComplaintLst(GetComplaintLstRt pRt) {
            GetComplaintLstRp _rp = new GetComplaintLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetComplaintLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetComplaintByAgentRp> GetComplaintByAgent(GetComplaintByAgentRt pRt) {
            GetComplaintByAgentRp _rp = new GetComplaintByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetComplaintByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAdviceLstRp> GetAdviceLst(GetAdviceLstRt pRt) {
            GetAdviceLstRp _rp = new GetAdviceLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAdviceLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAdviceByAgentRp> GetAdviceByAgent(GetAdviceByAgentRt pRt) {
            GetAdviceByAgentRp _rp = new GetAdviceByAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAdviceByAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetDocumentByRefRid_MDDRp> GetDocumentByRefRid_MDD(GetDocumentByRefRid_MDDRt pRt) {
            GetDocumentByRefRid_MDDRp _rtn = new GetDocumentByRefRid_MDDRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByRefRid_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetMDWinLossMthDtl_MDDRp> GetMDWinLossMthDtl_MDD(GetMDWinLossMthDtl_MDDRt pRt) {
            GetMDWinLossMthDtl_MDDRp _rtn = new GetMDWinLossMthDtl_MDDRp();

            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMDWinLossMthDtl_MDDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetAgentCreditLabelRp> GetAgentCreditLabel(GetByAgentCodeIn pRt) {
            GetAgentCreditLabelRp _rp = new GetAgentCreditLabelRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentCreditLabelAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentContactByAgentCodeInRp> GetAgentContactByAgentCodeIn(GetByAgentCodeIn pRt) {
            GetAgentContactByAgentCodeInRp _rp = new GetAgentContactByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentContactByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetCRMAgentSMSPreferenceRp> GetCRMAgentSMSPreferenceAsync(GetCRMAgentSMSPreferenceRt pRt) {
            GetCRMAgentSMSPreferenceRp _rtn = new GetCRMAgentSMSPreferenceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCRMAgentSMSPreferenceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<SetCRMAgentSMSPreferenceRp> SetCRMAgentSMSPreferenceAsync(SetCRMAgentSMSPreferenceRt pRt) {
            SetCRMAgentSMSPreferenceRp _rtn = new SetCRMAgentSMSPreferenceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCRMAgentSMSPreferenceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSMSAgentFollowRp> GetSMSAgentFollowAsync(GetSMSAgentFollowRt pRt) {
            GetSMSAgentFollowRp _rp = new GetSMSAgentFollowRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetSMSAgentFollowAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public GetSMSAgentFollowRp GetSMSAgentFollow(GetSMSAgentFollowRt pRt) {
            GetSMSAgentFollowRp _rp = new GetSMSAgentFollowRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetSMSAgentFollow(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public GetCustWinLossTranLogRp GetCustWinLossTranLog(GetCustWinLossTranLogRt pRt) {
            GetCustWinLossTranLogRp _rp = new GetCustWinLossTranLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetCustWinLossTranLog(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }
        public GetCustWinLossTranEditLogRp GetCustWinLossTranEditLog(GetCustWinLossTranEditLogRt pRt) {
            GetCustWinLossTranEditLogRp _rp = new GetCustWinLossTranEditLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetCustWinLossTranEditLog(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<SetDocument_AgentRp> SetDocumentTmpAsync(SetDocument_AgentRt pSetDocumentRt, double imgSize) {
            SetDocument_AgentRp _rtn = new SetDocument_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pSetDocumentRt.pDocumentModel.Any()) {
                        if (pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt != null) {
                            if (_fileExt.Contains(pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()))
                                pSetDocumentRt.pByteFile = Share.Utils.ResampleJPG(pSetDocumentRt.pByteFile, imgSize);
                        }
                    }
                    _rtn = await _client.SetDocument_AgentAsync(pSetDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public SetDocument_AgentRp SetDocumentTmp(SetDocument_AgentRt pSetDocumentRt, double imgSize) {
            SetDocument_AgentRp _rtn = new SetDocument_AgentRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pSetDocumentRt.pDocumentModel.Any()) {
                        if (pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt != null) {
                            if (_fileExt.Contains(pSetDocumentRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()))
                                pSetDocumentRt.pByteFile = Share.Utils.ResampleJPG(pSetDocumentRt.pByteFile, imgSize);
                        }
                    }
                    _rtn = _client.SetDocument_Agent(pSetDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetDocumentByIdRp> GetDocumentByIdAsync(long pRowID) {
            GetDocumentByIdRp _rp = new GetDocumentByIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetDocumentByIdAsync(pRowID);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetImagesWithoutThumbRp> GetImagesWithoutThumbAsync() {
            GetImagesWithoutThumbRp _rp = new GetImagesWithoutThumbRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetImagesWithoutThumbAsync();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentSummary_ExpTran_ByExpCategoryRp> GetAgentSummary_ExpTran_ByExpCategoryAsync(GetAgentSummary_ExpTran_ByExpCategoryRt pRt) {
            GetAgentSummary_ExpTran_ByExpCategoryRp _rp = new GetAgentSummary_ExpTran_ByExpCategoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentSummary_ExpTran_ByExpCategoryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentAccountTypeTranV2LstRp> GetAgentAccountTypeTranV2Lst(GetAgentAccountTypeTranV2LstRt pRt) {
            GetAgentAccountTypeTranV2LstRp _rp = new GetAgentAccountTypeTranV2LstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentAccountTypeTranV2LstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetIOUTran_ByGuidRp> GetIOUTran_ByGuidAsync(GetIOUTran_ByGuidRt pRt) {
            GetIOUTran_ByGuidRp _rp = new GetIOUTran_ByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetIOUTran_ByGuidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentSummaryCredit_UpLvl_V3Rp> GetAgentSummaryCredit_UpLvl_V3Async(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt) {
            GetAgentSummaryCredit_UpLvl_V3Rp _rp = new GetAgentSummaryCredit_UpLvl_V3Rp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentSummaryCredit_UpLvl_V3Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetIOUContractNoRp> GetIOUContractNoAsync(GetIOUContractNoRt pRt) {
            GetIOUContractNoRp _rp = new GetIOUContractNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetIOUContractNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetSMSIntroduceFollowStaffTemplateTypeRp> GetSMSIntroduceFollowStaffTemplateType(GetSMSIntroduceFollowStaffTemplateTypeRt pRt) {
            GetSMSIntroduceFollowStaffTemplateTypeRp _rp = new GetSMSIntroduceFollowStaffTemplateTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetSMSIntroduceFollowStaffTemplateTypeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rp> GetAgentFollowDtl_SMS_WELCOME_LVL4TO9(GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rt pRt) {
            GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rp _rp = new GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Rp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentFollowDtl_SMS_WELCOME_LVL4TO9Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<ProcessAgentTypeImportRp> ProcessAgentTypeImportAsync(ProcessAgentTypeImportRt pRt) {
            ProcessAgentTypeImportRp _rp = new ProcessAgentTypeImportRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.ProcessAgentTypeImportAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentTypeImportListRp> GetAgentTypeImportListAsync(GetAgentTypeImportListRt pRt) {
            GetAgentTypeImportListRp _rp = new GetAgentTypeImportListRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentTypeImportListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentTypeImportDtlRp> GetAgentTypeImportDtlAsync(GetAgentTypeImportDtlRt pRt) {
            GetAgentTypeImportDtlRp _rp = new GetAgentTypeImportDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentTypeImportDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public GetCRMBookingSummaryForAgentRp GetCRMBookingSummaryForAgent(GetCRMBookingSummaryForAgentRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetCRMBookingSummaryForAgent(pRt);
            }
        }

        public async Task<GetAgentFollowHistoryRp> GetAgentFollowHistoryAsync(GetAgentFollowHistoryRt pRt) {
            GetAgentFollowHistoryRp _rp = new GetAgentFollowHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetAgentFollowHistoryAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<GetAgentAuthAccessLstRp> GetAgentAuthAccessLstAsync(GetAgentAuthAccessLstRt pRt) {
            GetAgentAuthAccessLstRp _rp = new GetAgentAuthAccessLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rp = await _client.GetAgentAuthAccessLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<SetBaseRp> SetAgentAuthAccess(SetAgentAuthAccessRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentAuthAccessAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetFollowUserByUsrIdRp> GetFollowUserByUsrId(GetFollowUserByUsrIdRt pRt) {
            GetFollowUserByUsrIdRp _rp = new GetFollowUserByUsrIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetFollowUserByUsrIdAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<SetBaseRp> GenAgentSpecialCreateSMS(GenAgentSpecialCreateSMSRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GenAgentSpecialCreateSMSAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetExpTranSummaryByAgentCageRp GetExpTranSummaryByAgentCage(GetExpTranSummaryByAgentCageRt pRt) {
            GetExpTranSummaryByAgentCageRp _rtn = new GetExpTranSummaryByAgentCageRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetExpTranSummaryByAgentCage(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOURejectLogRp> GetIOURejectLog(GetIOURejectLogRt pRt) {
            GetIOURejectLogRp _rp = new GetIOURejectLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetIOURejectLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<SetIOURejectLogRp> SetIOURejectLog(SetIOURejectLogRt pRt) {
            SetIOURejectLogRp _rp = new SetIOURejectLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetIOURejectLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public GetUsr_ByRowIDForAgentRp GetUsr_ByRowId(long RowID) {
            GetUsr_ByRowIDForAgentRp _rtn = new GetUsr_ByRowIDForAgentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUsr_ByRowId(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetProcessAgentStatusChangeSMS(SetProcessAgentStatusChangeSMSRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rp = await _client.SetProcessAgentStatusChangeSMSAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;

        }

        public SetBaseRp CheckAgentIsCreateQualified(CheckAgentIsCreateQualifiedRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.CheckAgentIsCreateQualified(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rp;
        }

        public async Task<SetApiGoogleTranslateRp> SetApiGoogleTranslate(SetApiGoogleTranslateRt pRt) {
            SetApiGoogleTranslateRp _rtn = new SetApiGoogleTranslateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetApiGoogleTranslateAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRemittanceTranListRp> GetRemittanceTranList(GetRemittanceTranListRt pRt) {
            GetRemittanceTranListRp _rtn = new GetRemittanceTranListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRemittanceTranListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRemittanceLabelRp> GetRemittanceLabelAsync(GetByAgentCodeIn pRt) {
            GetRemittanceLabelRp _rtn = new GetRemittanceLabelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRemittanceLabelAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        #region BlackListLst

        public async Task<GetBlackListListRp> GetBlackListLst(GetBlackListListRt pRt) {
            GetBlackListListRp _rtn = new GetBlackListListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetBlackListListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetBlackList_ByRowIDRp> GetBlackList_ByRowID(long RowID) {
            GetBlackList_ByRowIDRp _rtn = new GetBlackList_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBlackList_ByRowIDAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBaseRp> SetBlackList(System.Collections.Generic.List<GetBlackList_ByRowIDResult> pBlackListData, char pActionType) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetBlackListAsync(new SetBlackListRt() { pBlackListData = pBlackListData.ToArray(), bActionType = pActionType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetBlackListImportDtlRp> GetBlackListImportDtl(GetBlackListImportDtlRt pRt) {
            GetBlackListImportDtlRp _rtn = new GetBlackListImportDtlRp();
            using (var _client = CreateClient()) {
                try {
                    //pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetBlackListImportDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetBlackListImportLstRp> GetBlackListImportLst(GetBlackListImportLstRt pRt) {
            GetBlackListImportLstRp _rtn = new GetBlackListImportLstRp();
            using (var _client = CreateClient()) {
                try {
                    //pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetBlackListImportLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<SetBlackListImportRp> SetBlackListImport(SetBlackListImportRt pRt) {
            SetBlackListImportRp _rtn = new SetBlackListImportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetBlackListImportAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetBlackListByIDNoInEmployeeBlackListRp> GetBlackListByIDNoInEmployeeBlackList(GetBlackListByIDNoInEmployeeBlackListRt pRt) {
            GetBlackListByIDNoInEmployeeBlackListRp _rtn = new GetBlackListByIDNoInEmployeeBlackListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBlackListByIDNoInEmployeeBlackListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
        #endregion BlackListLst

        #region SUNERP

        public async Task<GetAgentSummaryProfileNotifyByAgentCodeInRp> GetAgentSummaryProfileNotifyByAgentCodeIn(GetAgentSummaryProfileNotifyByAgentCodeInRt pRt) {
            GetAgentSummaryProfileNotifyByAgentCodeInRp _rtn = new GetAgentSummaryProfileNotifyByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentSummaryProfileNotifyByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion


        public async Task<GetAgentAppsAuthAccessRp> GetAgentAppsAuthAccessAsync(GetAgentAppsAuthAccessRt pRt) {
            GetAgentAppsAuthAccessRp _rtn = new GetAgentAppsAuthAccessRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentAppsAuthAccessAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetAgentAppsAuthAccessRp> SetAgentAppsAuthAccessAsync(SetAgentAppsAuthAccessRt pRt) {
            SetAgentAppsAuthAccessRp _rtn = new SetAgentAppsAuthAccessRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetAgentAppsAuthAccessAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SendTelbAgentWebPasswordSMSRp> SendTelbAgentWebPasswordSMSAsync(SendTelbAgentWebPasswordSMSRt pRt) {
            SendTelbAgentWebPasswordSMSRp _rtn = new SendTelbAgentWebPasswordSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SendTelbAgentWebPasswordSMSAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetProcessAgentAccountType(SetProcessAgentAccountTypeRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessAgentAccountTypeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessManualAgentAccountTypeV4Rp> SetProcessManualAgentAccountTypeV4(SetProcessManualAgentAccountTypeV4Rt pRt) {
            SetProcessManualAgentAccountTypeV4Rp _rtn = new SetProcessManualAgentAccountTypeV4Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessManualAgentAccountTypeV4Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<GetAgentAccTypeInfoByAgentCodeInV4Rp> GetAgentAccTypeInfoByAgentCodeInV4(GetAgentAccTypeInfoByAgentCodeInV4Rt pRt) {
            GetAgentAccTypeInfoByAgentCodeInV4Rp _rtn = new GetAgentAccTypeInfoByAgentCodeInV4Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentAccTypeInfoByAgentCodeInV4Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentUpLvlAccountTypeByAgentCodeInRp> GetAgentUpLvlAccountTypeByAgentCodeIn(GetByAgentCodeIn pRt) {
            GetAgentUpLvlAccountTypeByAgentCodeInRp _rtn = new GetAgentUpLvlAccountTypeByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentUpLvlAccountTypeByAgentCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentAccountTypeLabelRp> GetAgentAccountTypeLabel(GetAgentAccountTypeLabelRt pRt) {
            GetAgentAccountTypeLabelRp _rtn = new GetAgentAccountTypeLabelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentAccountTypeLabelAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentTypeLabelEliteRp> GetAgentTypeLabelElite(GetAgentTypeLabelEliteRt pRt) {
            GetAgentTypeLabelEliteRp _rtn = new GetAgentTypeLabelEliteRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentTypeLabelEliteAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<SendTelbAgentResetWebPasswordSMSRp> SendTelbAgentResetWebPasswordSMSAsync(SendTelbAgentResetWebPasswordSMSRt pRt) {
            SendTelbAgentResetWebPasswordSMSRp _rtn = new SendTelbAgentResetWebPasswordSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SendTelbAgentResetWebPasswordSMSAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public SetBaseRp ImmediatelyAgentAccountTypeUpDownV4(ImmediatelyAgentAccountTypeUpDownV4Rt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ImmediatelyAgentAccountTypeUpDownV4(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetAgentAccTypeLogRp GetAgentAccTypeLog(GetAgentAccTypeLogRt pRt) {
            GetAgentAccTypeLogRp _rtn = new GetAgentAccTypeLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAccTypeLog(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public CheckAgentIsCategoryInActiveWhiteListRp CheckAgentIsCategoryInActiveWhiteList(CheckAgentIsCategoryInActiveWhiteListRt pRt) {
            CheckAgentIsCategoryInActiveWhiteListRp _rtn = new CheckAgentIsCategoryInActiveWhiteListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.CheckAgentIsCategoryInActiveWhiteList(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }


        public GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rtn = new GetBlackListInfoByMatchKeyV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBlackListInfoByMatchKeyV2(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2Async(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rtn = new GetBlackListInfoByMatchKeyV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBlackListInfoByMatchKeyV2Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }


        public GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pGetDocumentByCategoryTypeRt) {
            GetDocumentByCategoryTypeRp _rtn = new GetDocumentByCategoryTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetDocumentByCategoryType(pGetDocumentByCategoryTypeRt);
                    if (_rtn.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rtn.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByCategoryTypeResult wResult in _rtn.wLst) {
                            System.Data.Linq.Binary bin = wResult.wFileData;
                            _wByteFileLst[i] = bin.ToArray();
                            //  wResult.wFileDataByte = bin.ToArray();
                            i++;
                        }
                        _rtn.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public CheckAgentAccAppFormVisibilityRp CheckAgentAccAppFormVisibility(CheckAgentAccAppFormVisibilityRt pRt) {
            CheckAgentAccAppFormVisibilityRp _rtn = new CheckAgentAccAppFormVisibilityRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.CheckAgentAccAppFormVisibility(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public GetLookUpItemListByTypesRp GetLookUpItemListByTypes(GetLookUpItemListByTypesRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.GetLookUpItemListByTypes(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<SetProcessImportManualAgentAccountTypeV4Rp> SetProcessImportManualAgentAccountTypeV4(SetProcessImportManualAgentAccountTypeV4Rt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.SetProcessImportManualAgentAccountTypeV4Async(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        public async Task<GetSunPosExpTranListRp> GetSunPosExpTranList(GetSunPosExpTranListRt pRt) {
            GetSunPosExpTranListRp _rtn = new GetSunPosExpTranListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetSunPosExpTranListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetSunPosExpTranSummaryByAgentCageRp GetSunPosExpTranSummaryByAgentCage(GetSunPosExpTranSummaryByAgentCageRt pRt) {
            GetSunPosExpTranSummaryByAgentCageRp _rtn = new GetSunPosExpTranSummaryByAgentCageRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetSunPosExpTranSummaryByAgentCage(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSunPosExpTranDtlRp> GetSunPosExpTranDtl(GetSunPosExpTranDtlRt pRt) {
            GetSunPosExpTranDtlRp _rtn = new GetSunPosExpTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = await _client.GetSunPosExpTranDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public SetUnlockFinanceAppAgentTelRp SetUnlockFinanceAppAgentTel(SetUnlockFinanceAppAgentTelRt pRt) {
            SetUnlockFinanceAppAgentTelRp _rtn = new SetUnlockFinanceAppAgentTelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetUnlockFinanceAppAgentTel(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetFinanceAppsAgentTelLockRp GetFinanceAppsAgentTelLock(GetFinanceAppsAgentTelLockRt pRt) {
            GetFinanceAppsAgentTelLockRp _rtn = new GetFinanceAppsAgentTelLockRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetFinanceAppsAgentTelLock(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public CheckAccountInfoApplicationByAgentCodeInRp CheckAccountInfoApplicationByAgentCodeIn(CheckAccountInfoApplicationByAgentCodeInRt pRt) {
            CheckAccountInfoApplicationByAgentCodeInRp _rtn = new CheckAccountInfoApplicationByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.CheckAccountInfoApplicationByAgentCodeIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
