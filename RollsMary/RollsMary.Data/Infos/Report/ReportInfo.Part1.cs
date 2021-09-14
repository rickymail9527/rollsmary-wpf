using AcsFabric.Data.Helper;
using Newtonsoft.Json;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos {

    public partial class ReportInfo {
        public List<GetRptForeignWinLossCustResult> GetRptForeignWinLossCustList(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss, string pShowType,
                int? pIntroduceModel, long pForeingCompRID, string pShowCustWinLoss, string pLineGrp) {
            try {
                List<GetRptForeignWinLossCustResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptForeignWinLossCust(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceModel, pForeingCompRID, pShowCustWinLoss, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptBPlayWinLossCustResult> GetRptBPlayWinLossCustList(int? pCompNo, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss, string pShowType,
                int? pIntroduceModel, long pBPlayCompRID, string pShowCustWinLoss, string pIsCompSummary, string pRollTranYearMth, string pLineGrp, string pShowEasyBetBOnly, string pShowSCMv3BOnly = "N", string pIncludeInactiveAccount = "Y", string pShowIsSecretPlayOnly = "N") {
            try {
                List<GetRptBPlayWinLossCustResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptBPlayWinLossCust(pCompNo, pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceModel, pBPlayCompRID, pShowCustWinLoss, pIsCompSummary, pRollTranYearMth, pLineGrp, pShowEasyBetBOnly, pShowSCMv3BOnly, pIncludeInactiveAccount, pShowIsSecretPlayOnly).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptPokerAgentRollAndWinLossResult> GetRptPokerAgentRollAndWinLoss(string AgentCodeIn, DateTime? FmDate, DateTime? ToDate, int CompNo, string CageCodeIn, string CurrCode) {
            try {
                List<GetRptPokerAgentRollAndWinLossResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(SUNERPconnectionString)) {
                    _return = _spDbCtx.GetRptPokerAgentRollAndWinLoss(AgentCodeIn, FmDate, ToDate, CompNo, CageCodeIn, CurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptPokerMthWinLossResult> GetRptPokerMthWinLoss(string pAgentCodeIn, string pShowSubLevel, string pLocation, string pYearMth, int pCompNo, string pCageCodeIn, string pCurrCode) {
            try {
                List<GetRptPokerMthWinLossResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(SUNERPconnectionString)) {
                    _return = _spDbCtx.GetRptPokerMthWinLoss(pAgentCodeIn, pShowSubLevel, pLocation, pYearMth, pCompNo, pCageCodeIn, pCurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptPokerAgentTotalRollingResult> GetRptPokerAgentTotalRolling(string pAgentCodeIn, string pShowSubLevel, string pLocation, string pYearMth, int pCompNo, string pCageCodeIn, string pCurrCode) {
            try {
                List<GetRptPokerAgentTotalRollingResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(SUNERPconnectionString)) {
                    _return = _spDbCtx.GetRptPokerAgentTotalRolling(pAgentCodeIn, pShowSubLevel, pLocation, pYearMth, pCompNo, pCageCodeIn, pCurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptPokerSettleCommResult> GetRptPokerSettleComm(string pYearMth, string pAgentCodeIn, string pShowSubLevel, DateTime? pFDate, DateTime? pTDate) {
            try {
                List<GetRptPokerSettleCommResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(SUNERPconnectionString)) {
                    _return = _spDbCtx.GetRptPokerSettleComm(pYearMth, pAgentCodeIn, pShowSubLevel, pFDate, pTDate).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public DataContext.SUNERP.ReportContext.GetRptPokerCounterBalResult GetRptPokerCounterBal(string pType, int? pCompNo, string pCageCodeIn, DateTime? pDate, string pShift) {
            DataContext.SUNERP.ReportContext.GetRptPokerCounterBalResult _rtn = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtn = _dc.GetRptPokerCounterBal(pType, pCompNo, pCageCodeIn, pDate, pShift, "1", "", 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, "", "", "POKER", null).ToList().FirstOrDefault();
                }
                return _rtn;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptPokerCounterBal", e);
                throw new Exception(e.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptPokerAgentRollInfoResult> GetRptPokerAgentRollInfo(int? pCompNo, string pCageCodeIn, DateTime? pDate, string pShift) {
            List<DataContext.SUNERP.ReportContext.GetRptPokerAgentRollInfoResult> _lst = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _lst = _dc.GetRptPokerAgentRollInfo(pCompNo, pCageCodeIn, pDate, pShift, "", "").ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptPokerCounterBal", e);
                throw new Exception(e.Message);
            }
        }


        public List<GetRptAgentLockResult> GetRptAgentLockList(int? pCompNo, DateTime? pFDate, DateTime? pTDate, string pActionCode, string pLineGrp) {
            try {
                var _return = new List<GetRptAgentLockResult>();
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptAgentLock(pCompNo, pFDate, pTDate, pActionCode, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptBonusGiftResult> GetRptvwBonusGiftList(DateTime? pFDate, DateTime? pTDate, string pActionCodeIn, int? pCompNo, string pType, string pLineGrp) {
            try {
                var _return = new List<GetRptBonusGiftResult>();
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptBonusGift(pFDate, pTDate, pActionCodeIn, pCompNo, pType, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptBonusPointsLogResult> GetRptvwBonusPointsLogList(string pYearMth, string pStatusA) {
            try {
                var _return = new List<GetRptBonusPointsLogResult>();
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptBonusPointsLog(pYearMth, pStatusA).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptOperateExternalPeriodResult> GetRptOperateExternalPeriodList(DateTime? pFromDate, DateTime? pToDate, string pLineGrp) {
            try {
                List<GetRptOperateExternalPeriodResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptOperateExternalPeriod(pLineGrp, pFromDate, pToDate).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptRemittanceTranResult> GetRptRemittanceTranList(int pCompNo, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pType, string pLineGrp, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptRemittanceTranResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptRemittanceTran(pCompNo, pFDate, pTDate, pType, pAgentCodeIn, pLineGrp, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAgentRoveTranResult> GetRptVwAgentRoveTran(long? pRowId, string pLineGrp, string pStatus) {
            try {
                List<GetRptAgentRoveTranResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptAgentRoveTran(pRowId, pLineGrp, pStatus).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptUserEnquiryLogResult> GetUserEnquiryLog(string _pAgentCodeIn, DateTime _pFDate, DateTime _pTDate, string _pUsrID, string _pUsrName, string pLineGrp) {
            try {
                List<GetRptUserEnquiryLogResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptUserEnquiryLog(_pAgentCodeIn, _pFDate, _pTDate, _pUsrID, _pUsrName, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptIOUPenaltySettleResult> GetIOUPenaltySettle(string pLocation, string pLocationGrp, int pCompNo, DateTime? pFromDate, DateTime? pToDate, string pAgentCodeIn, string pLineGrp, string pMType) {
            try {
                List<GetRptIOUPenaltySettleResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptIOUPenaltySettle(pLocation, pLocationGrp, pCompNo, pFromDate, pToDate, pAgentCodeIn, pLineGrp, pMType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptFreezePenaltySettleResult> GetRptFreezePenaltySettle(string pLocation, string pLocationGrp, int pCompNo, DateTime? pFromDate, DateTime? pToDate, string pAgentCodeIn, string pLineGrp, string pMType, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptFreezePenaltySettleResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptFreezePenaltySettle(pLocation, pLocationGrp, pCompNo, pFromDate, pToDate, pAgentCodeIn, pLineGrp, pMType, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptFollowerResult> GetRptFollower(string pLocation, string pLocationGrp, int pCompNo, DateTime? pFromDate, DateTime? pToDate, string pAgentCodeIn, string pUsrID, string pUsrCName, string pReject, string pLineGrp) {
            try {
                List<GetRptFollowerResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptFollower(pLocation, pLocationGrp, pCompNo, pFromDate, pToDate, pAgentCodeIn, pUsrID, pUsrCName, pReject, pLineGrp).ToList();
                    //if (IsOperateNewDbFlow() && _return != null && _return.Count() > 0) {
                    //    WS_OPDB.OperateDbSoapClient _opDbs = new WS_OPDB.OperateDbSoapClient();
                    //    WS_OPDB.OpTableCodeKeyModel[] _pOpTableKeyList = (
                    //            from o in _return
                    //            group o by o.wOperateTranDtlRID into g
                    //            select new WS_OPDB.OpTableCodeKeyModel() { wKey = g.Key.ToString() }).ToArray();

                    //    List<WS_OPDB.OPDB_GetValue_GetRptFollowerResult> _getValue_GetRptFollowerList = _opDbs.OPDB_GetValue_GetRptFollower(new WS_OPDB.OPDB_GetValue_ByTableCodeKeyListRt() { pOpTableKeyList = _pOpTableKeyList }).ToList();

                    //    if (_getValue_GetRptFollowerList != null && _getValue_GetRptFollowerList.Count() > 0) {
                    //        string pMsg = "";

                    //        List<OpTableCodeKeyModel> _keyModelList = new List<OpTableCodeKeyModel>();
                    //        _keyModelList.AddRange(
                    //            from o in _getValue_GetRptFollowerList
                    //            where !string.IsNullOrEmpty(o.wGameSite)
                    //            group o by o.wGameSite into g
                    //            select new OpTableCodeKeyModel() { wKey = g.Key, wTableName = "mLookUp" });
                    //        _keyModelList.AddRange(
                    //            from o in _getValue_GetRptFollowerList
                    //            where !string.IsNullOrEmpty(o.wAgentCodeIn)
                    //            group o by o.wAgentCodeIn into g
                    //            select new OpTableCodeKeyModel() { wKey = g.Key, wTableName = "mAgent" });
                    //        _keyModelList.AddRange(
                    //            from o in _getValue_GetRptFollowerList
                    //            where o.wCompNo != null
                    //            group o by o.wCompNo into g
                    //            select new OpTableCodeKeyModel() { wKey = g.Key.ToString(), wTableName = "mCompany" });

                    //        List<OP_GetValue_GetRptFollowerResult> _OP_GetValue_GetRptFollowerList = OP_GetValue_GetRptFollower(_keyModelList, ref pMsg).ToList();

                    //        if (_OP_GetValue_GetRptFollowerList != null && _OP_GetValue_GetRptFollowerList.Count() > 0) {
                    //            _getValue_GetRptFollowerList.ForEach(r => r.wTitle = _OP_GetValue_GetRptFollowerList.Where(s => s.wTableName == "mLookUp" && s.wKey == r.wGameSite).Select(s => s.wValue).FirstOrDefault());
                    //            _getValue_GetRptFollowerList.ForEach(r => r.wAgentCode_Display = _OP_GetValue_GetRptFollowerList.Where(s => s.wTableName == "mAgent" && s.wKey == r.wAgentCodeIn).Select(s => s.wValue).FirstOrDefault());
                    //            _getValue_GetRptFollowerList.ForEach(r => r.wAgentCName = _OP_GetValue_GetRptFollowerList.Where(s => s.wTableName == "mAgent" && s.wKey == r.wAgentCodeIn).Select(s => s.wValue1).FirstOrDefault());
                    //            _getValue_GetRptFollowerList.ForEach(r => r.wCompCName = _OP_GetValue_GetRptFollowerList.Where(s => s.wTableName == "mCompany" && s.wKey == r.wCompNo.ToString()).Select(s => s.wValue).FirstOrDefault());
                    //            _getValue_GetRptFollowerList.ForEach(r => r.wLocation = _OP_GetValue_GetRptFollowerList.Where(s => s.wTableName == "mCompany" && s.wKey == r.wCompNo.ToString()).Select(s => s.wValue1).FirstOrDefault());
                    //            _getValue_GetRptFollowerList.ForEach(r => r.wLocationGrp = _OP_GetValue_GetRptFollowerList.Where(s => s.wTableName == "mCompany" && s.wKey == r.wCompNo.ToString()).Select(s => s.wValue2).FirstOrDefault());

                    //            _return = (from a in _return
                    //                       join b in _getValue_GetRptFollowerList on a.wOperateTranDtlRID equals b.wOperateTranDtlRowID
                    //                       where (pCompNo == 0 || a.wCompNo == pCompNo || b.wCompNo == pCompNo)
                    //                       && (pLocation == "" || a.wCustWinLossTranLocation == pLocation || b.wLocation == pLocation)
                    //                       && (pLocationGrp == "" || a.wCustWinLossTranLocationGrp == pLocationGrp || b.wLocationGrp == pLocationGrp)
                    //                       orderby a.wCustWinLossTranRID, a.wOperateTranDtlRID, a.RowID
                    //                       select new GetRptFollowerResult {
                    //                           wAgentCodeIn = a.wAgentCodeIn ?? b.wAgentCodeIn,
                    //                           wAgentCode_Display = a.wAgentCode_Display ?? b.wAgentCode_Display,
                    //                           wAgentCName = a.wAgentCName ?? b.wAgentCName,
                    //                           wCompNo = a.wCompNo ?? b.wCompNo,
                    //                           wCompCName = a.wCompCName ?? b.wCompCName,
                    //                           wAgentStaffName = a.wAgentStaffName,
                    //                           wCustName = a.wCustName,
                    //                           wRealStartTime = a.wRealStartTime,
                    //                           wRealEndTime = a.wRealEndTime,
                    //                           wWinLoss = a.wWinLoss,
                    //                           wGameSite = b.wGameSite,
                    //                           wIntroducer = b.wIntroducer,
                    //                           wOperateRefNo = b.wOperateRefNo,
                    //                           wUsrId = a.wUsrId,
                    //                           wUsrCName = a.wUsrCName,
                    //                           wStatus = a.wStatus,
                    //                           wStartDt = a.wStartDt,
                    //                           wEndDt = a.wEndDt,
                    //                           wRemark = a.wRemark,
                    //                           wAuthBy = a.wAuthBy,
                    //                           wUpdDt = a.wUpdDt
                    //                       }).ToList();
                    //        }
                    //    }
                    //}
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptTableFollowerResult> GetRptTableFollower(string pLocation, string pLocationGrp, int pCompNo, DateTime? pFromDate, DateTime? pToDate, string pAgentCodeIn, string pUsrID, string pUsrCName, char pStatus, string pCageCodeIn, string pLineGrp) {
            try {
                List<GetRptTableFollowerResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptTableFollower(pLocation, pLocationGrp, pCompNo, pFromDate, pToDate, pAgentCodeIn, pUsrID, pUsrCName, pStatus, pCageCodeIn, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_GetRptFollowerResult> OP_GetValue_GetRptFollower(List<OpTableCodeKeyModel> _tableKeyList, ref string pMsg) {
            List<OP_GetValue_GetRptFollowerResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(_tableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_GetRptFollower(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptPlaceNotifyTranResult> GetRptPlaceNotifyTran(int pCompNo, string pAgentCodeIn, DateTime? pStartDate, DateTime? pEndDate, char pShowConfirmed, string pLineGrp) {
            try {
                List<GetRptPlaceNotifyTranResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptPlaceNotifyTran(pCompNo, pAgentCodeIn, pStartDate, pEndDate, pShowConfirmed, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSpecialIOUPenalty_DtlResult> GetSpecialIOUPenalty_Dtl(int pCompMainNo, int pCompNo, string pMainCageCodeIn, string pCageCodeIn, string pAgentCodeIn, string pRefNo, DateTime? pGenerateDate,
                            string pYearMth, DateTime? pStartDate, DateTime? pCutOffDate, string pLineGrp, string pShowDisable, string pShowRemainPenalty, string pShowLineGrp,
                            string pPreview, long? pUpdBy, string pPenaltyType) {
            try {
                List<GetSpecialIOUPenalty_DtlResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetSpecialIOUPenalty_Dtl(pCompMainNo, pCompNo, pMainCageCodeIn, pCageCodeIn, pAgentCodeIn, pRefNo, pGenerateDate, pYearMth,
                                                        pStartDate, pCutOffDate, pLineGrp, pShowDisable, pShowRemainPenalty, pShowLineGrp, pPreview, pUpdBy, pPenaltyType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        #region mUsr

        public GetRptMUsrByIdResult GetMUsrById(long? pRowId) {
            try {
                GetRptMUsrByIdResult _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptMUsrById(pRowId).FirstOrDefault();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public string GetVwUsrCName(string pRowId) {
            Int64 _RowID = Convert.ToInt64((pRowId == "" ? "0" : pRowId));
            //vwUsr _rec = this.ObjectContext.vwUsr.Where(q => q.RowID == _RowID).FirstOrDefault();
            var _rec = GetMUsrById(_RowID);
            if (_rec != null) {
                return _rec.wCName;
            } else {
                return "";
            }
        }

        #endregion mUsr

        public List<GetRptExpTranResult> GetRptVwExpTranList(int pCompNo, string pLineGrp, string pAgentCodeIn, string pCardCode, string pYearMth) {
            try {
                List<GetRptExpTranResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptExpTran(pCompNo, pLineGrp, pAgentCodeIn, pCardCode, pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptFnLevelListWithFilterResult> GetRptFnLevelListWithFilterList(DateTime? pShareDate, string pYearMth, string pShowBaseLevel, string pBaseOnShareLevel, string pFilterAgentCodeIn, string pFilterLvlAgentCodeIn, Int32 pRequestLevel, string pIsSHRMode) {
            try {
                List<GetRptFnLevelListWithFilterResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptFnLevelListWithFilter(pShareDate, pYearMth, pShowBaseLevel, pBaseOnShareLevel, pFilterAgentCodeIn, pFilterLvlAgentCodeIn, pRequestLevel, pIsSHRMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCustStayInfoResult> GetCustStayInfoList(int pCompNo, string pLineGrp, string pAgentCodeIn, DateTime? pFromDate, DateTime? pToDate) {
            try {
                List<GetRptCustStayInfoResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptCustStayInfo(pCompNo, pLineGrp, pAgentCodeIn, pFromDate, pToDate).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<RemoteMachineModels.RemoteActionDataDisplay> GetRemoteOperationList(int pCompNo, DateTime? pFromDateTime, DateTime? pToDateTime, string pType, string pLineGrp) {
            var _rtnList = new List<RemoteMachineModels.RemoteActionDataDisplay>();

            List<GetRptRemoteOperationLstResult> _roList = this.GetRptRemoteOpList(pCompNo, pFromDateTime, pToDateTime, pType, pLineGrp);

            foreach (var _ro in _roList) {
                Type _t = typeof(RemoteMachineModels.ActionData);
                var _rdd = (RemoteMachineModels.RemoteActionDataDisplay)JsonConvert.DeserializeObject(_ro.wData, typeof(RemoteMachineModels.RemoteActionDataDisplay));

                _rdd.RowID = _ro.RowID;
                string _pTypeName = String.Empty;
                if (!string.IsNullOrWhiteSpace(_ro.wType))
                    switch (Utils.ParseEnum<RemoteOpType>(_ro.wType)) {
                        case RemoteOpType.ROLL:
                            _pTypeName = Lang.txtRoll;
                            break;
                        case RemoteOpType.ROLL_C:
                            _pTypeName = Lang.txtAddCapital;
                            break;
                        case RemoteOpType.STORE_M:
                            _pTypeName = Lang.txtStore_Marker;
                            break;
                        case RemoteOpType.CHIP_B:
                            _pTypeName = Lang.txtChipTranTypeB;
                            break;
                        default:
                            break;
                    }

                _rdd.wTypeName = _pTypeName;//_ro.wType == "ROLL" ? Lang..RemoteRollingTypeROLL : _ro.wType == "ROLL_C" ? Lang..RemoteRollingTypeROLL_C : "";
                _rdd.wAgentCode = _ro.wAgentCode;
                _rdd.wCompName = _ro.wCompCName;
                _rdd.wStatus = _ro.wStatus.ToString();
                _rdd.wRequestUpdByName = _ro.wUsrCName;
                _rdd.wRequestUsrId = _ro.wUsrId;
                _rdd.wRequestDtStr = _ro.wRequestDt.ToString(ConstantString.STR_DATEMINUTE);
                _rdd.wIsNeededAddCapital = (_ro.wIsNeededAddCapital == 1);
                _rtnList.Add(_rdd);
            }

            return _rtnList;
        }

        public List<GetRptRemoteOperationLstResult> GetRptRemoteOpList(int? pCompNo, DateTime? pFDate, DateTime? pTDate, string pType, string pLineGrp) {
            try {
                List<GetRptRemoteOperationLstResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptRemoteOperationLst(pCompNo, pFDate, pTDate, pType, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptERollTranResult> GetRptERollTranList(long? pRowId, string pTranNo, string pAgentCodeIn, string pStatus) {
            try {
                List<GetRptERollTranResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptERollTran(pRowId, pTranNo, pAgentCodeIn, pStatus).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //public List<GetRptCreditControlResult> GetCreditControlReport(string pAgentCodeIn, DateTime? pDate, string pShowSubLevel, string pBadDebt, string pFreeze, Int32 pReturnDayRemind
        //    ,string pNotHoldCommission, string pShowAll, string pLineGrp) {
        public List<GetRptCreditControlV2Result> GetCreditControlReport(string pAgentCodeIn, string pShowSubLevel, string pLabel, string pOnlyOverdue, string pIsBookmark, string pNotShowHoldComm, int pFailFm, int pFailTo,
                    int pDisConnectFm, int pDisConnectTo, int pAppointmentFm, int pAppointmentTo, int pDayPassedFm, int pDayPassedTo, int pNoReturnFm, int pNoReturnTo, int pOutStandingPenaltyFm, int pOutStandingPenaltyTo, decimal pOverdueFm, decimal pOverdueTo,
                    decimal pOverdueOrderPc, decimal pOverdueAmtPc, int pCreditExpDay, DateTime? pAppointmentDateFm, DateTime? pAppointmentDateTo, DateTime? pFollowDateFm, DateTime? pFollowDateTo, DateTime? pSolutionExpDateFm, DateTime? pSolutionExpDateTo,
                    string pBadDebt, string pFreeze, string pShowAll, string pHasPlan, string pNoPlan, string pAppointmentStatus, DateTime? pDate,
                    string pContactMethod, string pResponseStatus, string pStoreNoInt, string pNonNotice, string pSmallAmount, string pIsAttention, string pCreditFull, string pFirstCreditMarkerExpire, string pOnlyInterest, string pIsGroup, string pHoldComm,
                    string pWithoutFreezeAmt, int pDayMissingContactFm, int pDayMissingContactTo, int pSuccessFm, int pSuccessTo, string pLineGrp, string pArrearage) {
            try {
                List<GetRptCreditControlV2Result> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    //_return = _spDbCtx.GetRptCreditControl(pAgentCodeIn, pDate, pShowSubLevel, pBadDebt, pFreeze, pReturnDayRemind, pNotHoldCommission, pShowAll, pLineGrp).ToList();
                    _return = _spDbCtx.GetRptCreditControlV2(pAgentCodeIn, (pShowSubLevel ?? "").FirstOrDefault(), pLabel, (pOnlyOverdue ?? "").FirstOrDefault(), (pIsBookmark ?? "").FirstOrDefault(), (pNotShowHoldComm ?? "").FirstOrDefault(), pFailFm, pFailTo,
                        pDisConnectFm, pDisConnectTo, pAppointmentFm, pAppointmentTo, pDayPassedFm, pDayPassedTo, pNoReturnFm, pNoReturnTo, pOutStandingPenaltyFm, pOutStandingPenaltyTo, pOverdueFm, pOverdueTo,
                        pOverdueOrderPc, pOverdueAmtPc, pCreditExpDay, pAppointmentDateFm, pAppointmentDateTo, pFollowDateFm, pFollowDateTo, pSolutionExpDateFm, pSolutionExpDateTo, (pBadDebt ?? "").FirstOrDefault(), (pFreeze ?? "").FirstOrDefault(),
                        (pShowAll ?? "").FirstOrDefault(), (pHasPlan ?? "").FirstOrDefault(), (pNoPlan ?? "").FirstOrDefault(), pAppointmentStatus, pDate,
                        pContactMethod, pResponseStatus, (pStoreNoInt ?? "").FirstOrDefault(), (pNonNotice ?? "").FirstOrDefault(), (pSmallAmount ?? "").FirstOrDefault(), (pIsAttention ?? "").FirstOrDefault(),
                        (pCreditFull ?? "").FirstOrDefault(), (pFirstCreditMarkerExpire ?? "").FirstOrDefault(), (pOnlyInterest ?? "").FirstOrDefault(), (pIsGroup ?? "").FirstOrDefault(), (pHoldComm ?? "").FirstOrDefault(),
                        (pWithoutFreezeAmt ?? "").FirstOrDefault(), pDayMissingContactFm, pDayMissingContactTo, pSuccessFm, pSuccessTo, pLineGrp, (pArrearage ?? "").FirstOrDefault()).ToList();

                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        #region spaCalcChipTranInterestResult

        public List<CalcChipTranInterestResult> GetCalcChipTranInterest(string pYear, string pMonth, string pConfirmUpdate, string pGenerateData, int pRowCompNo, string pRowCageCodeIn, long? pUpdBy = null,
                                                                            string pAgentCodeIn = "", string pUserLineGrp = "", string pBatchNo = "") {
            List<CalcChipTranInterestResult> _rtnList = new List<CalcChipTranInterestResult>();
            DateTime? pUpdDt = DateTime.UtcNow.AddHours(8);
            int? retCode = 0;
            string ErrMessage = string.Empty;

            try {
                if (pConfirmUpdate == "Y") {
                    string _debitCard = string.Empty;
                    if (pUserLineGrp == "") {
                        var sysTable = this.GetRptSysTableFirst("IR_SYSDEBUCTACC");
                        if (sysTable != null) {
                            _debitCard = sysTable.wValue;
                        }
                    } else {
                        var sysTable = this.GetRptSysTableFirst("IR_SYSDEBUCTACC_" + pUserLineGrp);
                        if (sysTable != null) {
                            _debitCard = sysTable.wValue;
                        }
                    }

                    if (string.IsNullOrEmpty(_debitCard)) {
                        throw new Exception(RollsMary.Share.Resources.Lang.txtMsgCannotFindDebitCard);
                    }
                }
                string _rtnBatchNo = "";
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    if (pConfirmUpdate == "Y" || pGenerateData == "Y") {
                        char? pViewOnly = null;
                        string pRecalAgentCode = null;
                        int? _retCode = 0;
                        _spDbCtx.CalcChipTranInterest(pYear, pMonth, pConfirmUpdate, pGenerateData, pRowCompNo, pRowCageCodeIn, pUpdBy, pUpdDt, pViewOnly, pAgentCodeIn, pUserLineGrp, pRecalAgentCode, pBatchNo, ref _rtnBatchNo, ref _retCode, ref ErrMessage);
                    } else {
                        var _q = _spDbCtx.CalcChipTranInterest(pYear, pMonth, pConfirmUpdate, pGenerateData, pRowCompNo, pRowCageCodeIn, pUpdBy, pUpdDt, 'N', pAgentCodeIn,
                                                                       pUserLineGrp, "", "", ref _rtnBatchNo, ref retCode, ref ErrMessage).ToList();
                        if (_q.Any()) {
                            _rtnList = _q.ToList();
                            if (retCode != null)
                                if (retCode != 0)
                                    throw new Exception(ErrMessage);
                        } else {
                            _rtnList = new List<CalcChipTranInterestResult>();
                            if (retCode != null)
                                if (retCode != 0)
                                    throw new Exception(ErrMessage);
                        }
                    }
                }
            } catch (Exception ex) {
                if (ErrMessage != "") {
                    string _errMessage = (ErrMessage != "") ? ErrMessage : "SP No Return";
                    throw new Exception(_errMessage);
                } else {
                    throw ex;
                }
            }
            return _rtnList;
        }

        #endregion spaCalcChipTranInterestResult

        public string GetMCompanyLocationCNameByLocationGrp(string pLocationGrp, string pLangCode = "zh-TW") {
            string _locationName = string.Empty;
            string _location = string.Empty;
            try {
                //_location = ObjectContext.mCompany.Where(q => q.wLocationGrp == pLocationGrp && q.wStatus == "A").FirstOrDefault().wLocation;
                //_locationName = ObjectContext.mLookUp.Where(q => q.wType == "COUNTRY" && q.wActive == "Y" && q.wCode == _location).FirstOrDefault().wTitle;
                var mComp = this.GetRptCompanyList(0, pLocationGrp, "A").FirstOrDefault();
                if (mComp != null) {
                    if (this.GetLookUpLang("TT_LOCATION", mComp.wLocation, pLangCode).Any()) {
                        _locationName = this.GetLookUpLang("TT_LOCATION", mComp.wLocation, pLangCode).FirstOrDefault().wTitle;
                    } else {
                        var lookup = this.GetRptLookUpList("", "COUNTRY", mComp.wLocation, "Y").FirstOrDefault();
                        if (lookup != null) {
                            if (pLangCode == "en-GB")
                                _locationName = lookup.wDescr;
                            else
                                _locationName = lookup.wTitle;
                        }
                    }
                }
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
            return _locationName;
        }
        public List<GetRptExpTranByFilterResult> GetRptExpTranByFilter(string pLineGrp, int pCompNo, string pCageCodeIn, string pAgentCodeIn,
          string pExpCode, string pPrtGrp, DateTime? pFromDate, DateTime? pToDate, string pVoucherNo, string pRoomNo, string pExpGroup, string pExpSite, string pLocationGrp, string pCurrCode, string pLang) {
            //__userLineGrp = GetLineGrp();
            //Follow the UI that no pYearMth handling
            //pYearMth = (pFromDate != DateTime.MinValue || pToDate != DateTime.MinValue) ? "" : pYearMth;

            List<GetRptExpTranByFilterResult> _rtn = null;

            /*
            int _mainCompNo = 0;
            DateTime? _fromDate = pFromDate;
            DateTime? _toDate = pToDate;
            mSettlePeriod _rec = null;
            GetSettlePeriodList()
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                _spDbCtx.GetRptSettlePeriodMaxYearMonth(dt, ref _return);
            }

            if (pYearMth != "") {
                if (pCompNo != -1 || pCompNo == 0) {
                    _mainCompNo = GetMainCompNo(pCompNo, "");
                } else {
                    _mainCompNo = GetMainCompNo(pCompNo, pLocationGrp);
                }
                if (this. __Rollex_RptContext.mSettlePeriod.Where(q => q.wCompNo == _mainCompNo && q.wYear + q.wMonth == pYearMth).Any()) {
                    _rec = this.__Rollex_RptContext.mSettlePeriod.Where(q => q.wCompNo == _mainCompNo && q.wYear + q.wMonth == pYearMth).FirstOrDefault();
                    _fromDate = _rec.wStartDate;
                    _toDate = _rec.wEndDate;
                }
            }

            _fromDate = Convert.ToDateTime(_fromDate);
            _toDate = Convert.ToDateTime(_toDate);
            */
            //
            /*
            IEnumerable<vwExpTran> _rtn = (from q in __Rollex_RptContext.vwExpTran
                                           where (pCompNo == -1 || pCompNo == 0 || q.wCompNo == (int)pCompNo)
                                               && (pCageCodeIn == "" || q.wCageCodeIn == pCageCodeIn)
                                               // && (pAgentCode == "" || (q.wAgentCode == pAgentCode || q.wAgentCode_Old == pAgentCode || q.wAgentCode_Src == pAgentCode || q.wAgentCode_Display == pAgentCode) )
                                               && (pAgentCodeIn == "" || q.wAgentCodeIn == pAgentCodeIn)
                                               && (pExpCode == "" || q.wExpTypeCode == pExpCode)
                                               && (pFromDate == null || q.wFmDate >= (DateTime)_fromDate)
                                               && (pToDate == null || q.wToDate <= (DateTime)_toDate)
                                               && (pPrtGrp == "" || q.wPrtGrp == pPrtGrp)
                                               && (pVoucherNo == "" || q.wVoucherNo == pVoucherNo)
                                               && (pRoomNo == "" || q.wRoomNo.StartsWith(pRoomNo))
                                               && (pExpGroup == null || (pExpGroup == "" && q.wExpGroup != "UO") || (pExpGroup != "" && q.wExpGroup == pExpGroup))
                                               && (pExpSite == "ALL" || q.wExpSite == pExpSite)
                                               && (pLineGrp == "" || q.wLineGrp == pLineGrp || q.wViewGrp == pLineGrp)
                                               && (pLocationGrp == "" || q.wCompLocationGrp == pLocationGrp)
                                               && (pCurrCode == "" || q.wCurCode == pCurrCode)
                                           select q).ToList<vwExpTran>();//.ThenByDescending(od => od.wCurDateTime);
               */
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                _rtn = _spDbCtx.GetRptExpTranByFilter(pCompNo, pCageCodeIn, pAgentCodeIn, pExpCode, pFromDate, pToDate, pPrtGrp, pVoucherNo, pRoomNo, pExpGroup, pExpSite, pLineGrp, pLocationGrp, pCurrCode, pLang).ToList();
            }
            return _rtn;
        }
        public List<GetRptExpTranAgentCodeInByFilterResult> GetVwExpTranAgentCodeInByFilter(string pLineGrp, int pCompNo, string pCageCodeIn, string pAgentCodeIn,
              string pExpCode, string pExpCategory, string pPrtGrp, DateTime? pFromDate, DateTime? pToDate, string pVoucherNo, string pRoomNo, string pExpGroup, string pExpSite) {
            try {
                //__userLineGrp = GetLineGrp();
                //Follow the UI that no pYearMth handling
                //pYearMth = (pFromDate != DateTime.MinValue || pToDate != DateTime.MinValue) ? "" : pYearMth;

                //var _rtn = (from q in __Rollex_RptContext.vwExpTran
                //                               where (pCompNo == -1 || pCompNo == 0 || q.wCompNo == (int)pCompNo)
                //                                   && (bCageCodeIn == "" || q.bCageCodeIn == bCageCodeIn)
                //                                   // && (pAgentCode == "" || (q.wAgentCode == pAgentCode || q.wAgentCode_Old == pAgentCode || q.wAgentCode_Src == pAgentCode || q.wAgentCode_Display == pAgentCode) )
                //                                   //&& (pAgentCodeIn == "" || q.wAgentCodeIn == pAgentCodeIn)
                //                                   && (pExpCode == "" || q.wExpTypeCode == pExpCode)
                //                                   && (pFromDate == null || q.wFmDate >= (DateTime)pFromDate)
                //                                   && (pToDate == null || q.wToDate <= (DateTime)pToDate)
                //                                   && (pPrtGrp == "" || q.wPrtGrp == pPrtGrp)
                //                                   && (pVoucherNo == "" || q.wVoucherNo == pVoucherNo)
                //                                   && (pRoomNo == "" || q.wRoomNo.StartsWith(pRoomNo))
                //                                   && (pExpGroup == null || (pExpGroup == "" && q.wExpGroup != "UO") || (pExpGroup != "" && q.wExpGroup == pExpGroup))
                //                                   && (pExpSite == "ALL" || q.wExpSite == pExpSite)
                //                                   && (pLineGrp == "" || q.wLineGrp == pLineGrp)
                //                               select q).ToList<vwExpTran>();//.ThenByDescending(od => od.wCurDateTime);

                List<GetRptExpTranAgentCodeInByFilterResult> _rtn = null;

                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rtn = _spDbCtx.GetRptExpTranAgentCodeInByFilter(pCompNo, pCageCodeIn, pExpCode, pExpCategory, pFromDate, pToDate, pPrtGrp, pVoucherNo, pRoomNo, pExpGroup, pExpSite, pLineGrp).ToList();
                }
                if (!String.IsNullOrEmpty(pAgentCodeIn)) {
                    // SHD_MODE --------------------------------------------------------------------------
                    //var _agent = GetMAgentByCodeIn(pAgentCodeIn);
                    var _agent = this.GetRptAgentList(pAgentCodeIn, string.Empty);
                    //List<fnGetLevelListWithFilter_Result> _SHDagentCodeInLst = new List<fnGetLevelListWithFilter_Result>();
                    List<GetRptFnLevelListWithFilterResult> _SHDagentCodeInLst = new List<GetRptFnLevelListWithFilterResult>();
                    _SHDagentCodeInLst.Add(new GetRptFnLevelListWithFilterResult() { wAgentCodeIn = pAgentCodeIn });
                    if (_agent.Any()) {
                        if (_agent.FirstOrDefault().wAgentLevel == 1 && _agent.FirstOrDefault().wType == "AGENT") {
                            DateTime _toDate = pToDate.Value.Date;
                            DateTime _now = DateTime.UtcNow.AddHours(8);
                            //string _yearMth = this.__Rollex_RptContext.mSettlePeriod.Where(q => _toDate >= q.wStartDate && _toDate <= q.wEndDate).Max(q => q.wYear + q.wMonth) ?? _now.ToString("yyyyMM");
                            string _yearMth = GetMSettlePeriodMaxYearMonth(_toDate) ?? _now.ToString("yyyyMM");
                            _SHDagentCodeInLst.AddRange(this.GetRptFnLevelListWithFilterList(null, _yearMth, "N", "N", "", pAgentCodeIn, 0, "Y"));
                        }
                    }
                    _rtn = _rtn.Where(q => _SHDagentCodeInLst.Select(r => r.wAgentCodeIn).Contains(q.wAgentCodeIn)).ToList();
                    //----------------------------------------------------------------------------------
                    //_lst = _lst.Where(q => q.wAgentCodeIn == pAgentCodeIn);
                }

                return _rtn;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public string GetMSettlePeriodMaxYearMonth(DateTime? dt) {
            try {
                string _return = string.Empty;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _spDbCtx.GetRptSettlePeriodMaxYearMonth(dt, ref _return);
                }
                if (_return == "") _return = null;
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptPlaceCustResult> GetRptPlaceCust(string pLocation, string pLocationGrp, int pCompNo, string pCageCodeIn, string pLineGrp, DateTime? pDate, string pCurrCode) {
            try {
                List<GetRptPlaceCustResult> _lst = null;

                string _wPlaceExcludeLineGrp = GetPlaceExcludeLineGrp(pLineGrp, "", pCompNo, pCageCodeIn);
                string[] _wPlaceExcludeLineGrpAry = _wPlaceExcludeLineGrp.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);

                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _lst = _spDbCtx.GetRptPlaceCust(pCompNo, pLineGrp, _wPlaceExcludeLineGrp, pLocation, pLocationGrp, pDate, pCurrCode).ToList();
                }
                return _lst;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCustWinLossTranDisplayResult> GetRptVwCustWinLossTranDisplay(string pLocation, string pLocationGrp, int pCompNo, string pCageCodeIn, string pLineGrp, DateTime? pDate) {
            try {
                List<GetRptCustWinLossTranDisplayResult> _lst = null;
                //When silverlight operate in OOB mode, It use excel to open excel workbook which doesn't provide any cookie.
                //It leads to all loginInfo is missing ,so I hide GetLineGrp() temporary to output the excel report first
                //I don't know what does GetLineGrp() do , if anyone know please kindly add comment at the top of this file Thx :)

                //__userLineGrp = GetLineGrp();
                string _wPlaceExcludeLineGrp = GetPlaceExcludeLineGrp(pLineGrp, "", pCompNo, pCageCodeIn);
                string[] _wPlaceExcludeLineGrpAry = _wPlaceExcludeLineGrp.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);

                //__userLineGrp = pLineGrp;

                //if (pCompNo != 0) {
                //    _lst = ObjectContext.vwCustWinLossTranDisplay.Where(q => q.wCompNo == pCompNo && ((__userLineGrp == "" || q.wLineGrp == __userLineGrp || q.wViewGrp == __userLineGrp) || (q.wRollTranNo == null || q.wRollTranNo == "")) &&
                //                                                             (!_wPlaceExcludeLineGrp.Contains(q.wLineGrp)) && (pLocation == "" || q.wCompLocation == pLocation) && (pLocationGrp == "" || q.wCompLocationGrp == pLocationGrp)
                //                                                        );
                //}
                //else {
                //    _lst = ObjectContext.vwCustWinLossTranDisplay.Where(q => ((__userLineGrp == "" || q.wLineGrp == __userLineGrp || q.wViewGrp == __userLineGrp) || (q.wRollTranNo == null || q.wRollTranNo == "")) &&
                //                                                             (!_wPlaceExcludeLineGrp.Contains(q.wLineGrp)) && (pLocation == "" || q.wCompLocation == pLocation) && (pLocationGrp == "" || q.wCompLocationGrp == pLocationGrp)
                //                                                        );
                //}

                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _lst = _spDbCtx.GetRptCustWinLossTranDisplay(pCompNo, pLineGrp, _wPlaceExcludeLineGrp, pLocation, pLocationGrp, pDate).ToList();
                }
                return _lst;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptRollingSumDailyResult> GetRollingSumDaily(int pAgentLevel, string pAgentCodeIn, string pCageCodeIn, string pShowLineGrp, string pShowSubLevel, string pCompNo,
                DateTime? pDate, string pIncludeOthLineGrp, string pLineGrp, string pGroupByCardCode, string pShowTour, string pRtnCur, string pLocationGrp, string pChipType,
                string pChipCode, string pCurrCode, string pPlayType, string pCustType, string pIsCompAcc, string pAgentCodeIn_CompRelate, string pLang, string pIsIncludeSecLine,
                string pIncludeInactiveAccount = "Y", string pIsExcludePropsChipAcctRolling = "N", string pIncludeProgramRolling = "N", string pWithHiddenPlay = "N") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptRollingSumDailyResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptRollingSumDaily(pAgentLevel, pAgentCodeIn, pShowLineGrp, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pDate, pIncludeOthLineGrp, pLineGrp, pGroupByCardCode,
                        pShowTour, pRtnCur, pLocationGrp, pChipType, pChipCode, pCurrCode, pPlayType, pCustType, pIsCompAcc, pAgentCodeIn_CompRelate, pLang, pIsIncludeSecLine, pIncludeInactiveAccount, pIsExcludePropsChipAcctRolling, pIncludeProgramRolling, pWithHiddenPlay).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptFBPlayWinLossCompResult> GetRptFBPlayWinLossComp(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss,
                    string pShowType, int? pIntroduceMode, long? pBPlayCompRID, string pShowCustWinLoss) {
            try {
                List<GetRptFBPlayWinLossCompResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptFBPlayWinLossComp(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceMode, pBPlayCompRID, pShowCustWinLoss).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptChipTranAmtByCodeInResult> GetChipTranAmtByAgentCodeIn(string pTranType, string pType, string pLineGrp, DateTime? pFromDate, DateTime? pToDate, int pCompNo, string pAgentCodeIn) {
            List<GetRptChipTranAmtByCodeInResult> _lst = null;

            if (!string.IsNullOrEmpty(pType) && pFromDate != null && !string.IsNullOrEmpty(pAgentCodeIn)) {
                //_lst = this.__Rollex_RptContext.vwChipTran.Where(q => (q.wType == pType)
                //                                            && (q.wAgentCodeIn == pAgentCodeIn)
                //                                            && (q.wCurDateTime < pFromDate || pFromDate == null)
                //                                            && (pCompNo == 0 || q.wCompNo == pCompNo)).OrderByDescending(od => od.wCurDateTime);
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _lst = _spDbCtx.GetRptChipTranAmtByCodeIn(pType, pAgentCodeIn, pFromDate, pCompNo).ToList();
                }
            }

            return _lst;
        }

        public List<GetCounterBalV2Result> GetCounterBalV2(string pType, int? pCompNo, string bCageCodeIn, string pDate, string pShift,
            string pCounter, string pTranNo, decimal? pNNChip_Cur, decimal? pNNChip_Safes, decimal? pCChip_Cur, decimal? pCChip_Safes, decimal? pCompCapital, decimal? pCompCapital_Lend,
            decimal? pStoreChip_Lend, decimal? pCash, decimal? pCheque, decimal? pIOU, string pLineGrp, string pCurrCode, string pShowType, string pShipCode) {
            try {
                List<GetCounterBalV2Result> _return = null;
                DateTime _date = DateTime.Now.Date;
                DateTime.TryParse(pDate, out _date);
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetCounterBalV2(pType, pCompNo, bCageCodeIn, _date, pShift, pCounter, pTranNo, pNNChip_Cur, pNNChip_Safes, pCChip_Cur, pCChip_Safes,
                            pCompCapital, pCompCapital_Lend, pStoreChip_Lend, pCash, pCheque, pIOU, pLineGrp, pCurrCode, pShowType, pShipCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<SetCounterBalV3Result> SetCounterBalV3(string pType, int? pCompNo, string bCageCodeIn, string pDate, string pShift,
            string pCounter, string pTranNo, decimal? pNNChip_Cur, decimal? pNNChip_Safes, decimal? pCChip_Cur, decimal? pCChip_Safes, decimal? pCompCapital, decimal? pCompCapital_Lend,
            decimal? pStoreChip_Lend, decimal? pCash, decimal? pCheque, decimal? pIOU, string pLineGrp, string pCounterChipCode, string pShowType) {
            try {
                List<SetCounterBalV3Result> _return = null;
                DateTime _date = DateTime.Now.Date;
                DateTime.TryParse(pDate, out _date);
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.SetCounterBalV3(pType, pCompNo, bCageCodeIn, _date, pShift, pCounter, pTranNo, pNNChip_Cur, pNNChip_Safes, pCChip_Cur, pCChip_Safes,
                            pCompCapital, pCompCapital_Lend, pStoreChip_Lend, pCash, pCheque, pIOU, pLineGrp, pShowType, pCounterChipCode, 0).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCounterRollInfoV2Result> GetCounterRollInfoV2(int pCompNo, string bCageCodeIn, DateTime pDate, string pShift, string pLineGrp, string pGroupByCardCode, string pCounterChipCode, string pShowType) {
            try {
                List<GetCounterRollInfoV2Result> _return = null;

                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetCounterRollInfoV2(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp, pGroupByCardCode, pCounterChipCode, pShowType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //public string GetRptFnCompaniesCurrStr(int? pCompNo, string pStatus, string pLocation, string pLocationGrp, string pCompanies, bool pIsCompNoZeroShowAll) {
        //    try {
        //        string _return = string.Empty;

        //        using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
        //            _spDbCtx.GetRptFnCompaniesCurrStr(pCompNo, pStatus, pLocation, pLocationGrp, pCompanies, pIsCompNoZeroShowAll, ref _return);
        //        }
        //        return _return;
        //    }
        //    catch (Exception _ex) {
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public List<GetRptCounterBalV2Result> GetRptCounterBalV2(string pCompanies, string pCageCodeIn, DateTime pDate, string pLineGrp, string pIsAllLine, string pIsViewAll, string pCurrCode, string pShowType) {
            try {
                List<GetRptCounterBalV2Result> _return = null;

                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptCounterBalV2(pCompanies, pCageCodeIn, pDate, pLineGrp, pIsAllLine, pIsViewAll, pCurrCode, pShowType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCounterBalRollInfoV2Result> GetRptCounterBalRollInfoV2(string pCompanies, string pCages, DateTime pDate, string pLineGrp, string pIsAllLine, string pIsViewAll, string pCurrCode, string pShowType) {
            try {
                List<GetRptCounterBalRollInfoV2Result> _return = null;

                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptCounterBalRollInfoV2(pCompanies, pCages, pDate, pLineGrp, pIsAllLine, pIsViewAll, pCurrCode, pShowType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<SetSettleInstantResult> GetSettleInstantRptHeader(int? pCompNo, DateTime? pDate, string pShift, string pYearMth, string pAgentCodeIn, string pLineGrp, string pCompLst,
                                                        string pCommRateLst, string pMode, string pSettleTranNo, string pUpdBy, int pDeductExpOpt,
                                                        string pInstantCardCodeIn, string pPaidAtMacau, decimal pCommToHKDFxRate, string pLocationGrp, decimal pGlobalPointFxRate, string pCurrLst, long? pCustomerRid, string pRemark,
                                                        string pSettleType, string pDrinkRateLst, string pInstantCardCodeInBPlay, string pPlayTypeCardLst, string pCompCurrencyLst, string pCommRateMILst) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                int _backup = 0;
                try {
                    List<SetSettleInstantResult> _rslt;

                    _backup = _spDbCtx.CommandTimeout;
                    _spDbCtx.CommandTimeout = 600;
                    long? _updBy = Convert.ToInt64(pUpdBy);

                    pCurrLst = string.IsNullOrEmpty(pCurrLst) ? "<ArrayOfSettlementCurrList><SettlementCurrList/></ArrayOfSettlementCurrList>" : pCurrLst;
                    XElement _pEle = XElement.Parse(pCurrLst);

                    pPlayTypeCardLst = string.IsNullOrEmpty(pPlayTypeCardLst) ? "<ArrayOfSettlementCurrList><SettlementCurrList/></ArrayOfSettlementCurrList>" : pPlayTypeCardLst;
                    XElement _pCard = XElement.Parse(pPlayTypeCardLst);

                    pCompCurrencyLst = string.IsNullOrEmpty(pCompCurrencyLst) ? "<ArrayOfCompCurrencyList><CompCurrencyList/></ArrayOfCompCurrencyList>" : pCompCurrencyLst;
                    XElement _pCompCurr = XElement.Parse(pCompCurrencyLst);

                    _rslt = _spDbCtx.SetSettleInstant(pCompNo, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, pCompLst, pCommRateLst, "H", "N", pMode,
                                                                pSettleTranNo, _updBy, pDeductExpOpt, pInstantCardCodeIn, pPaidAtMacau, pCommToHKDFxRate, pLocationGrp, pGlobalPointFxRate, _pEle, pCustomerRid, pRemark,
                                                                pSettleType, pDrinkRateLst, pInstantCardCodeInBPlay, _pCard, _pCompCurr, pCommRateMILst).ToList();
                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }

        public List<SetSettleInstantV2Result> GetSettleInstantRptHeaderV2(int? pCompNo, DateTime? pDate, string pShift, string pYearMth, string pAgentCodeIn, string pLineGrp,
                                                         string pMode, string pSettleTranNo, string pUpdBy, int pDeductExpOpt,
                                                         string pInstantCardCodeIn, string pPaidAtMacau, decimal pCommToHKDFxRate, string pLocationGrp, decimal pGlobalPointFxRate, string pCurrLst, long? pCustomerRid, string pRemark,
                                                         string pSettleType, string pInstantCardCodeInBPlay, string pCompCurrencyLst, string pAuthBy, string pCageCodeIn, string pCounter) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                int _backup = 0;
                try {
                    List<SetSettleInstantV2Result> _rslt;

                    _backup = _spDbCtx.CommandTimeout;
                    _spDbCtx.CommandTimeout = 600;
                    long? _updBy = Convert.ToInt64(pUpdBy);
                    long? _authBy = string.IsNullOrEmpty(pAuthBy) ? 0 : Convert.ToInt64(pAuthBy);

                    pCurrLst = string.IsNullOrEmpty(pCurrLst) ? "<ArrayOfSettlementCurrList><SettlementCurrList/></ArrayOfSettlementCurrList>" : pCurrLst;
                    XElement _pEle = XElement.Parse(pCurrLst);

                    //pPlayTypeCardLst = string.IsNullOrEmpty(pPlayTypeCardLst) ? "<ArrayOfSettlementCurrList><SettlementCurrList/></ArrayOfSettlementCurrList>" : pPlayTypeCardLst;
                    // XElement _pCard = XElement.Parse(pPlayTypeCardLst);

                    pCompCurrencyLst = string.IsNullOrEmpty(pCompCurrencyLst) ? "<ArrayOfCompCurrencyList><CompCurrencyList/></ArrayOfCompCurrencyList>" : pCompCurrencyLst;
                    XElement _pCompCurr = XElement.Parse(pCompCurrencyLst);

                    _rslt = _spDbCtx.SetSettleInstantV2(pCompNo, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, "H", "N", pMode,
                                                                pSettleTranNo, _updBy, pDeductExpOpt, pInstantCardCodeIn, pPaidAtMacau, pCommToHKDFxRate, pLocationGrp, pGlobalPointFxRate, _pEle, pCustomerRid, pRemark,
                                                                pSettleType, pInstantCardCodeInBPlay, _pCompCurr, _authBy, pCageCodeIn, pCounter).ToList();
                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }
        public List<GetSettleInstantPrintOutResult> GetSettleInstantRpt(string pYearMth, string pLineGrp, string pShowType, string pSettleTranNo, string pLocationGrp) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                int _backup = 0;
                try {
                    List<GetSettleInstantPrintOutResult> _rslt;
                    _backup = _spDbCtx.CommandTimeout;
                    _spDbCtx.CommandTimeout = 600;
                    _rslt = _spDbCtx.GetSettleInstantPrintOut(pYearMth, pLineGrp, pShowType, pSettleTranNo, pLocationGrp).ToList();
                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }
        public List<GetSettleInstantPrintOutV2Result> GetSettleInstantRptV2(string pYearMth, string pLineGrp, string pShowType, string pSettleTranNo, string pLocationGrp) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                int _backup = 0;
                try {
                    List<GetSettleInstantPrintOutV2Result> _rslt;
                    _backup = _spDbCtx.CommandTimeout;
                    _spDbCtx.CommandTimeout = 600;
                    _rslt = _spDbCtx.GetSettleInstantPrintOutV2(pYearMth, pLineGrp, pShowType, pSettleTranNo, pLocationGrp).ToList();
                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }
        public List<SetSettleInstantResult> GetSettleInstantRptDetail(int? pCompNo, DateTime? pDate, string pShift, string pYearMth, string pAgentCodeIn, string pLineGrp, string pCompLst,
                                                                             string pCommRateLst, string pMode, string pSettleTranNo, string pUpdBy, int pDeductExpOpt, string pInstantCardCodeIn,
                                                                             string pPaidAtMacau, decimal pCommToHKDFxRate, string pLocationGrp, decimal pGlobalPointFxRate, string pCurrLst,
                                                                             long? pCustomerRid, string pRemark, string pSettleType, string pDrinkRateLst, string pInstantCardCodeInBPlay,
                                                                             string pPlayTypeCardLst, string pCompCurrencyLst, string pCommRateMILst) {
            try {
                List<SetSettleInstantResult> _rslt;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                    long? _updBy = Convert.ToInt64(pUpdBy);
                    pCurrLst = string.IsNullOrEmpty(pCurrLst) ? "<ArrayOfSettlementCurrList><SettlementCurrList/></ArrayOfSettlementCurrList>" : pCurrLst;
                    XElement _pEle = XElement.Parse(pCurrLst);
                    pPlayTypeCardLst = string.IsNullOrEmpty(pPlayTypeCardLst) ? "<ArrayOfSettlementCurrList><SettlementCurrList/></ArrayOfSettlementCurrList>" : pPlayTypeCardLst;
                    XElement _pCard = XElement.Parse(pPlayTypeCardLst);

                    pCompCurrencyLst = string.IsNullOrEmpty(pCompCurrencyLst) ? "<ArrayOfCompCurrencyList><CompCurrencyList/></ArrayOfCompCurrencyList>" : pCompCurrencyLst;
                    XElement _pCompCurr = XElement.Parse(pCompCurrencyLst);

                    _rslt = _spDbCtx.SetSettleInstant(pCompNo, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, pCompLst, pCommRateLst, "D", "N", pMode,
                                                                pSettleTranNo, _updBy, pDeductExpOpt, pInstantCardCodeIn, pPaidAtMacau, pCommToHKDFxRate, pLocationGrp, pGlobalPointFxRate, _pEle, pCustomerRid, pRemark,
                                                                pSettleType, pDrinkRateLst, pInstantCardCodeInBPlay, _pCard, _pCompCurr, pCommRateMILst).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<SetSettleInstantV2Result> GetSettleInstantRptDetailV2(int? pCompNo, DateTime? pDate, string pShift, string pYearMth, string pAgentCodeIn, string pLineGrp,
                                                                              string pMode, string pSettleTranNo, string pUpdBy, int pDeductExpOpt, string pInstantCardCodeIn,
                                                                              string pPaidAtMacau, decimal pCommToHKDFxRate, string pLocationGrp, decimal pGlobalPointFxRate, string pCurrLst,
                                                                              long? pCustomerRid, string pRemark, string pSettleType, string pInstantCardCodeInBPlay,
                                                                              string pCompCurrencyLst, string pAuthBy, string pCageCodeIn, string pCounter) {
            try {
                List<SetSettleInstantV2Result> _rslt;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                    long? _updBy = Convert.ToInt64(pUpdBy);
                    long? _authBy = _authBy = string.IsNullOrEmpty(pAuthBy) ? 0 : Convert.ToInt64(pAuthBy);
                    pCurrLst = string.IsNullOrEmpty(pCurrLst) ? "<ArrayOfSettlementCurrList><SettlementCurrList/></ArrayOfSettlementCurrList>" : pCurrLst;
                    XElement _pEle = XElement.Parse(pCurrLst);

                    //pPlayTypeCardLst = string.IsNullOrEmpty(pPlayTypeCardLst) ? "<ArrayOfSettlementCurrList><SettlementCurrList/></ArrayOfSettlementCurrList>" : pPlayTypeCardLst;
                    //XElement _pCard = XElement.Parse(pPlayTypeCardLst);

                    pCompCurrencyLst = string.IsNullOrEmpty(pCompCurrencyLst) ? "<ArrayOfCompCurrencyList><CompCurrencyList/></ArrayOfCompCurrencyList>" : pCompCurrencyLst;
                    XElement _pCompCurr = XElement.Parse(pCompCurrencyLst);

                    _rslt = _spDbCtx.SetSettleInstantV2(pCompNo, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, "D", "N", pMode,
                                                                pSettleTranNo, _updBy, pDeductExpOpt, pInstantCardCodeIn, pPaidAtMacau, pCommToHKDFxRate, pLocationGrp, pGlobalPointFxRate, _pEle, pCustomerRid, pRemark,
                                                                pSettleType, pInstantCardCodeInBPlay, _pCompCurr, _authBy, pCageCodeIn, pCounter).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public string GetCurrCodeLocationGrp(string pLocationGrp, string pLang = "zh-TW") {
            ReportInfo _info = new ReportInfo();
            string pCurrCode = string.Empty;
            //if (ObjectContext.vwCountry.Where(q => q.wLocationGrp == pLocationGrp).Count() > 0)
            //    pCurrCode = ObjectContext.vwCountry.Where(q => q.wLocationGrp == pLocationGrp).FirstOrDefault().wCurrCode;
            var list = this.GetRptCompanyList(0, pLocationGrp, "");
            pCurrCode = list.Count > 0 ? _info.GetLookUpLang("TT_CURRENCY", list.First().wCurrCode, pLang).FirstOrDefault().wTitle : string.Empty;

            return pCurrCode;
        }
        public string GetLocationGrpByCompNo(int pCompNo) {
            string _locationGrp = string.Empty;
            //if (ObjectContext.vwCountry.Where(q => q.wLocationGrp == pLocationGrp).Count() > 0)
            //    pCurrCode = ObjectContext.vwCountry.Where(q => q.wLocationGrp == pLocationGrp).FirstOrDefault().wCurrCode;
            var list = this.GetRptCompanyList(pCompNo, "", "");
            _locationGrp = list.Count > 0 ? list.First().wLocationGrp : string.Empty;
            return _locationGrp;
        }

        public List<GetNewAgentCodeListResult> GetNewAgentCode(string pAgentCode, int pFromNum, int pToNum) {
            try {
                List<GetNewAgentCodeListResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetNewAgentCodeList(pAgentCode, pFromNum, pToNum).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRpt20ERollTranDtlResult> Get20ERollTranDtl_report() {
            try {
                List<GetRpt20ERollTranDtlResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetRpt20ERollTranDtl().ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptExpenseBF_SumResult> GetExpenseBF_Sum(string pAgentCodeIn, string pYear, string pMonth, string pLineGrp, string pLocationGrp) {
            try {
                List<GetRptExpenseBF_SumResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetRptExpenseBF_Sum(pAgentCodeIn, pYear, pMonth, pLineGrp, pLocationGrp).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        #region mOperateComp
        public List<GetRptMOperateCompResult> GetMOperateCompList(long? pRowId, string pCompGroup, char? pStatus, char? pIsoutside) {
            try {
                List<GetRptMOperateCompResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetRptMOperateComp(pRowId, pCompGroup, pStatus, pIsoutside).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public string GetCNameByGetMOperateCompList(long? pRowId, string pCompGroup, char? pStatus, char? pIsoutside) {
            string CName = string.Empty;
            if (IsOperateNewDbFlow()) {
                WS_OPDB.OperateDbSoapClient _opDbs = new WS_OPDB.OperateDbSoapClient();
                var mOperateComp = _opDbs.GetMOperateCompList(pRowId, null, null, null).FirstOrDefault();
                if (mOperateComp != null) {
                    CName = mOperateComp.wCName;
                }
            } else {
                var mOperateComp = GetMOperateCompList(pRowId, null, null, null).FirstOrDefault();
                if (mOperateComp != null) {
                    CName = mOperateComp.wCName;
                }
            }

            return CName;
        }
        #endregion mOperateComp

        public List<GetRptRollingResult> GetRptRolling(string pType, string pCompaniesm, string pFAgentCode, string pTAgentCode, DateTime? pFDate, DateTime? pTDate,
            string pYrMth, string pYear, string pLineGrp, string pGrpCardMode, string pIsAllLine, string pIsViewAll) {
            try {
                List<GetRptRollingResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetRptRolling(pType, pCompaniesm, pFAgentCode, pTAgentCode, pFDate, pTDate,
                pYrMth, pYear, pLineGrp, pGrpCardMode, pIsAllLine, pIsViewAll).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptChipTranDtl_WithoutLineGrpResult> GetRptChipTranDtl_NoGrp(int pCompNo, string pAgentCodeIn, DateTime? pFromDate, DateTime? pToDate, string pIBType, string pLineGrp, string pRefNo, string pIsInternal, string pLocation, int pCustomerRid, string pIsSysTran, string pIncludeInactiveAccount = "Y", string pLangCode = "zh-TW") {
            try {
                List<GetRptChipTranDtl_WithoutLineGrpResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetRptChipTranDtl_WithoutLineGrp(pCompNo, pAgentCodeIn, pFromDate, pToDate, pIBType, pLineGrp, pRefNo, pIsInternal, pLocation, pCustomerRid, pLangCode, pIsSysTran, pIncludeInactiveAccount).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptChipTranDtlResult> GetRptChipTranDtl(int pCompNo, string pAgentCodeIn, DateTime? pFromDate, DateTime? pToDate, string pIBType, string pLineGrp, string pRefNo, string pIsInternal, string pLocation, int pCustomerRid, string pIsSysTran, string pIncludeInactiveAccount = "Y", string pLangCode = "zh-TW", string pShowPJHold = "N", string pShowStoreHoldM = "N") {
            try {
                List<GetRptChipTranDtlResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetRptChipTranDtl(pCompNo, pAgentCodeIn, pFromDate, pToDate, pIBType, pLineGrp, pRefNo, pIsInternal, pLocation, pCustomerRid, pLangCode, pIsSysTran, pIncludeInactiveAccount, pShowPJHold, pShowStoreHoldM).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRollEnq_GrpResult> GetRollEnq_Grp(string pAgentCodeIn, string pCompStr, DateTime? pStartDate, DateTime? pEndDate, string pYearMth,
            decimal pRollingAmt, string pRecType, string pLineGrp, string pShowLevel, string pRtnCur, string pLocationGrp, string pChipType) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                int _backup = _spDbCtx.CommandTimeout;
                try {
                    List<GetRollEnq_GrpResult> _rslt = null;

                    _spDbCtx.CommandTimeout = 600;
                    _rslt = _spDbCtx.GetRollEnq_Grp(pAgentCodeIn, pCompStr, "", pStartDate, pEndDate, pYearMth,
                                                    pRollingAmt, pShowLevel, pLineGrp, pRtnCur, pLocationGrp, null, null, null, null, pChipType, "", "N", "N", "", "", "", "", "", "", "")
                                                    .Where(w => pRecType == "" || w.wRecType == pRecType).ToList();
                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }

        public List<GetRollEnqResult> GetRollEnq(string pAgentCodeIn, string pCompStr, DateTime? pFromDate, DateTime? pToDate, string pYearMth, decimal? pRollingAmt, string pRecType, string pLineGrp, string pRtnCur, string pLocationGrp, string pChipType) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                if (pFromDate != null || pToDate != null) {
                    pYearMth = String.Empty;
                }
                int _backup = _spDbCtx.CommandTimeout;
                try {
                    _spDbCtx.CommandTimeout = 600;
                    List<GetRollEnqResult> _rslt = null;

                    _rslt = _spDbCtx.GetRollEnq(pAgentCodeIn, pCompStr, "", pFromDate, pToDate, pYearMth, pRollingAmt, pLineGrp, pRtnCur, pLocationGrp, null, null, null, null, pChipType, "N", "N", "", "", "", "", "", "", "")
                        .Where(w => pRecType == "" || w.wRecType == pRecType).ToList();

                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }

        public List<GetRptAgWLByGreatThanAmtResult> GetAgWLByGreatThanAmt(int pCompNo, string bCageCodeIn, string pFAgentCode, string pTAgentCode, DateTime? pFDate, DateTime? pTDate, decimal? pAmt, string pSearchType, string pShift, string pLineGrp) {
            try {
                List<GetRptAgWLByGreatThanAmtResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetRptAgWLByGreatThanAmt(pCompNo, bCageCodeIn, pFAgentCode, pTAgentCode, pFDate, pTDate, pAmt, pSearchType, pShift, pLineGrp).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMthEndExpense2Result> GetRptMthEndExpense2(string pLocationGrp, string pAgentCodeIn, string pYear, string pMonth, string pTryRunMode) {
            try {
                List<GetRptMthEndExpense2Result> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetRptMthEndExpense2(pLocationGrp, pAgentCodeIn, pYear, pMonth, pTryRunMode).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMthEndExpenseResult> GetRptMthEndExpense(string pLocationGrp, string pAgentCodeIn, string pYear, string pMonth, string pTryRunMode) {
            try {
                List<GetRptMthEndExpenseResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetRptMthEndExpense(pLocationGrp, pAgentCodeIn, pYear, pMonth, pTryRunMode).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptMthEndExpenseDtlResult> GetRptMthEndExpenseDtl(string pLocationGrp, string pAgentCodeIn, string pYear, string pMonth) {
            try {
                List<GetRptMthEndExpenseDtlResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetRptMthEndExpenseDtl(pLocationGrp, pAgentCodeIn, pYear, pMonth).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMthEndExpenseDtl_ReportResult> GetMthEndExpenseDtl_Report(string pLocationGrp, string pAgentCodeIn, string pYear, string pMonth) {
            try {
                List<GetMthEndExpenseDtl_ReportResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetMthEndExpenseDtl_Report(pLocationGrp, pAgentCodeIn, pYear, pMonth).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMthEnd_V2Result> GetMthEndRptHeader_V2(int? pCompNo, string pCageCodeIn, string pYearMonth, string pAgentCodeIn, string pLineGrp, string pIsSHRMode, string pLocationGrp, string pTryRunMode) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                int _backup = _spDbCtx.CommandTimeout;
                try {
                    List<GetRptMthEnd_V2Result> _rslt = null;
                    _spDbCtx.CommandTimeout = 600;
                    _rslt = _spDbCtx.GetRptMthEnd_V2(pCompNo, pCageCodeIn, pYearMonth, pAgentCodeIn, pLineGrp, "H", pIsSHRMode, pLocationGrp, pTryRunMode).ToList();

                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }

        public List<GetRptMthEnd_V2Result> GetMthEndRptDetail_V2(int? pCompNo, string pCageCodeIn, string pYearMonth, string pAgentCodeIn, string pLineGrp, string pIsSHRMode, string pLocationGrp, string pTryRunMode) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                int _backup = _spDbCtx.CommandTimeout;
                try {
                    List<GetRptMthEnd_V2Result> _rslt = null;
                    _spDbCtx.CommandTimeout = 600;
                    _rslt = _spDbCtx.GetRptMthEnd_V2(pCompNo, pCageCodeIn, pYearMonth, pAgentCodeIn, pLineGrp, "D", pIsSHRMode, pLocationGrp, pTryRunMode).ToList();

                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }

        public List<GetSettleTranDtlFxRateResult> GetSettleTranDtlFxRate(string pAgentCodeIn, string pLocationGrp, string pSettleTranNo, string pTryRunMode = "N") {
            try {
                List<GetSettleTranDtlFxRateResult> _rslt = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _spDbCtx.GetSettleTranDtlFxRate(pAgentCodeIn, pLocationGrp, pSettleTranNo).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetChipCompNoResult> GetChipCompNo(int? pCompNo) {
            try {
                List<GetChipCompNoResult> _rslt = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _dc.GetChipCompNo(pCompNo).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCounterChipCompNoResult> GetCounterChipCompNo(int? pCompNo, string pShowtype) {
            try {
                List<GetCounterChipCompNoResult> _rslt = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rslt = _dc.GetCounterChipCompNo(pCompNo, pShowtype).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public string GetWrittenLangByAgentCodeIn(string pAgentCodeIn) {
            string _langCode = "HKG";
            if (!String.IsNullOrEmpty(pAgentCodeIn)) {
                _langCode = (GetAgentByCodeIn(pAgentCodeIn).FirstOrDefault()).wWrittenLang;
                // in case more than 1 writtenLang found, use the 1st
                if (!String.IsNullOrEmpty(_langCode)) {
                    if (_langCode.IndexOfAny(new char[] { ',' }) != -1) {
                        string[] tmpLangLst = _langCode.Split(new char[] { ',' });
                        _langCode = tmpLangLst[0];
                    }
                } else
                    _langCode = "HKG";
            }
            return _langCode;
        }

        public List<GetRptCompWinLossTranResult> GetRptCompWinLossTran(string pLocation, int pCompNo, string pCageCodeIn, string pYearMth, string pCurrCode) {
            try {
                List<GetRptCompWinLossTranResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptCompWinLossTran(pCompNo, pCageCodeIn, pLocation, pYearMth, pCurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCompWinLossRollingTranResult> GetRptCompWinLossRollingTran(string pLocation, int pCompNo, string pCageCodeIn, string pYearMth, string pCurrCode) {
            try {
                List<GetRptCompWinLossRollingTranResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(SUNERPconnectionString_rpt)) {
                    _return = _spDbCtx.GetRptCompWinLossRollingTran(pCompNo, pCageCodeIn, pLocation, pYearMth, pCurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCompWinLossTran_RollingResult> GetRptCompWinLossTran_Rolling(string pLocation, int pCompNo, string pYearMth, string pCurrCode) {
            try {
                List<GetRptCompWinLossTran_RollingResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptCompWinLossTran_Rolling(pCompNo, pLocation, pYearMth, pCurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptPlaceDtlChangeResult> GetRptPlaceDtlChange(string pLocation, string pLocationGrp, int pCompNo, DateTime? pFromDate, DateTime? pToDate, string pAgentCodeIn, string pUsrID, string pUsrCName, char pStatus, string pCageCodeIn, string pLineGrp, string pPlayType, string pChipType) {
            try {
                List<GetRptPlaceDtlChangeResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(SUNERPconnectionString_rpt)) {
                    _return = _spDbCtx.GetRptPlaceDtlChange(pLocation, pLocationGrp, pCompNo, pFromDate, pToDate, pAgentCodeIn, pUsrID, pUsrCName, pStatus, pCageCodeIn, pLineGrp, pPlayType, pChipType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<DataContext.SUNERP.ReportContext.GetRptPitFollowerResult> GetRptPitFollower(int pCompNo, string pCageCodeIn, DateTime? pFromDate, DateTime? pToDate) {
            try {
                List<DataContext.SUNERP.ReportContext.GetRptPitFollowerResult> _return = null;
                using (DataContext.SUNERP.ReportContext.ReportDataContext _spDbSUNERPCtx = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _return = _spDbSUNERPCtx.GetRptPitFollower(pCompNo, pCageCodeIn, pFromDate, pToDate).ToList();

                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<DataContext.SUNERP.ReportContext.GetRptPitContactResult> GetRptPitContact(int pCompNo, string pCageCodeIn, DateTime? pFromDate, DateTime? pToDate) {
            try {
                List<DataContext.SUNERP.ReportContext.GetRptPitContactResult> _return = null;
                using (DataContext.SUNERP.ReportContext.ReportDataContext _spDbSUNERPCtx = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _return = _spDbSUNERPCtx.GetRptPitContact(pCompNo, pCageCodeIn, pFromDate, pToDate).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        //GetRptCusWinLossResult
        public List<DataContext.SUNERP.ReportContext.GetRptCustWinLossResult> GetWinLoss(string pLocation, string pLocationGrp, int pCompNo, string pCageCodeIn, string pAgentCode, DateTime? pFDate, DateTime? pTDate, decimal? pAmt, string pLineGrp, string pIncludeOthLineGrp, string pIncludeInactiveAccount = "Y", string pWithHiddenPlay = "N") {
            try {
                List<DataContext.SUNERP.ReportContext.GetRptCustWinLossResult> _return = null;
                using (DataContext.SUNERP.ReportContext.ReportDataContext _spDbSUNERPCtx = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _return = _spDbSUNERPCtx.GetRptCustWinLoss(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pAgentCode, pFDate, pTDate, pAmt, pLineGrp, pIncludeOthLineGrp, pIncludeInactiveAccount, pWithHiddenPlay).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        //
        public List<DataContext.SUNERP.ReportContext.GetRptPitTranRequestApiResult> GetRptPitTranRequestApi(DateTime? pFromDate, DateTime? pToDate, string pTranType, int pCompNo, string pCageCodeIn, string pAgentCodeIn) {
            try {
                List<DataContext.SUNERP.ReportContext.GetRptPitTranRequestApiResult> _return = null;
                using (DataContext.SUNERP.ReportContext.ReportDataContext _spDbSUNERPCtx = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _return = _spDbSUNERPCtx.GetRptPitTranRequestApi(pFromDate, pToDate, pTranType, pCompNo, pCageCodeIn, pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptSunPosExpTranResult> GetRptSunPosExpTran(int pCompNo, string pCurrCode, string pAgentCodeIn, string pYearMth, string pLineGrp) {
            try {
                List<GetRptSunPosExpTranResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptSunPosExpTran(pCompNo, pCurrCode, pAgentCodeIn, pYearMth, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
    }
}
