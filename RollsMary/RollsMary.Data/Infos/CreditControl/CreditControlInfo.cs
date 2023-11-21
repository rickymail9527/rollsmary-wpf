using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.CoreContext;
using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Data.RequestModels.CreditControl;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.CreditControl {

    public class CreditControlInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        public List<GetCreditControlAgentListResult> GetCreditControlAgentList(GetCreditControlAgentListRt pRt, ref string pMsg) {
            List<GetCreditControlAgentListResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentList(pRt.pType,
                        pRt.pShowSubsidiary,
                        pRt.pAgentCodeIn,
                        pRt.pTeam,
                        pRt.pLabel,
                        pRt.pOnlyOverdue,
                        pRt.pIsBookmark,
                        pRt.pNotShowHoldComm,
                        pRt.pFailFm,
                        pRt.pFailTo,
                        pRt.pDisConnectFm,
                        pRt.pDisConnectTo,
                        pRt.pAppointmentFm,
                        pRt.pAppointmentTo,
                        pRt.pDayPassedFm,
                        pRt.pDayPassedTo,
                        pRt.pNoReturnFm,
                        pRt.pNoReturnTo,
                        pRt.pOutStandingPenaltyFm,
                        pRt.pOutStandingPenaltyTo,
                        pRt.pOverdueFm,
                        pRt.pOverdueTo,
                        pRt.pOverdueOrderPc,
                        pRt.pOverdueAmtPc,
                        pRt.pCreditExpDay,
                        pRt.pAppointmentDateFm,
                        pRt.pAppointmentDateTo,
                        pRt.pFollowDateFm,
                        pRt.pFollowDateTo,
                        pRt.pSolutionExpDateFm,
                        pRt.pSolutionExpDateTo,
                        pRt.pBadDebtOnly,
                        pRt.pFreezeOnly,
                        pRt.pShowALL,
                        pRt.pCheckPlan,
                        pRt.pAppointmentStatus,
                        pRt.pLineGrp
                        ).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentListV2Result> GetCreditControlAgentListV2(GetCreditControlAgentListV2Rt pRt, ref string pMsg) {
            List<GetCreditControlAgentListV2Result> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCreditControlAgentListV2(pRt.pType,
                        pRt.pShowSubsidiary,
                        pRt.pShowType,
                        pRt.pAgentCodeIn,
                        pRt.pTeam,
                        pRt.pLabel,
                        pRt.pOnlyOverdue,
                        pRt.pIsBookmark,
                        pRt.pNotShowHoldComm,
                        pRt.pFailFm,
                        pRt.pFailTo,
                        pRt.pDisConnectFm,
                        pRt.pDisConnectTo,
                        pRt.pAppointmentFm,
                        pRt.pAppointmentTo,
                        pRt.pDayPassedFm,
                        pRt.pDayPassedTo,
                        pRt.pNoReturnFm,
                        pRt.pNoReturnTo,
                        pRt.pOutStandingPenaltyFm,
                        pRt.pOutStandingPenaltyTo,
                        pRt.pOverdueFm,
                        pRt.pOverdueTo,
                        pRt.pOverdueOrderPc,
                        pRt.pOverdueAmtPc,
                        pRt.pCreditExpDay,
                        pRt.pAppointmentDateFm,
                        pRt.pAppointmentDateTo,
                        pRt.pFollowDateFm,
                        pRt.pFollowDateTo,
                        pRt.pSolutionExpDateFm,
                        pRt.pSolutionExpDateTo,
                        pRt.pBadDebtOnly,
                        pRt.pInterestOnly,
                        pRt.pFreezeOnly,
                        pRt.pShowALL,
                        pRt.pCheckPlan,
                        pRt.pAppointmentStatus,
                        pRt.pHaveStoreNoInt,
                        pRt.pNonNotice,
                        pRt.pSmallAmount,
                        pRt.pAttention,
                        pRt.pGroup,
                        pRt.pCreditFull,
                        pRt.pFirstCreditMarkerExpire,
                        pRt.pHoldComm,
                        pRt.pWithoutFreezeAmt,
                        pRt.pContactMethordType,
                        pRt.pResponseStatus,
                        pRt.pDayMissingContactFm,
                        pRt.pDayMissingContactTo,
                        pRt.pSuccessFm,
                        pRt.pSuccessTo,
                        pRt.pLineGrp,
                        pRt.pArrearage,
                        pRt.pTeamRid,
                        pRt.pUsrRID
                        ).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentContactHistoryResult> GetCreditControlAgentContactHistory(GetCreditControlAgentContactHistoryRt pRt, ref string pMsg) {
            List<GetCreditControlAgentContactHistoryResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentContactHistory(pRt.pAgentCodeIn, pRt.pIncludeSubsidiary, pRt.pIsEnded, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentContactHistoryV2Result> GetCreditControlAgentContactHistoryV2(GetCreditControlAgentContactHistoryV2Rt pRt, ref string pMsg) {
            List<GetCreditControlAgentContactHistoryV2Result> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentContactHistoryV2(pRt.pAgentCodeIn, pRt.pIncludeSubsidiary, pRt.pIsAll).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentContactPersonResult> GetCreditControlAgentContactPerson(GetCreditControlAgentContactPersonRt pRt, ref string pMsg) {
            List<GetCreditControlAgentContactPersonResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentContactPerson(pRt.pAgentCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentIOUOutstandingResult> GetCreditControlAgentIOUOutstanding(GetCreditControlAgentIOUOutstandingRt pRt, ref string pMsg) {
            List<GetCreditControlAgentIOUOutstandingResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentIOUOutstanding(pRt.pAgentCodeIn, pRt.pIncludeSubsidiary, pRt.pOverdueOnly, pRt.pPenaltyOnly, pRt.pBadDebtOnly, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentDocumentResult> GetCreditControlAgentDocument(GetCreditControlAgentDocumentRt pRt, ref string pMsg) {
            List<GetCreditControlAgentDocumentResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentDocument(pRt.pAgentCodeIn, pRt.pIncludeSubsidiary, pRt.pStatus, "O", pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCreditControlContact_ByRowIDResult GetCreditControlContact_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCreditControlContact_ByRowIDResult _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCreditControlContact_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCreditControlContact_ByAgentCodeInResult GetCreditControlContact_ByAgentCodeIn(GetCreditControlContact_ByAgentCodeInRt pRt, ref string pMsg) {
            GetCreditControlContact_ByAgentCodeInResult _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCreditControlContact_ByAgentCodeIn(pRt.pAgentCodeIn).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_AgentCreditResult> GetCreditControl_AgentCredit(GetCreditControl_AgentCreditRt pRt, ref string pMsg) {
            List<GetCreditControl_AgentCreditResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetCreditControl_AgentCredit(pRt.pAgentCodeIn, pRt.pLocationGrp, pRt.pStatus, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentIOUReturnResult> GetCreditControlAgentIOUReturn(GetCreditControlAgentIOUOutstandingRt pRt, ref string pMsg) {
            List<GetCreditControlAgentIOUReturnResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentIOUReturn(pRt.pAgentCodeIn, pRt.pIncludeSubsidiary, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlBookmarkResult> GetCreditControlBookmark(GetCreditControlBookmarkRt pRt, ref string pMsg) {
            List<GetCreditControlBookmarkResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlBookmark(pRt.pAgentCodeIn, pRt.pType, pRt.pBookmarkTeam).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCreditControlAgentStoreResult> GetCreditControlAgentStore(GetCreditControlAgentIOUOutstandingRt pRt, ref string pMsg) {
            List<GetCreditControlAgentStoreResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentStore(pRt.pAgentCodeIn, pRt.pIncludeSubsidiary).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgent_PenaltyResult> GetCreditControlAgent_Penalty(GetCreditControlAgent_PenaltyRt pRt, ref string pMsg) {
            List<GetCreditControlAgent_PenaltyResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgent_Penalty(pRt.pAgentCodeIn, pRt.pIncludeSubsidiary, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_FreezeResult> GetCreditControl_Freeze(GetCreditControl_FreezeRt pRt, ref string pMsg) {
            List<GetCreditControl_FreezeResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControl_Freeze(pRt.pAgentCodeIn, pRt.pShowSubsidiary, pRt.pIsFreezed, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_FreezeV2Result> GetCreditControl_FreezeV2(GetCreditControl_FreezeRt pRt, ref string pMsg) {
            List<GetCreditControl_FreezeV2Result> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControl_FreezeV2(pRt.pAgentCodeIn, pRt.pShowSubsidiary, pRt.pIsFreezed).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_FreezeDtlResult> GetCreditControl_FreezeDtl(GetCreditControl_FreezeDtlRt pRt, ref string pMsg) {
            List<GetCreditControl_FreezeDtlResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControl_FreezeDtl(pRt.pAgentCodeIn, pRt.pIOUAgentCodeIn, pRt.pCurrCode, pRt.pShowSubsidiary, pRt.pIsFreezed, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAssessResult> GetCreditControlAssess(GetCreditControlAssessRt pRt, ref string pMsg) {
            List<GetCreditControlAssessResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAssess(pRt.pAgentCodeIn, pRt.pDept, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAssessV2Result> GetCreditControlAssessV2(GetCreditControlAssessV2Rt pRt, ref string pMsg) {
            List<GetCreditControlAssessV2Result> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAssessV2(pRt.pAgentCodeIn, pRt.pDept, pRt.pIsAll).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCreditControlAssess_ByRowIDResult GetCreditControlAssess_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCreditControlAssess_ByRowIDResult _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlAssess_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentResult> GetCreditControlAgent(GetCreditControlAgentRt pRt, ref string pMsg) {
            List<GetCreditControlAgentResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlAgent(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_AgentAuthResult> GetCreditControl_AgentAuth(GetCreditControl_AgentAuthRt pRt, ref string pMsg) {
            List<GetCreditControl_AgentAuthResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControl_AgentAuth(pRt.pAgentCodeIn, pRt.pType).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_BAmountByCurrCodeResult> GetCreditControl_BAmountByCurrCode(GetCreditControl_BAmountByCurrCodeRt pRt, ref string pMsg) {
            List<GetCreditControl_BAmountByCurrCodeResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControl_BAmountByCurrCode(pRt.pAgentCodeIn, pRt.pCurrCode, pRt.pLocation).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_AmountByCurrCodeResult> GetCreditControl_AmountByCurrCode(GetCreditControl_AmountByCurrCodeRt pRt, ref string pMsg) {
            List<GetCreditControl_AmountByCurrCodeResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControl_AmountByCurrCode(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_HoldChipAmtByCurrCodeResult> GetCreditControl_HoldChipAmtByCurrCode(GetCreditControl_HoldChipAmtByCurrCodeRt pRt, ref string pMsg) {
            List<GetCreditControl_HoldChipAmtByCurrCodeResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControl_HoldChipAmtByCurrCode(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_ChipTran_DtlResult> GetCreditControl_ChipTran_Dtl(GetCreditControl_ChipTran_DtlRt pRt, ref string pMsg) {
            List<GetCreditControl_ChipTran_DtlResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControl_ChipTran_Dtl(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.bUserLineGrp, pRt.pLocation, pRt.pLocationGrp, pRt.pCompNo, pRt.pCageCode, pRt.pCurrCode, pRt.pFmDate, pRt.pToDate, pRt.pType, pRt.pTranType, pRt.pStatus, pRt.pIsInternal, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_CapitalTran_DtlResult> GetCreditControl_CapitalTran_Dtl(GetCreditControl_CapitalTran_DtlRt pRt, ref string pMsg) {
            List<GetCreditControl_CapitalTran_DtlResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControl_CapitalTran_Dtl(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pLineGrp, pRt.pType, pRt.pStatus,
                       pRt.pTranType, pRt.pRefNo, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode,
                         pRt.pLocation, pRt.pLocationGrp, pRt.pFmDate, pRt.pToDate, pRt.pShowStoreOutstanding, pRt.pDayIssueInterest, pRt.pIOUType, pRt.pIsInternal, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_CommDtlResult> GetCreditControl_CommDtl(GetCreditControl_CommDtlRt pRt, ref string pMsg) {
            List<GetCreditControl_CommDtlResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControl_CommDtl(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetChipTranResult> GetChipTran(GetChipTranRt pRt, ref string pMsg) {
            List<GetChipTranResult> _rtnList = new List<GetChipTranResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetChipTran(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.bUserLineGrp, pRt.pLocation, pRt.pLocationGrp, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode, pRt.pFmDate, pRt.pToDate, pRt.pType, pRt.pTranType, pRt.pStatus, pRt.pDepositor, pRt.pIsInternal, pRt.pIsIncForeignGrp, pRt.pIsShowBPlay_B, pRt.bSort, pRt.bPageNum, pRt.bPageSize, pRt.pIsSysTran).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlAgent_UpLvlResult> GetCreditControlAgent_UpLvl(GetCreditControlAgent_UpLvlRt pRt, ref string pMsg) {
            List<GetCreditControlAgent_UpLvlResult> _rtnList = new List<GetCreditControlAgent_UpLvlResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgent_UpLvl(pRt.pAgentCodeIn, pRt.pIsUpAgent).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlAgent_UpLvl_AgentLevelResult> GetCreditControlAgent_UpLvl_AgentLevel(GetCreditControlAgent_UpLvl_AgentLevelRt pRt, ref string pMsg) {
            List<GetCreditControlAgent_UpLvl_AgentLevelResult> _rtnList = new List<GetCreditControlAgent_UpLvl_AgentLevelResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgent_UpLvl_AgentLevel(pRt.pAgentCodeIn, pRt.pIsUpAgent).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlAgent_UpLvl_DtlResult> GetCreditControlAgent_UpLvl_Dtl(GetCreditControlAgent_UpLvl_DtlRt pRt, ref string pMsg) {
            List<GetCreditControlAgent_UpLvl_DtlResult> _rtnList = new List<GetCreditControlAgent_UpLvl_DtlResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgent_UpLvl_Dtl(pRt.pAgentCodeIn, pRt.pIsUpAgent).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetMonthlyInterestResult> GetMonthlyInterest(GetMonthlyInterestRt pRt, ref string pMsg) {
            List<GetMonthlyInterestResult> _rtnList = new List<GetMonthlyInterestResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetMonthlyInterest(pRt.pAgentCodeIn, pRt.pStatus).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlAgentRollingResult> GetCreditControlAgentRolling(GetCreditControlAgentRollingRt pRt, ref string pMsg) {
            List<GetCreditControlAgentRollingResult> _rtnList = new List<GetCreditControlAgentRollingResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentRolling(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pIncludeDownLine).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlMarkerDtlResult> GetCreditControlMarkerDtl(GetCreditControlMarkerDtlRt pRt, ref string pMsg) {
            List<GetCreditControlMarkerDtlResult> _rtnList = new List<GetCreditControlMarkerDtlResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlMarkerDtl(pRt.pAgentCodeIn, pRt.pReturnType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlMarkerSummaryResult> GetCreditControlMarkerSummary(GetCreditControlMarkerSummaryRt pRt, ref string pMsg) {
            List<GetCreditControlMarkerSummaryResult> _rtnList = new List<GetCreditControlMarkerSummaryResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlMarkerSummary(pRt.pAgentCodeIn, pRt.pReturnType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlMarkerSummaryDtlResult> GetCreditControlMarkerSummaryDtl(GetCreditControlMarkerSummaryDtlRt pRt, ref string pMsg) {
            List<GetCreditControlMarkerSummaryDtlResult> _rtnList = new List<GetCreditControlMarkerSummaryDtlResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlMarkerSummaryDtl(pRt.pAgentCodeIn, pRt.pReturnType, pRt.pDate, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetCreditControlMarkerReturnProportionChartResult> GetCreditControlMarkerReturnProportionChart(GetCreditControlMarkerReturnProportionChartRt pRt, ref string pMsg) {
            List<GetCreditControlMarkerReturnProportionChartResult> _rtnList = new List<GetCreditControlMarkerReturnProportionChartResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlMarkerReturnProportionChart(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlMarkerReturnExpireDtlProportionChartResult> GetCreditControlMarkerReturnExpireDtlProportionChart(GetCreditControlMarkerReturnExpireDtlProportionChartRt pRt, ref string pMsg) {
            List<GetCreditControlMarkerReturnExpireDtlProportionChartResult> _rtnList = new List<GetCreditControlMarkerReturnExpireDtlProportionChartResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlMarkerReturnExpireDtlProportionChart(pRt.pAgentCodeIn, pRt.pYearMth, pRt.pType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlMarkerReturnChartResult> GetCreditControlMarkerReturnChart(GetCreditControlMarkerReturnChartRt pRt, ref string pMsg) {
            List<GetCreditControlMarkerReturnChartResult> _rtnList = new List<GetCreditControlMarkerReturnChartResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlMarkerReturnChart(pRt.pAgentCodeIn, pRt.pYear, pRt.pType).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControl_AllIOUTraceResult> GetCreditControl_AllIOUTrace(string pAgentCodeIn, string pDnAgentCodeIn, string pShow2ndShareIOU, DateTime? pStartDateTime, string pIncludeTraceType, string pSort, int pPageSize, int pPageNum, ref string pMsg) {
            List<GetCreditControl_AllIOUTraceResult> _rtnList = new List<GetCreditControl_AllIOUTraceResult>();

            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 240;
                    _rtnList = _dc.GetCreditControl_AllIOUTrace(pAgentCodeIn, pDnAgentCodeIn, pShow2ndShareIOU, pStartDateTime, pIncludeTraceType, pSort, pPageNum, pPageSize).ToList();
                    pMsg = "OK";
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }


        public List<GetCreditControlCustWinLossTranListResult> GetCreditControlCustWinLossTranList(string pAgentCodeIn, string pLineGrp, DateTime? pStartDate, DateTime? pEndDate, string pPlayType, string pChipType, char pIncludeDownLine, string pSort, int pPageSize, int pPageNum, ref string pMsg) {
            List<GetCreditControlCustWinLossTranListResult> _rtnList = new List<GetCreditControlCustWinLossTranListResult>();

            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlCustWinLossTranList(pAgentCodeIn, pLineGrp, pStartDate, pEndDate, pPlayType, pChipType, pIncludeDownLine, pSort, pPageSize, pPageNum, ref pMsg).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }


        public List<GetCreditControlNotice_ByAgentCodeInResult> GetCreditControlNotice_ByAgentCodeIn(GetCreditControlNotice_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetCreditControlNotice_ByAgentCodeInResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlNotice_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pIsAll).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlTmpCredit_ByAgentCodeInResult> GetCreditControlTmpCredit_ByAgentCodeIn(GetCreditControlTmpCredit_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetCreditControlTmpCredit_ByAgentCodeInResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlTmpCredit_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pIsAll).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlPenaltyProblem_ByAgentCodeInResult> GetCreditControlPenaltyProblem_ByAgentCodeIn(GetCreditControlPenaltyProblem_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetCreditControlPenaltyProblem_ByAgentCodeInResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlPenaltyProblem_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pIsAll).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCreditControlTmpCredit_ByRowIDResult GetCreditControlTmpCredit_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCreditControlTmpCredit_ByRowIDResult _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlTmpCredit_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public GetCreditControlNotice_ByRowIDResult GetCreditControlNotice_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCreditControlNotice_ByRowIDResult _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlNotice_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public GetCreditControlPenaltyProblem_ByRowIDResult GetCreditControlPenaltyProblem_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCreditControlPenaltyProblem_ByRowIDResult _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlPenaltyProblem_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlNoticeDataResult> GetCreditControlNoticeData(GetCreditControlNoticeDataRt pRt, ref string pMsg) {
            List<GetCreditControlNoticeDataResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlNoticeData(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlLabelDisplay_ByAgentCodeInResult> GetCreditControlLabelDisplay_ByAgentCodeIn(GetCreditControlLabelDisplay_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetCreditControlLabelDisplay_ByAgentCodeInResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlLabelDisplay_ByAgentCodeIn(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetCreditControlRollingChartResult> GetCreditControlRollingChart(GetCreditControlRollingChartRt pRt, ref string pMsg) {
            List<GetCreditControlRollingChartResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlRollingChart(pRt.pAgentCodeIn, pRt.pLocation, pRt.pYearMth, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAppointmentAnalysisResult> GetCreditControlAppointmentAnalysis(GetCreditControlAppointmentAnalysisRt pRt, ref string pMsg) {
            List<GetCreditControlAppointmentAnalysisResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlAppointmentAnalysis(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCreditControlAppointmentAnalysisListResult> GetCreditControlAppointmentAnalysisList(GetCreditControlAppointmentAnalysisListRt pRt, ref string pMsg) {
            List<GetCreditControlAppointmentAnalysisListResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlAppointmentAnalysisList(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCreditControlContactChartResult> GetCreditControlContactChart(GetCreditControlContactChartRt pRt, ref string pMsg) {
            List<GetCreditControlContactChartResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlContactChart(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCreditControlContactNoContactLstResult> GetCreditControlContactNoContactLst(GetCreditControlContactNoContactLstRt pRt, ref string pMsg) {
            List<GetCreditControlContactNoContactLstResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlContactNoContactLst(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<fnGetCurrListByDateResult> GetCurrListByDate(ref string pMsg) {
            List<fnGetCurrListByDateResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.fnGetCurrListByDate("", "", DateTime.UtcNow.AddHours(8)).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlMarkerSumResult> GetCreditControlMarkerSum(ref string pMsg) {
            List<GetCreditControlMarkerSumResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlMarkerSum().ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlMarkerAnalysisResult> GetCreditControlMarkerAnalysis(GetCreditControlMarkerAnalysisRt pRt, ref string pMsg) {
            List<GetCreditControlMarkerAnalysisResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlMarkerAnalysis(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlMarkerAnalysisChartResult> GetCreditControlMarkerAnalysisChart(GetCreditControlMarkerAnalysisChartRt pRt, ref string pMsg) {
            List<GetCreditControlMarkerAnalysisChartResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlMarkerAnalysisChart(pRt.pAgentCodeIn, pRt.pYear).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_MthInterestByCompResult> GetCreditControl_MthInterestByComp(GetCreditControl_MthInterestByCompRt pRt, ref string pMsg) {
            List<GetCreditControl_MthInterestByCompResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControl_MthInterestByComp(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControl_AgentSummaryResult> GetCreditControl_AgentSummary(GetCreditControl_AgentSummaryRt pRt, ref string pMsg) {
            List<GetCreditControl_AgentSummaryResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControl_AgentSummary(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlCapitalResult> GetCreditControlCapital(GetCreditControlCapitalRt pRt, ref string pMsg) {
            List<GetCreditControlCapitalResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlCapital(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlMaxCreditMarkerResult> GetCreditControlMaxCreditMarker(GetCreditControlMaxCreditMarkerRt pRt, ref string pMsg) {
            List<GetCreditControlMaxCreditMarkerResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlMaxCreditMarker(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlOverCreditMarkerResult> GetCreditControlOverCreditMarker(GetCreditControlOverCreditMarkerRt pRt, ref string pMsg) {
            List<GetCreditControlOverCreditMarkerResult> _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditControlOverCreditMarker(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCapitalTranDtl_ByCompResult> GetCapitalTranDtl_ByComp(GetCapitalTranDtl_ByCompRt pRt, ref string pMsg) {
            List<GetCapitalTranDtl_ByCompResult> _rtnList = new List<GetCapitalTranDtl_ByCompResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _rtnList = _dc.GetCapitalTranDtl_ByComp(pRt.pAgentCodeIn, pRt.pType, pRt.pStatus, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode, pRt.pToCurrCode, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentCredit_AgentCodeInResult> GetAgentCredit_AgentCodeIn(GetAgentCredit_AgentCodeInRt pRt, ref string pMsg) {
            List<GetAgentCredit_AgentCodeInResult> _rtnList = new List<GetAgentCredit_AgentCodeInResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentCredit_AgentCodeIn(pRt.pAgentCodeIn, pRt.bUserLineGrp, "").ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //Set
        public List<SetCreditControlContactResult> SetCreditControlContact(SetCreditControlContactRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCreditControlContactResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCreditControlContact_ByRowIDResult>(pRt.pCreditControlContact).InnerXml;
                    string _pXMLStr2 = Transform.ToXML<GetCreditControlContactDtlResult>(pRt.pCreditControlContactDtl, "DataSet", "DtlRecord").InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    pXML.Add(XElement.Parse(_pXMLStr2));
                    //pXML = XElement.Parse(_pXMLStr2);
                    _rtnLst = _dc.SetCreditControlContact(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetCreditControlDocResult> SetCreditControlDoc(RollsMary.Data.RequestModels.SetCreditControlDocRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCreditControlDocResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCreditControlAgentDocumentResult>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCreditControlDoc(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetCreditControlBookmarkResult> SetCreditControlBookmark(SetCreditControlBookmarkRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCreditControlBookmarkResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCreditControlBookmarkResult>(pRt.pGetCreditControlBookmarkResult).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCreditControlBookmark(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<SetCreditControlAssessResult> SetCreditControlAssess(SetCreditControlAssessRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCreditControlAssessResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCreditControlAssess_ByRowIDResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCreditControlAssess(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCreditControlTmpCreditResult> SetCreditControlTmpCredit(SetCreditControlTmpCreditRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCreditControlTmpCreditResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCreditControlTmpCredit_ByRowIDResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCreditControlTmpCredit(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCreditControlNoticeResult> SetCreditControlNotice(SetCreditControlNoticeRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCreditControlNoticeResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCreditControlNotice_ByRowIDResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCreditControlNotice(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCreditControlPenaltyProblemResult> SetCreditControlPenaltyProblem(SetCreditControlPenaltyProblemRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCreditControlPenaltyProblemResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetCreditControlPenaltyProblem_ByRowIDResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCreditControlPenaltyProblem(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentListByFilterSetResult> GetCreditControlAgentListByFilterSet(GetCreditControlAgentListByFilterSetRt pRt, ref string pMsg) {
            List<GetCreditControlAgentListByFilterSetResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentListByFilterSet(pRt.pAgentCodeIn, pRt.pShowSubsidiary, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlFilterSetResult> GetCreditControlFilterSet(GetCreditControlFilterSetRt pRt, ref string pMsg) {
            List<GetCreditControlFilterSetResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlFilterSet(pRt.pVersionNumber).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlCreditSumResult> GetCreditControlCreditSum(GetCreditControlCreditSumRt pRt, ref string pMsg) {
            List<GetCreditControlCreditSumResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlCreditSum(pRt.pAgentCodeIn, pRt.pLineGrp).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCapitalResult> GetAgentCapital(GetAgentCapitalRt pRt, ref string pMsg) {
            List<GetAgentCapitalResult> _rtn = new List<GetAgentCapitalResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _rtn = _dc.GetAgentCapital(pRt.pAgentCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentCredit_AgentSummaryResult> GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt, ref string pMsg) {
            List<GetAgentCredit_AgentSummaryResult> _rtn = new List<GetAgentCredit_AgentSummaryResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _rtn = _dc.GetAgentCredit_AgentSummary(pRt.pAgentCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtn;
        }

        public List<GetAgentSummary_MthInterestByCompResult> GetAgentSummary_MthInterestByComp(GetAgentSummary_MthInterestByCompRt pRt, ref string pMsg) {
            List<GetAgentSummary_MthInterestByCompResult> _rtnList = new List<GetAgentSummary_MthInterestByCompResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentSummary_MthInterestByComp(pRt.pAgentCodeIn, pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentFollowGroupDetail_CreditControlResult> GetAgentFollowGroupDetail(RollsMary.Data.RequestModels.GetByAgentCodeIn pRt, ref string pMsg) {
            List<GetAgentFollowGroupDetail_CreditControlResult> _rtn = null;

            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetAgentFollowGroupDetail_CreditControl(pRt.pAgentCodeIn).ToList();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //  AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_BAmountByCurrCodeResult> GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt, ref string pMsg) {
            List<GetAgentSummary_BAmountByCurrCodeResult> _rtnList = new List<GetAgentSummary_BAmountByCurrCodeResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 300;
                    _rtnList = _dc.GetAgentSummary_BAmountByCurrCode(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pCardCodeIn, pRt.pShowCommDrink, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_HoldChipAmtByCurrCodeResult> GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt, ref string pMsg) {
            List<GetAgentSummary_HoldChipAmtByCurrCodeResult> _rtnList = new List<GetAgentSummary_HoldChipAmtByCurrCodeResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = 300;
                    _rtnList = _dc.GetAgentSummary_HoldChipAmtByCurrCode(pRt.pAgentCodeIn, pRt.pYear, pRt.pMonth, pRt.pCardCodeIn, pRt.pShowCommDrink, pRt.pLocation, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentSummary_CapitalTran_DtlResult> GetAgentSummary_CapitalTran_Dtl(GetAgentSummary_CapitalTran_DtlRt pRt, ref string pMsg) {
            List<GetAgentSummary_CapitalTran_DtlResult> _rtnList = new List<GetAgentSummary_CapitalTran_DtlResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _rtnList = _dc.GetAgentSummary_CapitalTran_Dtl(pRt.pAgentCodeIn, pRt.pAgentCName, pRt.pLineGrp, pRt.pType, pRt.pStatus,
                       pRt.pTranType, pRt.pRefNo, pRt.pCompNo, pRt.pCageCodeIn, pRt.pCurrCode,
                         pRt.pLocation, pRt.pLocationGrp, pRt.pFmDate, pRt.pToDate, pRt.pShowStoreOutstanding, pRt.pDayIssueInterest, pRt.pIOUType, pRt.pIsInternal, pRt.bSort, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetDocumentByRefRid_CreditResult> GetDocumentByRefRid(GetDocumentByRefRidRt pRt) {
            List<GetDocumentByRefRid_CreditResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _rtnList = _dc.GetDocumentByRefRid_Credit(pRt.pRefRID, pRt.pCategory, "O").ToList();
                }
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetDocumentByRefRid_Credit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetCreditControlAppointmentResult> GetCreditControlAppointment(GetCreditControlAppointmentRt pRt, ref string pMsg) {
            List<GetCreditControlAppointmentResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAppointment(pRt.pAgentCodeIn, null, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCreditControlAppointmentResult> SetCreditControlAppointment(SetCreditControlAppointmentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetCreditControlAppointmentResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    long? _returnRID = 0;
                    string _pXMLStr = Transform.ToXML<GetCreditControlAppointment_ByRowIDResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetCreditControlAppointment(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, ref pErrCode, ref pMsg, ref _returnRID).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetCreditControlAppointment_ByRowIDResult GetCreditControlAppointment_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt, ref string pMsg) {
            GetCreditControlAppointment_ByRowIDResult _rtn = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtn = _dc.GetCreditControlAppointment_ByRowID(pRt.RowID).FirstOrDefault();
                }
                pMsg = "OK";
                return _rtn;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetLyncsonReportResult> GetLyncsonReport(RequestModels.CreditControl.GetLyncsonReportRt pRt, ref string pMsg) {
            List<GetLyncsonReportResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetLyncsonReport(pRt.pRowID).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetLyncsonReport", _ex);
                throw;
            }
        }

        public List<GetLyncsonReportLstResult> GetLyncsonReportLst(GetLyncsonReportLstRt pRt, ref string pMsg) {
            List<GetLyncsonReportLstResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetLyncsonReportLst(pRt.pType, pRt.pCity, pRt.pLyncsonRID, pRt.pProvince, pRt.pPersonID, pRt.pName, pRt.pAgentCodeIn, pRt.pStatus, pRt.bSort, pRt.bPageSize, pRt.bPageNum, pRt.bLangCd).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetLyncsonReportLst", _ex);
                throw;
            }
        }

        public List<SetLyncsonReportResult> SetLyncsonReport(SetLyncsonReportRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetLyncsonReportResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {
                    if (pRt.bActionType == 'I') {
                        // Call API
                    }

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    long? _returnRID = 0;
                    string _pXMLStr = Transform.ToXML<GetLyncsonReportResult>(pRt.pLst).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetLyncsonReport(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'N', ref _returnRID, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetLyncsonReportResult> ActionLyncsonReport(ActionLyncsonReportRt pRt, ref int? pErrCode, ref string pMsg) {
            // To create a report request in this Function. 
            // As we need pass the key to Lyncson report provider to get a key, need to 
            // 1. Insert first to get RowID be key update 
            // 2. Call Lyncson API to create a report request
            // 3. Update the key from Lyncson API 


            List<SetLyncsonReportResult> _rtnLst = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString)) {

                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    if (pRt.bActionType == 'I') {
                        // Insert a new record
                        XElement pXML = null;
                        long? _returnRID = 0;
                        string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        _rtnLst = _dc.SetLyncsonReport(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref _returnRID, ref pErrCode, ref pMsg).ToList();
                        pRt.pLst[0].RowID = _returnRID ?? 0;
                        _rtnLst[0].RowID = _returnRID ?? 0;
                    }
                    bool bAPIPass = false;
                    long LyncsonRID = 0;
                    DateTime dtEstReadyDate = DateTime.MinValue;
                    if (pRt.bActionType == 'I' || (pRt.pLst[0].wStatus == 'U')) {
                        // Call API if the record is new insert or API failed in last time


                        string sLyncsonCreditRptApiDomain = AcsUtils.GetWebConfigValue("LyncsonCreditRptApiDomain");
                        string sLyncsonCreditRptApiVersion = AcsUtils.GetWebConfigValue("LyncsonCreditRptApiVersion");
                        //Call API to request report
                        //http://{api_domain}/creditReport/{version_id}/CreditReportEnquiry/{data}
                        var httpWebRequest = (HttpWebRequest)WebRequest.Create(sLyncsonCreditRptApiDomain + "/" + sLyncsonCreditRptApiVersion + "/CreditReportEnquiry/");
                        httpWebRequest.ContentType = "application/json";
                        httpWebRequest.Method = "POST";

                        using (var streamWriter = new StreamWriter(httpWebRequest.GetRequestStream())) {
                            httpWebRequest.Timeout = 2000;
                            CreditReportEnquiryRt _rt = new CreditReportEnquiryRt();
                            _rt.pReportType = pRt.pLst[0].wType;

                            var __CoreInfo = new Core.CoreInfo();
                            string sMsg = "";
                            List<GetLookUpResult> _Lookuprtn = __CoreInfo.GetLookUp(ref sMsg);
                            var _mlookupProvi = _Lookuprtn.Where(e => e.wType == "PROVI" && e.wCode == pRt.pLst[0].wProvince);
                            //PROVI
                            _rt.pProvince = _mlookupProvi.Select(s => s.wTitle).FirstOrDefault();

                            //注: pProvince  & pCity要從API上取得 GetProvinceCity  2018-07-24 20:09
                            //https://uat.lyncson.com:8443/Centroid.WebAPI/V1/GetProvinceCity
                            //_rt.pProvince = "620000";//                           
                            //_rt.pCity = "411600";
                            //以上兩行僅For Demo,  加回API后要刪除 2018-07-24 20:09


                            _rt.pName = pRt.pLst[0].wName;
                            _rt.pIdNo = pRt.pLst[0].wPersonID;
                            _rt.pRequestRid = pRt.pLst[0].RowID.ToString();
                            _rt.pRequestUser = "";
                            _rt.pRequestDept = "";

                            string sJson = Newtonsoft.Json.JsonConvert.SerializeObject(_rt);

                            //string json = "{\"LycnsonReportId\":\"LycnsonReportId\"," +
                            //            "\"RollsmaryReportId\":\"RollsmaryReportId\"," +
                            //            "\"Filename\":\"Filename\"," +
                            //            "\"FileData\":\"FileData\"," +
                            //            "\"password\":\"bla\"}";

                            streamWriter.Write(sJson);
                            streamWriter.Flush();
                            streamWriter.Close();
                        }
                        try {
                            var httpResponse = (HttpWebResponse)httpWebRequest.GetResponse();
                            using (var streamReader = new StreamReader(httpResponse.GetResponseStream())) {
                                //要對返回值進行處理 2018-07-24 21:17
                                var result = streamReader.ReadToEnd();
                            }
                        } catch (Exception ex) {
                            // Simulate API report request
                            // If API ready, need to remove the following code 
                            Random rnd = new Random();
                            if (rnd.Next(1, 3) == 1) {
                                //API pass
                                bAPIPass = true;
                                LyncsonRID = rnd.Next(10000000, 99999999);
                                dtEstReadyDate = DateTime.Now.AddDays(7).Date;
                            } else {
                                //API fail
                                bAPIPass = false;

                            }
                            // End of Simulate API report request

                            // bAPIPass = false;
                            // pMsg = "Report Enquiry API error. Report request does not completed. Message = " ex.Message;
                            // AcsUtils.WriteEvtLog("CreditReportEnquiryAPI", ex);
                        }
                    }

                    if (bAPIPass || pRt.bActionType == 'U') {
                        // Update the status and report ID if Lyncson Report request API is passed
                        // Update may not need to call API.
                        if (bAPIPass) {
                            pRt.bActionType = 'U';
                            pRt.pLst[0].wStatus = 'P';
                            pRt.pLst[0].wLyncsonRID = LyncsonRID;
                            pRt.pLst[0].wEstReadyDate = dtEstReadyDate;
                        }
                        XElement pXML = null;
                        long? _returnRID = 0;
                        string _pXMLStr = Transform.ToXML(pRt.pLst).InnerXml;
                        pXML = XElement.Parse(_pXMLStr);
                        _rtnLst = _dc.SetLyncsonReport(pXML, pRt.bActionType, pRt.bMainCompNo, pRt.bNonceToken, 'Y', ref _returnRID, ref pErrCode, ref pMsg).ToList();
                        _rtnLst[0].RowID = pRt.pLst[0].RowID;
                    }

                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

        }


        //欠消費poup 2018-07-12 OP#18519, 信用監控V2及報表加顯示消費數
        public List<GetBFTranOutstanding_ByAgentCodeInResult> GetBFTranOutstanding_ByAgentCodeIn(GetBFTranOutstanding_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetBFTranOutstanding_ByAgentCodeInResult> _rtnList = new List<GetBFTranOutstanding_ByAgentCodeInResult>();
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetBFTranOutstanding_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.bPageNum, pRt.bPageSize).ToList();
                }
                pMsg = "OK";
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentFollowResult> GetAgentFollow(GetAgentFollowRt pRt, ref string pMsg) {
            List<GetAgentFollowResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollow(pRt.pAgentCodeIn, pRt.pDeptRid, pRt.pLineGrp, pRt.pStatus, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetAgentFollowDtl_ByAgentCodeInResult> GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetAgentFollowDtl_ByAgentCodeInResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetAgentFollowDtl_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pStatus).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetAgentFollowDtl_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentFollowDtl_ByAgentCodeInResult> GetCreditControlAgentFollowDtl_ByAgentCodeIn(GetCreditControlAgentFollowDtl_ByAgentCodeInRt pRt, ref string pMsg) {
            List<GetCreditControlAgentFollowDtl_ByAgentCodeInResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCreditControlAgentFollowDtl_ByAgentCodeIn(pRt.pAgentCodeIn, pRt.pStatus).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCreditControlAgentFollowDtl_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCreditControlAgentFollowResult> GetCreditControlAgentFollow(GetCreditControlAgentFollowRt pRt, ref string pMsg) {
            List<GetCreditControlAgentFollowResult> _rtnList = null;
            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetCreditControlAgentFollow(pRt.pAgentCodeIn, pRt.pDeptRid, pRt.pLineGrp, pRt.pStatus, pRt.bPageNum, pRt.bPageSize).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetCreditControlAgentFollow", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamMemberList_CreditControlResult> GetTeamMemberList_CreditControl(GetTeamMemberList_CreditControlRt pRt, ref string pMsg) {
            List<GetTeamMemberList_CreditControlResult> _rtnList = null;


            try {
                using (CreditControlDataContext _dc = new CreditControlDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetTeamMemberList_CreditControl(pRt.pTeamRid).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamMemberList_CreditControl", _ex);
                throw new Exception(_ex.Message);
            }

        }


    }
}
