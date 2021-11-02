using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.ComponentModel;
using System.Data;
using System.Linq;
using System.Xml.Linq;
using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.Helpers;
using RollsMary.Data.RequestModels.Report;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;

namespace RollsMary.Data.Infos {

    public partial class ReportInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMaryConnectionString;
        private string connectionString_rpt = RollsMary.Data.Properties.Settings.Default.RollsMaryRptConnectionString;
        private string SUNERPconnectionString = RollsMary.Data.Properties.Settings.Default.SUNERPConnectionString;
        private string SUNERPconnectionString_rpt = RollsMary.Data.Properties.Settings.Default.SUNERPRptConnectionString;
        private string SUNERP_WarehouseConnectionString = RollsMary.Data.Properties.Settings.Default.SUNERP_WarehouseConnectionString;

        private NameValueCollection __valCollect;
        private string __reportName;
        private byte[] __streamArr = new byte[0];

        public ReportInfo() {
            InitSysInfo.Instance.Init();
        }
        public List<spqGetMthEndInfo_SHRResult> GetMthEndInfo_SHR(int? pCompNo, string pYearMonth, string pAgentCodeIn, string pLineGrp,
                                                string pTranType, string pIsSummary, string pCreateRec, string pLocationGrp, string pTryRunMode, Int64 pUpdBy) {
            try {
                List<spqGetMthEndInfo_SHRResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.spqGetMthEndInfo_SHR(pCompNo, pYearMonth, pAgentCodeIn, pLineGrp, pTranType, pIsSummary, pCreateRec, pLocationGrp, pTryRunMode, pUpdBy).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMthEndInfo_ReportResult> GetMthEndInfo_Report(string pYearMonth, string pAgentCodeIn, string pLineGrp, string pTryRunMode, string pLocationGrp) {
            try {
                List<GetMthEndInfo_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetMthEndInfo_Report(pYearMonth, pAgentCodeIn, pLineGrp, pTryRunMode, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentFollowByIsCommResult> GetAgentFollowByIsComm(string pYearMth, long pTeamRID, string pStatus, string pIsComm, string pDeptCode) {
            List<GetAgentFollowByIsCommResult> _rtn = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {

                    _rtn = _dc.GetAgentFollowByIsComm(pYearMth, pTeamRID, pStatus, pIsComm, pDeptCode).ToList();
                }

                return _rtn;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        // public
        public List<GetSettleItemSetResult> GetSettleItemSet(int pCompNo, string pCageCodeIn, string pYearMth, string pRollTypeCode, string pType, string pStatus, string pAgentCodeIn, string pAgentSrcMode,
                                                                string pAgentCName, string pAgentEName, string pTel, string pLang, DateTime? pOpenFrDate, DateTime? pOpenToDate, decimal? pCommRate,
                                                                decimal? pDrinkRate, string pRollingOnly, string pUserLineGrp) {
            try {
                List<GetSettleItemSetResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleItemSet(pCompNo, pCageCodeIn, pYearMth, pRollTypeCode, null, null, null, pType, pStatus, pAgentCodeIn, pAgentSrcMode, pAgentCName, pAgentEName, pTel, pLang, pOpenFrDate,
                                                          pOpenToDate, pCommRate, pDrinkRate, pRollingOnly, pUserLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleItemSetV2Result> GetSettleItemSetV2(int pCompNo, string pCageCodeIn, string pYearMth, string pRollTypeCode, string pType, string pStatus, string pAgentCodeIn, string pAgentSrcMode,
                                                                string pAgentCName, string pAgentEName, string pTel, string pLang, DateTime? pOpenFrDate, DateTime? pOpenToDate, decimal? pCommRate,
                                                                decimal? pDrinkRate, string pRollingOnly, string pUserLineGrp) {
            try {
                List<GetSettleItemSetV2Result> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleItemSetV2(pCompNo, pCageCodeIn, pYearMth, pRollTypeCode, null, pType, pStatus, pAgentCodeIn, pAgentSrcMode, pAgentCName, pAgentEName, pTel, pLang, pOpenFrDate,
                                                          pOpenToDate, pCommRate, pDrinkRate, pRollingOnly, pUserLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //public List<spqGetRptOperateWinLossCompResult> GetRptOperateWinLossComp(string pType, long? pOperateCompRID, string pAgentCodeIn, DateTime? pFromDate, DateTime? pToDate, string pShowType, ref string pMsg) {
        //    try {
        //        List<spqGetRptOperateWinLossCompResult> _return = null;
        //        using (spRollexDataContext _spDbCtx = new spRollexDataContext()) {
        //            _return =
        //                _spDbCtx.spqGetRptOperateWinLossComp(pType, pOperateCompRID, pAgentCodeIn, pFromDate, pToDate, pShowType, ref pMsg).ToList();
        //        }
        //        return _return;
        //    }
        //    catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<spqGetRptOperateWinLossCustResult> GetRptOperateWinLossCust(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss, string pShowType, int pIntroduceMode, long? pOperateCompRID, ref string pMsg) {
        //    try {
        //        List<spqGetRptOperateWinLossCustResult> _return = null;
        //        using (spRollexDataContext _spDbCtx = new spRollexDataContext()) {
        //            _return = _spDbCtx.spqGetRptOperateWinLossCust(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceMode, pOperateCompRID, ref pMsg).ToList();
        //        }
        //        return _return;
        //    }
        //    catch (Exception _ex) {
        //        pMsg = _ex.Message;
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public List<GetRptOperateCapitalByMonthlyResult> GetRptOperateCapitalByMonthly(string pAgentCodeIn, string pYearMth, DateTime? pFDate, DateTime? pTDate, string pIsSummary, int pIntrolduceMode, long pOperatecompRID) {
            try {
                List<GetRptOperateCapitalByMonthlyResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptOperateCapitalByMonthly(pAgentCodeIn, pYearMth, pFDate, pTDate, pIsSummary, pIntrolduceMode, pOperatecompRID).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                //pMsg = _ex.Message;
                throw new Exception(_ex.Message);
            }
        }

        public DataTable GetRptOperateCapitalByMonthlyTable(string pAgentCodeIn, string pYearMth, DateTime? pFDate, DateTime? pTDate, string pIsSummary, int pIntrolduceMode, long pOperatecompRID) {
            DataTable _capitalTable = new DataTable();
            if (IsOperateNewDbFlow()) {
                WS_OPDB.OperateDbSoapClient _opDbs = new WS_OPDB.OperateDbSoapClient();
                List<WS_OPDB.GetRptOperateCapitalByMonthlyResult> _OperateCapitalTranLst = _opDbs.GetRptOperateCapitalByMonthly(pAgentCodeIn, pYearMth, pFDate, pTDate, pIsSummary, pIntrolduceMode, pOperatecompRID).ToList();
                if (_OperateCapitalTranLst != null && _OperateCapitalTranLst.Count > 0) {
                    List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                    //mLookUp
                    _keyList = (from o in _OperateCapitalTranLst
                                group o by o.wGameSite into g
                                select new OpTableCodeKeyModel() { wTableName = "mLookUp", wKey = g.Key }).ToList();

                    //mAgent
                    _keyList.AddRange(
                         (from o in _OperateCapitalTranLst
                          group o by o.wIntroducerCodeIn into g
                          select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                        );

                    //mAgent
                    _keyList.AddRange(
                         (from o in _OperateCapitalTranLst
                          group o by o.wAgentCodeIn into g
                          select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                        );

                    ////mCustomer       20170526 Task #32100 營運客人可以都儲存到Rollsmary_operate db
                    //_keyList.AddRange(
                    //     (from o in _OperateCapitalTranLst
                    //      group o by o.wCustomerRid into g
                    //      select new OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = g.Key.ToString() }).ToList()
                    //    );

                    //mCurrency
                    _keyList.AddRange(
                         (from o in _OperateCapitalTranLst
                          group o by o.wCapitalCurrCode into g
                          select new OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key }).ToList()
                        );

                    string _msg = string.Empty;
                    List<OP_GetValue_RptOpeCapitalByMonthlyResult> _valueList = OP_GetValue_RptOpeCapitalByMonthly(_keyList, ref _msg).ToList();

                    if (_msg == "OK") {
                        //mLookUp
                        _OperateCapitalTranLst.ToList().ForEach(o => o.wGameSiteName = _valueList.Where(s => s.wKey == o.wGameSite && s.wTableName == "mLookUp").Select(c => c.wValueFirst).FirstOrDefault());
                        //mAgent
                        _OperateCapitalTranLst.ToList().ForEach(o => o.wIntroducerCName = _valueList.Where(s => s.wKey == o.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                        //mAgent
                        _OperateCapitalTranLst.ToList().ForEach(o => o.wIntroducerCode_Display = _valueList.Where(s => s.wKey == o.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                        ////mAgent
                        _OperateCapitalTranLst.ToList().ForEach(o => o.wIntroducerCode = _valueList.Where(s => s.wKey == o.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());
                        ////mAgent
                        _OperateCapitalTranLst.ToList().ForEach(o => o.wIntroducerCode_Old = _valueList.Where(s => s.wKey == o.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFouth).FirstOrDefault());
                        //mAgent
                        if (_OperateCapitalTranLst.Where(s => s.wAgentCodeIn == null).Count() > 0)
                            _OperateCapitalTranLst.Where(s => s.wAgentCodeIn == null).ToList().ForEach(o => o.wAgentCName = o.wExternalAgentCodeName);
                        //mAgent
                        if (_OperateCapitalTranLst.Where(s => s.wAgentCodeIn != null).Count() > 0)
                            _OperateCapitalTranLst.Where(s => s.wAgentCodeIn != null).ToList().ForEach(o => o.wAgentCName = _valueList.Where(v => v.wKey == o.wAgentCodeIn.ToString() && v.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                        //mAgent
                        _OperateCapitalTranLst.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                        ////mCustomer   20170526 Task #32100 營運客人可以都儲存到Rollsmary_operate db
                        //_OperateCapitalTranLst.ToList().ForEach(o => o.wCustCName = _valueList.Where(s => s.wKey == o.wCustomerRid.ToString() && s.wTableName == "mCustomer").Select(c => c.wValueFirst).FirstOrDefault());
                        //mCurrency
                        _OperateCapitalTranLst.ToList().ForEach(o => o.wCapitalCurrCName = _valueList.Where(s => s.wKey == o.wCapitalCurrCode && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                    }
                    _capitalTable = ConvertTo<WS_OPDB.GetRptOperateCapitalByMonthlyResult>(_OperateCapitalTranLst);
                }
            } else {
                List<GetRptOperateCapitalByMonthlyResult> _OperateCapitalTranLst = GetRptOperateCapitalByMonthly(pAgentCodeIn, pYearMth, pFDate, pTDate, pIsSummary, pIntrolduceMode, pOperatecompRID).ToList();
                if (_OperateCapitalTranLst != null && _OperateCapitalTranLst.Count > 0) {
                    _capitalTable = ConvertTo<GetRptOperateCapitalByMonthlyResult>(_OperateCapitalTranLst);
                }
            }
            return _capitalTable;

        }

        public List<OP_GetValue_RptOpeCapitalByMonthlyResult> OP_GetValue_RptOpeCapitalByMonthly(List<OpTableCodeKeyModel> _tableKeyList, ref string pMsg) {
            List<OP_GetValue_RptOpeCapitalByMonthlyResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(_tableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_RptOpeCapitalByMonthly(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        public List<OP_GetSettlePeriodByYearMthResult> OP_GetSettlePeriodByYearMth(string pYearMth, ref string pMsg) {
            List<OP_GetSettlePeriodByYearMthResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.OP_GetSettlePeriodByYearMth(pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        #region "Rpt Report"

        public List<GetRptBPlayConfirmSheetResult> GetRptBPlayConfirmSheet(String pRefNo) {
            try {
                List<GetRptBPlayConfirmSheetResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptBPlayConfirmSheet(pRefNo).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptBPlayWinLossCustResult> GetRptBPlayWinLossCust(int? pCompNo, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss,
                                                            string pShowType, int? pIntroduceMode, long? pBPlayCompRID, string pShowCustWinLoss, string pIsCompSummary, string pRollTranYearMth, string pLineGrp, string pShowEasyBetBOnly, string pShowSCMv3BOnly, string pIncludeInactiveAccount = "Y", string pShowIsSecretPlayOnly = "N") {
            try {
                List<GetRptBPlayWinLossCustResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptBPlayWinLossCust(pCompNo, pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceMode, pBPlayCompRID, pShowCustWinLoss, pIsCompSummary, pRollTranYearMth, pLineGrp, pShowEasyBetBOnly, pShowSCMv3BOnly, pIncludeInactiveAccount, pShowIsSecretPlayOnly).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptChipTran2Result
        public List<GetRptChipTran2Result> GetRptChipTran2(string pType, int pCompNo, string pFAgentCode, string pTAgentCode, DateTime? pFDate, DateTime? pTDate, string pIBType, string pLineGrp, string pIsInternal, string pLocation, string pLocationGrp) {
            try {
                List<GetRptChipTran2Result> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptChipTran2(pType, pCompNo, pFAgentCode, pTAgentCode, pFDate, pTDate, pIBType, pLineGrp, pIsInternal, pLocation, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptChipTranResult
        public List<GetRptChipTranResult> GetRptChipTran(string pLineGrp, int pCompNo, string pAgentCodeIn, string pType, DateTime? pFDate, DateTime? pTDate) {
            try {
                List<GetRptChipTranResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptChipTran(pLineGrp, pCompNo, pAgentCodeIn, pType, pFDate, pTDate).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptChipTranSumResult
        public List<GetRptChipTranSumResult> GetRptChipTranSum(int pCompNo, string pCageCodeIn, string pAgentCodeIn, DateTime? pTDate, string pIBType, string pLineGrp, string pDayIssueInterest,
                                string pIsInternal, string pSubAgentChecked, string pHaveInterestAcctOnly, int? pCustomerRid, string pLocation, string pLocationGrp, char? pIsShowComp_F, string pIncludeInactiveAccount = "Y", string pShowPJHold = "N", string pShowStoreHoldM = "N") {
            try {
                List<GetRptChipTranSumResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptChipTranSum(pCompNo, pCageCodeIn, pAgentCodeIn, pTDate, pIBType, pLineGrp, pDayIssueInterest, pIsInternal, pSubAgentChecked, pHaveInterestAcctOnly, pCustomerRid, pLocation, pLocationGrp, pIsShowComp_F, pIncludeInactiveAccount, pShowPJHold, pShowStoreHoldM).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptCounterBalAuditResult
        public List<GetRptCounterBalAuditResult> GetRptCounterBalAudit(string pLineGrp, DateTime? pDate, string pType) {
            try {
                List<GetRptCounterBalAuditResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptCounterBalAudit(pLineGrp, pDate, pType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //spqGetRptCounterBalResult
        public List<GetRptCounterBalResult> GetRptCounterBal(string pCompanies, string pCageCodeIn, DateTime pDate, string pLineGrp, string pIsAllLine, string pIsViewAll) {
            try {
                List<GetRptCounterBalResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptCounterBal(pCompanies, pCageCodeIn, pDate, pLineGrp, pIsAllLine, pIsViewAll).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptFBPlayConfirmSheetResult
        public List<GetRptFBPlayConfirmSheetResult> GetRptFBPlayConfirmSheet(String pRefNo) {
            try {
                List<GetRptFBPlayConfirmSheetResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptFBPlayConfirmSheet(pRefNo).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptForeignWinLossCompResult
        public List<GetRptForeignWinLossCompResult> GetRptForeignWinLossComp(string pType, long pForeignCompRID, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowType) {
            try {
                List<GetRptForeignWinLossCompResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptForeignWinLossComp(pType, pForeignCompRID, pAgentCodeIn, pFDate, pTDate, pShowType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptForeignWinLossCustResult
        public List<GetRptForeignWinLossCustResult> GetRptForeignWinLossCust(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss,
                                                             string pShowType, int? pIntroduceMode, long? pForeignCompRID, string pShowCustWinLoss, string pLineGrp) {
            try {
                List<GetRptForeignWinLossCustResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptForeignWinLossCust(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceMode, pForeignCompRID, pShowCustWinLoss, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetCustWinLossTranList
        public List<DataContext.SUNERP.ReportContext.GetCustWinLossTranListResult> GetCustWinLossTranList(string pAgentCodeIn, string pLineGrp, DateTime? pStartDate, DateTime? pEndDate, string pPlayType, string pChipType, string pLocation, int pCompNo, string pCurrCode, DateTime? pStartDT, DateTime? pEndDT, string pSort, int pPageSize, int pPageNum, ref string pMsg) {
            List<DataContext.SUNERP.ReportContext.GetCustWinLossTranListResult> _rtnList = new List<DataContext.SUNERP.ReportContext.GetCustWinLossTranListResult>();

            try {

                using (DataContext.SUNERP.ReportContext.ReportDataContext _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString)) {
                    _rtnList = _dc.GetCustWinLossTranList(pAgentCodeIn, pLineGrp, pStartDate, pEndDate, pPlayType, pChipType, "", pLocation, pCompNo, pCurrCode, pStartDT, pEndDT, pSort, pPageSize, pPageNum, ref pMsg).ToList();
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }

            return _rtnList;
        }


        //GetRptHotelRoomReservedResult
        public List<GetRptHotelRoomReservedResult> GetRptHotelRoomReserved(int pCompNo, DateTime pBookingDate) {
            try {
                List<GetRptHotelRoomReservedResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptHotelRoomReserved(pCompNo, pBookingDate).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptIOUTranResult
        public List<GetRptIOUTranResult> GetRptIOUTran(string pType, int pCompNo, string pCompanies, string pFAgentCode, string pTAgentCode, DateTime? pFDate, DateTime? pTDate, string pIOUType, string pLineGrp) {
            try {
                List<GetRptIOUTranResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptIOUTran(pType, pCompNo, pCompanies, pFAgentCode, pTAgentCode, pFDate, pTDate, pIOUType, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptJ11J12Result
        public List<GetRptJ11J12Result> GetRptJ11J12(string pDatePeroid, int pCompNo, string pLineGrp, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptJ11J12Result> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptJ11J12(pDatePeroid, pCompNo, pLineGrp, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptJ11J12V2Result
        public List<GetRptJ11J12V2Result> GetRptJ11J12V2(string pDatePeroid, int pCompNo, string pLineGrp, string pIncludeInactiveAccount = "Y", string pOnlyGreaterThanMaxComm = "N") {
            try {
                List<GetRptJ11J12V2Result> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptJ11J12V2(pDatePeroid, pCompNo, pLineGrp, pIncludeInactiveAccount, pOnlyGreaterThanMaxComm).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptMonthlyInterestResult
        public List<GetRptMonthlyInterestResult> GetRptMonthlyInterest(int pCompNo, string pCageCodeIn, string pAgentCodeIn, string pLineGrp, DateTime? pFIntDate, DateTime? pTIntDate, DateTime? pFUpdtDate, DateTime? pTUpdtDate, string pLocation, string pLocationGrp, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptMonthlyInterestResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMonthlyInterest(pCompNo, pCageCodeIn, pAgentCodeIn, pLineGrp, pFIntDate, pTIntDate, pFUpdtDate, pTUpdtDate, pLocation, pLocationGrp, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptOperateExternalResult
        public List<GetRptOperateExternalResult> GetRptOperateExternalList(DateTime? pFromDate, DateTime? pToDate, string pLineGrp) {
            try {
                List<GetRptOperateExternalResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptOperateExternal(pLineGrp, pFromDate, pToDate).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptOperateExternal_V2Result
        public List<GetRptOperateExternal_V2Result> GetRptOperateExternalV2List(DateTime? pFromDate, DateTime? pToDate, string pLineGrp) {
            try {
                List<GetRptOperateExternal_V2Result> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptOperateExternal_V2(pLineGrp, pFromDate, pToDate).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptOperateWinLossCompResult
        public List<GetRptOperateWinLossCompResult> GetRptOperateWinLossComp(string pType, long pOperateCompRID, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowType) {
            try {
                List<GetRptOperateWinLossCompResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptOperateWinLossComp(pType, pOperateCompRID, pAgentCodeIn, pFDate, pTDate, pShowType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptOperateWinLossCompResult> GetRptOperateWinLossCompTable(string pCurrCodeType, string pType, long pOperateCompRID, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowType) {
            List<GetRptOperateWinLossCompResult> _winLossCompLst = new List<GetRptOperateWinLossCompResult>();
            if (IsOperateNewDbFlow()) {
                WS_OPDB.OperateDbSoapClient _opDbs = new WS_OPDB.OperateDbSoapClient();
                List<WS_OPDB.GetRptOperateWinLossCompResult> _lst = _opDbs.GetRptOperateWinLossComp(pType, pOperateCompRID, pAgentCodeIn, pFDate, pTDate, pShowType, pCurrCodeType).ToList();

                if (_lst != null && _lst.Count() > 0) {
                    List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                    //mLookUp
                    _keyList = (from o in _lst
                                group o by o.wGameSite into g
                                select new OpTableCodeKeyModel() { wTableName = "mLookUp", wKey = g.Key }).ToList();

                    //mAgent
                    _keyList.AddRange(
                         (from o in _lst
                          group o by o.wIntroducerCodeIn into g
                          select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                        );

                    //mAgent
                    _keyList.AddRange(
                         (from o in _lst
                          group o by o.wAgentCodeIn into g
                          select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                        );

                    ////mCustomer  20170526  Task #32100 營運客人可以都儲存到Rollsmary_operate db
                    //_keyList.AddRange(
                    //     (from o in _lst
                    //      group o by o.wCustomerRid into g
                    //      select new OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = g.Key.ToString() }).ToList()
                    //    );

                    //mCurrency
                    _keyList.AddRange(
                         (from o in _lst
                          group o by o.wCapitalCurrCode into g
                          select new OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key }).ToList()
                        );
                    //mCurrency
                    _keyList.AddRange(
                         (from o in _lst
                          group o by o.wSettleCurrCode into g
                          select new OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key }).ToList()
                        );


                    //_valueRt.pOpTableKeyList = _keyList.ToArray();
                    string _msg = string.Empty;
                    List<OP_GetValue_RptOpeWinLossCompResult> _valueList = OP_GetValue_RptOpeWinLossComp(_keyList, ref _msg).ToList();

                    if (_msg == "OK") {
                        //mLookUp
                        _lst.ToList().ForEach(o => o.wGameSiteName = _valueList.Where(s => s.wKey == o.wGameSite && s.wTableName == "mLookUp").Select(c => c.wValueFirst).FirstOrDefault());
                        //mAgent
                        _lst.ToList().ForEach(o => o.wIntroducerCName = _valueList.Where(s => s.wKey == o.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                        //mAgent
                        _lst.ToList().ForEach(o => o.wIntroducerCode_Display = _valueList.Where(s => s.wKey == o.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                        //mAgent
                        if (_lst.Where(s => s.wAgentCodeIn == null).Count() > 0)
                            _lst.Where(s => s.wAgentCodeIn == null).ToList().ForEach(o => o.wAgentCName = o.wExternalAgentCodeName);
                        //mAgent
                        if (_lst.Where(s => s.wAgentCodeIn != null).Count() > 0)
                            _lst.Where(s => s.wAgentCodeIn != null).ToList().ForEach(o => o.wAgentCName = _valueList.Where(v => v.wKey == o.wAgentCodeIn.ToString() && v.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                        //mAgent
                        _lst.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                        ////mCustomer  20170526  Task #32100 營運客人可以都儲存到Rollsmary_operate db
                        //_lst.ToList().ForEach(o => o.wCustCName = _valueList.Where(s => s.wKey == o.wCustomerRid.ToString() && s.wTableName == "mCustomer").Select(c => c.wValueFirst).FirstOrDefault());
                        //mCurrency
                        _lst.ToList().ForEach(o => o.wCapitalCurrCName = _valueList.Where(s => s.wKey == o.wCapitalCurrCode && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                        //mCurrency
                        _lst.ToList().ForEach(o => o.wSettleCurrCName = _valueList.Where(s => s.wKey == o.wSettleCurrCode && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());

                    }
                    _winLossCompLst = _lst.Select(s => s.CastWithPropertyNames<GetRptOperateWinLossCompResult>()).ToList();

                }

            } else {
                _winLossCompLst = GetRptOperateWinLossComp(pType, pOperateCompRID, pAgentCodeIn, pFDate, pTDate, pShowType).ToList();

            }

            return _winLossCompLst;
        }

        public List<OP_GetValue_RptOpeWinLossCompResult> OP_GetValue_RptOpeWinLossComp(List<OpTableCodeKeyModel> TableKeyList, ref string pMsg) {
            List<OP_GetValue_RptOpeWinLossCompResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(TableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_RptOpeWinLossComp(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //GetRptOperateWinLossCustResult
        public List<GetRptOperateWinLossCustResult> GetRptOperateWinLossCust(string pCurrCodeType, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss,
                                                      string pShowType, int? pIntroduceMode, long? pOperateCompRID, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptOperateWinLossCustResult> _return = null;
                if (IsOperateNewDbFlow()) {
                    WS_OPDB.OperateDbSoapClient _opDbs = new WS_OPDB.OperateDbSoapClient();
                    List<WS_OPDB.GetRptOperateWinLossCustResult> _lst = _opDbs.GetRptOperateWinLossCust(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pCurrCodeType, pIntroduceMode, pOperateCompRID).ToList();
                    if (_lst != null && _lst.Count() > 0) {

                        #region 訪問本地RollsMary
                        List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                        //mLookUp
                        _keyList = (from o in _lst
                                    group o by o.wGameSite into g
                                    select new OpTableCodeKeyModel() { wTableName = "mLookUp", wKey = g.Key }).ToList();

                        //mAgent
                        _keyList.AddRange(
                             (from o in _lst
                              group o by o.wIntroducerCodeIn into g
                              select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                            );

                        //mAgent
                        _keyList.AddRange(
                             (from o in _lst
                              group o by o.wAgentCodeIn into g
                              select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                            );

                        ////mCustomer   20170526  Task #32100 營運客人可以都儲存到Rollsmary_operate db
                        //_keyList.AddRange(
                        //     (from o in _lst
                        //      group o by o.wCustomerRid into g
                        //      select new OpTableCodeKeyModel() { wTableName = "mCustomer", wKey = g.Key.ToString() }).ToList()
                        //    );

                        //mCurrency
                        _keyList.AddRange(
                             (from o in _lst
                              group o by o.wCapitalCurrCode into g
                              select new OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key }).ToList()
                            );
                        //mCurrency
                        _keyList.AddRange(
                          (from o in _lst
                           group o by o.wSettleCurrCode into g
                           select new OpTableCodeKeyModel() { wTableName = "mCurrency", wKey = g.Key }).ToList()
                         );


                        string _msg = string.Empty;
                        List<OP_GetValue_RptOpeWinLossCustResult> _valueList = OP_GetValue_RptOpeWinLossCust(_keyList, ref _msg).ToList();
                        if (_msg == "OK") {
                            //mLookUp
                            _lst.ToList().ForEach(o => o.wGameSiteName = _valueList.Where(s => s.wKey == o.wGameSite && s.wTableName == "mLookUp").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _lst.ToList().ForEach(o => o.wIntroducerCName = _valueList.Where(s => s.wKey == o.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _lst.ToList().ForEach(o => o.wIntroducerCode_Display = _valueList.Where(s => s.wKey == o.wIntroducerCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                            //mAgent
                            if (_lst.Where(s => s.wAgentCodeIn == null).Count() > 0)
                                _lst.Where(s => s.wAgentCodeIn == null).ToList().ForEach(o => o.wAgentCName = o.wExternalAgentCodeName);
                            //mAgent
                            if (_lst.Where(s => s.wAgentCodeIn != null).Count() > 0)
                                _lst.Where(s => s.wAgentCodeIn != null).ToList().ForEach(o => o.wAgentCName = _valueList.Where(v => v.wKey == o.wAgentCodeIn.ToString() && v.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                            //mAgent
                            _lst.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                            ////mCustomer   20170526  Task #32100 營運客人可以都儲存到Rollsmary_operate db
                            //_lst.ToList().ForEach(o => o.wCustCName = _valueList.Where(s => s.wKey == o.wCustomerRid.ToString() && s.wTableName == "mCustomer").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCurrency
                            _lst.ToList().ForEach(o => o.wCapitalCurrCName = _valueList.Where(s => s.wKey == o.wCapitalCurrCode && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                            //mCurrency
                            _lst.ToList().ForEach(o => o.wSettleCurrCName = _valueList.Where(s => s.wKey == o.wSettleCurrCode && s.wTableName == "mCurrency").Select(c => c.wValueFirst).FirstOrDefault());
                        }
                        #endregion

                        _return = (from o in _lst
                                   select new GetRptOperateWinLossCustResult {
                                       wRptType = o.wRptType,
                                       wSort = o.wSort,
                                       wOperateTranRID = o.wOperateTranRID,
                                       wType = o.wType,
                                       wRefNo = o.wRefNo,
                                       wSeqNo = o.wSeqNo,
                                       wSectionNo = o.wSectionNo,
                                       wStartDate = o.wStartDate,
                                       wEndDate = o.wEndDate,
                                       wStartDateTime = o.wStartDateTime,
                                       wOperateCompRID = o.wOperateCompRID,
                                       wCompCName = o.wCompCName,
                                       wIntroducerCodeIn = o.wIntroducerCodeIn,
                                       wIntroducerCode_Display = o.wIntroducerCode_Display,
                                       wIntroducerCName = o.wIntroducerCName,
                                       wAgentCodeIn = o.wAgentCodeIn,
                                       wAgentCode_Display = o.wAgentCode_Display,
                                       wAgentCName = o.wAgentCName,
                                       wCustCName = o.wCustCName,
                                       wCapitalCurrCode = o.wCapitalCurrCode,
                                       wCapitalCurrCName = o.wCapitalCurrCName,
                                       wSettleCurrCode = o.wSettleCurrCode,
                                       wSettleCurrCName = o.wSettleCurrCName,
                                       wFxRate = o.wFxRate,
                                       wRatio = o.wRatio,
                                       wGameSite = o.wGameSite,
                                       wGameSiteName = o.wGameSiteName,
                                       wCapital = o.wCapital,
                                       wRolling = o.wRolling,
                                       wWinLoss = o.wWinLoss,
                                       wRealWinLossHKD = o.wRealWinLossHKD,
                                       wRealWinLossHKD_Comp = o.wRealWinLossHKD_Comp,
                                       wCommissionDiffHKD_Comp = o.wCommissionDiffHKD_Comp,
                                       wExchangeDiffHKD_Comp = o.wExchangeDiffHKD_Comp,
                                       wCommRate = o.wCommRate,
                                       wRemark = o.wRemark,
                                       wStatisticRemark = o.wStatisticRemark,
                                       wPlayType = o.wPlayType
                                   }).ToList();
                    }


                } else {
                    using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                        _return = _db.GetRptOperateWinLossCust(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceMode, pOperateCompRID, pIncludeInactiveAccount).ToList();
                    }
                }

                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<OP_GetValue_RptOpeWinLossCustResult> OP_GetValue_RptOpeWinLossCust(List<OpTableCodeKeyModel> _tableKeyList, ref string pMsg) {
            List<OP_GetValue_RptOpeWinLossCustResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(_tableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_RptOpeWinLossCust(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }
        //GetRptRoveResult
        public List<GetRptRoveResult> GetRptRove(DateTime pDate, int pCompNo, string pAgentCodeIn, long pCustomerRid) {
            try {
                List<GetRptRoveResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptRove(pDate, pCompNo, pAgentCodeIn, pCustomerRid).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptRoveTranDetailResult
        public List<DataContext.SUNERP.ReportContext.GetRptRoveTranDetailResult> GetRptRoveTranDetail(string pAgentCodeIn, int pCompNo, string pCageCodeIn, DateTime? pFDate, DateTime? pTDate) {
            List<DataContext.SUNERP.ReportContext.GetRptRoveTranDetailResult> _lst = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _lst = _dc.GetRptRoveTranDetail(pAgentCodeIn, pCompNo, pCageCodeIn, pFDate, pTDate).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptRoveTranDetail", e);
                throw new Exception(e.Message);
            }
        }

        //spqGetRptSettleInstantLstResult
        public List<GetRptSettleInstantLstResult> GetRptSettleInstantLst(int pCompNo, string pCompanies, string pAgentCodeIn, string pLineGrp,
            string pYrMth, DateTime? pShiftDate, string pShift, DateTime? pFDate, DateTime? pTDate, string pInstantCardCodeIn, string pSettleType, string pEliteMember, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptSettleInstantLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptSettleInstantLst(pCompNo, pCompanies, pAgentCodeIn, pLineGrp, pYrMth, pShiftDate, pShift, pFDate, pTDate, pInstantCardCodeIn, pSettleType,
                        pEliteMember, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptSMSTypeResult
        public List<GetRptSMSTypeResult> GetRptSMSType(string pTel, string pLineGrp, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptSMSTypeResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptSMSType(pTel, pLineGrp, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptSuggestTranStatisticsResult
        public List<GetRptSuggestTranStatisticsResult> GetRptSuggestTranStatistics(string pFromYear, string pFromMth, string pToYear, string pToMth, string pType, string pLineGrp) {
            try {
                List<GetRptSuggestTranStatisticsResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptSuggestTranStatistics(pFromYear, pFromMth, pToYear, pToMth, pType, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetSpecialMarkerLstResult
        public List<GetRptSpecialMarkerLstResult> GetSpecialMarkerList(string pAgentCodeIn, string pCompNo, string pCageCodeIn, string pRefNo, string pShowSubLevel, string pLineGrp, string pShowOverDueOnly,
                                           DateTime? pCutOffDate, string pShowLineGrp, string pIncludeOthLineGrp, string pType, string pLang, string pShowByCurrCode, string pIncludeNonSettle, string pIncludeInactiveAccount = "Y") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptSpecialMarkerLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptSpecialMarkerLst(pAgentCodeIn, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pRefNo, pShowOverDueOnly, pCutOffDate, pShowLineGrp, pIncludeOthLineGrp, pLineGrp, pType, pLang, pShowByCurrCode, pIncludeNonSettle, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetSpecialMarkerReportResult
        public List<GetRptSpecialMarkerResult> GetSpecialMarkerReport(string pAgentCodeIn, string pIOUType, string pTranType, string pShowSubLevel, string pCompNo, string pCageCodeIn, string pRefNo, DateTime? pDate,
                        string pShift, string pLineGrp, string pShowLevel, string pShowOverDueOnly, string pShowLineGrp, string pIncludeOthLineGrp, int? pOverDueDays, string pType,
                        DateTime? pFromDate, DateTime? pToDate, string pShowNonSettle, string pOperateRefNo, string pForeignTourNo, string pLang, string pIncludeNonSettle, string pIncludeInactiveAccount = "Y") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptSpecialMarkerResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptSpecialMarker(pAgentCodeIn, pIOUType, pTranType, pShowSubLevel, pShowOverDueOnly, _XMLCompNo, _XMLCageCodeIn, pRefNo, pDate, pShift, pShowLevel,
                                        pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, pLineGrp, pType, pFromDate, pToDate, pShowNonSettle, pOperateRefNo, pForeignTourNo, pLang, pIncludeNonSettle, pIncludeInactiveAccount).ToList();

                    if (IsOperateNewDbFlow() && _return != null && _return.Count > 0) {
                        WS_OPDB.OperateDbSoapClient _opdbS = new WS_OPDB.OperateDbSoapClient();
                        WS_OPDB.OpTableCodeKeyModel[] _keyModelList = (
                                    from o in _return
                                    group o by o.wOperateRefNo into g
                                    select new WS_OPDB.OpTableCodeKeyModel { wKey = g.Key }).ToArray();

                        List<WS_OPDB.OPDB_GetValue_GetRptSpecialMarkerResult> _getRptSpecialMarkerList = _opdbS.OPDB_GetValue_GetRptSpecialMarker(new WS_OPDB.OPDB_GetValue_ByTableCodeKeyListRt() { pOpTableKeyList = _keyModelList }).ToList();
                        if (_getRptSpecialMarkerList != null && _getRptSpecialMarkerList.Count() > 0) {
                            _return.ToList().ForEach(r => r.wStatus = _getRptSpecialMarkerList.Where(s => s.wRefNo == r.wOperateRefNo).Select(s => s.wStatus).FirstOrDefault().ToString());
                        }

                    }

                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetSpecialMarkerTranResult
        public List<GetRptSpecialMarkerTranResult> GetSpecialMarkerTran(string pAgentCodeIn, string pShowSubLevel, string pCompNo, string pCageCodeIn, DateTime? pFDate, DateTime? pTDate, string pIOUGroup,
                                                            string pRefNo, string pLineGrp, string pType, string pLang, string pIncludeNonSettle, string pIncludeInactiveAccount = "Y") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptSpecialMarkerTranResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptSpecialMarkerTran(pAgentCodeIn, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pFDate, pTDate, pIOUGroup, pRefNo, pLineGrp, pType, pLang, pIncludeNonSettle, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptBusinessRollingHeader


        public List<GetRptBusinessRollingHeaderResult> GetRptBusinessRollingHeader(string pAgentCodeIn, string pLocationGrp, string pCurrCode, string pCompanies,
                                                                             int pMthAddition, string pYearMth, int pVIP, int pGolden, int pNormal, int pHolder,
                                                                             int pRollingOperate, int pRollingForeign, string pMarketLevelType) {
            try {
                List<GetRptBusinessRollingHeaderResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptBusinessRollingHeader(pAgentCodeIn, pLocationGrp, pCurrCode, pCompanies, pMthAddition, pYearMth, pVIP, pGolden,
                                                            pNormal, pHolder, pRollingOperate, pRollingForeign, pMarketLevelType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptBusinessRollingSum
        public List<GetRptBusinessRollingSumResult> GetRptBusinessRollingSum(string pAgentCodeIn, string pLocationGrp, string pCurrCode, string pCompanies, string pCages,
                                                                             int pMthAddition, string pYearMth, int pVIP, int pGolden, int pNormal, int pHolder,
                                                                             int pRollingOperate, int pRollingForeign, string pMarketLevelType, string pRtnCur, string pAccountType, string pWithHiddenPlay) {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompanies.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCages.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptBusinessRollingSumResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    int _timeout = _db.CommandTimeout;

                    _db.CommandTimeout = 20 * 60;
                    _return = _db.GetRptBusinessRollingSum(pAgentCodeIn, pLocationGrp, pCurrCode, _XMLCompNo, _XMLCageCodeIn, pMthAddition, pYearMth, pVIP, pGolden,
                                                            pNormal, pHolder, pRollingOperate, pRollingForeign, pMarketLevelType, pRtnCur, pAccountType, pWithHiddenPlay).ToList();
                    _db.CommandTimeout = _timeout;
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptTopVIPRollTree
        public List<GetRptTopVIPRollTreeResult> GetTopVIPRollTree(int pCompNo, string pCageCodeIn, string pLineGrp, string pAgentCode, int pVIP, int pVVIP, int pHolder, int pGolden, int pNormal, string pWithHiddenPlay = "N") {
            try {
                List<GetRptTopVIPRollTreeResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptTopVIPRollTree(pCompNo, pCageCodeIn, pLineGrp, pAgentCode, pVIP, pVVIP, pHolder, pGolden, pNormal, pWithHiddenPlay).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptVIPInOutTimeResult
        public List<GetRptVIPInOutTimeResult> GetVIPInOutTime(DateTime? pFromDate, DateTime? pToDate, string pAgentCodeIn, int pCompNo) {
            try {
                List<GetRptVIPInOutTimeResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptVIPInOutTime(pFromDate, pToDate, pAgentCodeIn, pCompNo).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptVIPUsageResult
        public List<GetRptVIPUsageResult> GetVIPUsage(int pCompNo, DateTime? pFromDate, DateTime? pToDate, string pLineGrp) {
            try {
                List<GetRptVIPUsageResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptVIPUsage(pCompNo, pFromDate, pToDate, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptChipCapitalTranByTypeResult
        public List<GetRptChipCapitalTranByTypeResult> GetChipCapitalTranByType(String pAgentCodeIn, String pTranType, String pType, String pLineGrp, DateTime? pFromDate,
            DateTime? pToDate, Int32 pCompNo, string pCageCodeIn, String pAgentCName, String pCustCName, String pStatus, String pReportType, int pCustomerRid, String pLocation, String pLocationGrp, string pIsInternal, string pDepositor, string pIsInternalUse, string pIsSysTran, string pIncludeInactiveAccount = "Y", string pDept = "", string pShowPJHold = "N", string pShowStoreHoldM = "N") {
            try {
                List<GetRptChipCapitalTranByTypeResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptChipCapitalTranByType(pAgentCodeIn, pTranType, pType, pLineGrp, pFromDate, pToDate, pCompNo, pCageCodeIn, pAgentCName, pCustCName,
                        pStatus, pReportType, pCustomerRid, pLocation, pLocationGrp, pIsInternal, pDepositor, pIsInternalUse, pIsSysTran, pIncludeInactiveAccount, pDept, pShowPJHold, pShowStoreHoldM).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptChipCapitalTranByTypeNoInterest
        public List<GetRptChipCapitalTranByTypeNoInterestResult> GetRptChipCapitalTranByTypeNoInterest(String pAgentCodeIn, String pTranType, String pType, String pLineGrp, DateTime? pFromDate,
            DateTime? pToDate, Int32 pCompNo, string pCageCodeIn, String pAgentCName, String pCustCName, String pStatus, String pReportType, int pCustomerRid, String pLocation, String pLocationGrp, string pIsInternal, string pDepositor, string pIsInternalUse, string pIsSysTran, string pIncludeInactiveAccount = "Y", string pDept = "", string pShowPJHold = "N", string pShowStoreHoldM = "N") {
            try {
                List<GetRptChipCapitalTranByTypeNoInterestResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptChipCapitalTranByTypeNoInterest(pAgentCodeIn, pTranType, pType, pLineGrp, pFromDate, pToDate, pCompNo, pCageCodeIn, pAgentCName, pCustCName,
                        pStatus, pReportType, pCustomerRid, pLocation, pLocationGrp, pIsInternal, pDepositor, pIsInternalUse, pIsSysTran, pIncludeInactiveAccount, pDept, pShowPJHold, pShowStoreHoldM).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }





        //GetExpTranByAgentCageResult
        public List<GetExpTranByAgentCageResult> GetVwExpTranByAgentCage(string pAgentCodeIn, string bCageCodeIn, string pCardCodeIn, string pExpGroup, string pExpType,
                                                                    string pYearMth, string pLineGrp) {
            try {
                List<GetExpTranByAgentCageResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetExpTranByAgentCage(pAgentCodeIn, bCageCodeIn, pCardCodeIn, pExpGroup, pExpType, pYearMth, pLineGrp, "", "").ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        #endregion "Rpt Report"

        public List<GetCounterRollInfoResult> GetCounterRollInfo(int pCompNo, string bCageCodeIn, DateTime pDate, string pShift, string pLineGrp, string pGroupByCardCode) {
            try {
                List<GetCounterRollInfoResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetCounterRollInfo(pCompNo, bCageCodeIn, pDate, pShift, pLineGrp, pGroupByCardCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCounterBalRollInfoResult> GetRptCounterBalRollInfo(string pCompanies, string pCageCodeIn, DateTime pDate, string pLineGrp, string pIsAllLine, string pIsViewAll) {
            try {
                List<GetRptCounterBalRollInfoResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptCounterBalRollInfo(pCompanies, pCageCodeIn, pDate, pLineGrp, pIsAllLine, pIsViewAll).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMthEndResult> GetMthEndRptDetail(int? pCompNo, string pCageCodeIn, string pYearMonth, string pAgentCodeIn, string pLingGrp, string pIsSHRMode, string pLocationGrp, string pTryRunMode) {
            try {
                List<GetRptMthEndResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMthEnd(pCompNo, pCageCodeIn, pYearMonth, pAgentCodeIn, pLingGrp, "D", pIsSHRMode, pLocationGrp, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptIOUTranByCageByFilterResult> GetVwIOUTranByCageByFilter(string pAllLevelAgentCodeIn, string pStatus, DateTime? pFDate, DateTime? pTDate, int pCompNo, string pRefNo, string pLineGrp, string pIOUType, string pLocationGrp) {
            try {
                List<GetRptIOUTranByCageByFilterResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptIOUTranByCageByFilter(pAllLevelAgentCodeIn, pStatus, pFDate, pTDate, pCompNo, pRefNo, pLineGrp, pIOUType, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //public GetSettlePeriodByCompNoYearMthResult GetSettlePeriodByCompNoYearMth(int pCompNo, string pYearMth) {
        //    try {
        //        GetSettlePeriodByCompNoYearMthResult _return = null;
        //        using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
        //            _return = _db.GetSettlePeriodByCompNoYearMth(pCompNo, pYearMth).FirstOrDefault();
        //        }
        //        return _return;
        //    }
        //    catch (Exception _ex) {
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetVwExpTranByFilterResult> GetVwExpTranByFilter(string pLineGrp, int pCompNo, string bCageCodeIn, string pAgentCodeIn,
        //    string pExpCode, string pPrtGrp, string pYearMth, DateTime? pFromDate, DateTime? pToDate, string pVoucherNo, string pRoomNo, string pExpGroup, string pExpSite, string pLocationGrp, string pCurrCode) {
        //    try {
        //        List<GetVwExpTranByFilterResult> _return = null;

        //        int _mainCompNo = 0;
        //        DateTime? _fromDate = pFromDate;
        //        DateTime? _toDate = pToDate;
        //        mSettlePeriod _rec = null;
        //        if (pYearMth != "") {
        //            if (pCompNo != -1 || pCompNo == 0) {
        //                _mainCompNo = GetMainCompNo(pCompNo, "");
        //                //  _mainCompNo = GetMainCompNo(pCompNo, "");
        //            }
        //            else {
        //                _mainCompNo = GetMainCompNo(pCompNo, pLocationGrp);
        //                // _mainCompNo = GetMainCompNo(pCompNo, pLocationGrp);
        //            }
        //            GetSettlePeriodByCompNoYearMthResult _settlePeriod = GetSettlePeriodByCompNoYearMth(_mainCompNo, pYearMth);
        //            if (_settlePeriod != null) {
        //                _fromDate = _settlePeriod.wStartDate;
        //                _toDate = _settlePeriod.wEndDate;
        //            }
        //            /*
        //            if (this.__Rollex_RptContext.mSettlePeriod.Where(q => q.wCompNo == _mainCompNo && q.wYear + q.wMonth == pYearMth).Any()) {
        //                _rec = this.__Rollex_RptContext.mSettlePeriod.Where(q => q.wCompNo == _mainCompNo && q.wYear + q.wMonth == pYearMth).FirstOrDefault();
        //                _fromDate = _rec.wStartDate;
        //                _toDate = _rec.wEndDate;
        //            }
        //             * */
        //        }
        //        _fromDate = Convert.ToDateTime(_fromDate);
        //        _toDate = Convert.ToDateTime(_toDate);

        //        using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
        //            _return = _db.GetVwExpTranByFilter(pLineGrp, pCompNo, bCageCodeIn, pAgentCodeIn, pExpCode, pPrtGrp, pFromDate, pToDate, pVoucherNo, pRoomNo,
        //                pExpGroup, pExpSite, pLocationGrp, pCurrCode).ToList();
        //        }
        //        return _return;
        //    }
        //    catch (Exception _ex) {
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //public List<GetAgentKioskResult> GetAgentKiosk(string pAgentCode) {
        //    try {
        //        List<GetAgentKioskResult> _return = null;
        //        using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
        //            _return = _db.GetAgentKiosk(pAgentCode).ToList();
        //        }
        //        return _return;
        //    }
        //    catch (Exception _ex) {
        //        throw new Exception(_ex.Message);
        //    }
        //}

        public List<GetHotelRoomDetailsByRowIdResult> GetHotelRoomDetailsByRowId(int pRowId) {
            try {
                List<GetHotelRoomDetailsByRowIdResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetHotelRoomDetailsByRowId(pRowId).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCountryForReportResult> GetCountryForReport(string pLocationGrp) {
            try {
                List<GetCountryForReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetCountryForReport(pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetCountryListResult> GetCountryList() {
            try {
                List<GetCountryListResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetCountryList().ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptMUsrByIdResult> GetRptUsrById(long? pUsrID) {
            try {
                List<GetRptMUsrByIdResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMUsrById(pUsrID).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetMthEndRpt_ComplexResult> GetMthEndRptComplex(string pYearMth, string pAgentCodeIn, string pLineGrp, string pTryRunMode, string pShowType) {
            try {
                List<GetMthEndRpt_ComplexResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetMthEndRpt_Complex(pYearMth, pAgentCodeIn, pLineGrp, pTryRunMode, pShowType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetMthEndRpt_V2Result> GetMthEndRptDetailComplex(int? pCompNo, string pCageCodeIn, string pYearMth, string pAgentCodeIn, string pLineGrp, string pIsSHRMode, string pLocationGrp, string pTryRunMode) {
            try {
                List<GetMthEndRpt_V2Result> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetMthEndRpt_V2(pCompNo, pCageCodeIn, pYearMth, pAgentCodeIn, pLineGrp, "D", pIsSHRMode, pLocationGrp, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleTranDtlFxRate_ComplexResult> GetSettleTranDtlFxRateComplex(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetSettleTranDtlFxRate_ComplexResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleTranDtlFxRate_Complex(pAgentCodeIn, pYearMth, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleTranDtl_ReportResult> GetSettleTranDtl_Report(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetSettleTranDtl_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleTranDtl_Report(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBFPointSummary_ReportResult> GetBFPointSummary_Report(string pAgentCodeIn, string pYear, string pMonth) {
            try {
                List<GetBFPointSummary_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetBFPointSummary_Report(pAgentCodeIn, pYear, pMonth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleTranDtlCount_ReportResult> GetSettleTranDtlCount_Report(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetSettleTranDtlCount_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleTranDtlCount_Report(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleTranSummary_ReportResult> GetSettleTranSummary_Report(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetSettleTranSummary_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleTranSummary_Report(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentByAgentCodeIn_ReportResult> GetAgentByAgentCodeIn_Report(string pAgentCodeIn) {
            try {
                List<GetAgentByAgentCodeIn_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetAgentByAgentCodeIn_Report(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMthEndFxRateByYearMth_ReportResult> GetMthEndFxRateByYearMth_Report(string pYearMth) {
            try {
                List<GetMthEndFxRateByYearMth_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetMthEndFxRateByYearMth_Report(pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleTranSumLastSixMth_ReportResult> GetSettleTranSumLastSixMth_Report(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetSettleTranSumLastSixMth_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleTranSumLastSixMth_Report(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMthEndAgentRanking_ReportResult> GetMthEndAgentRanking_Report(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetMthEndAgentRanking_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetMthEndAgentRanking_Report(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleTranLstByAgentAndYearMthResult> GetSettleTranLstByAgentAndYearMth(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetSettleTranLstByAgentAndYearMthResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleTranLstByAgentAndYearMth(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetMthEndRpt_ComplexDtlResult> GetMthEndRptHeader_ComplexDtl(int? pCompNo, string pCageCodeIn, string pYearMth, string pAgentCodeIn, string pLineGrp, string pIsSHRMode,
                                                                        string pLocationGrp, string pTryRunMode, string pShowType) {
            try {
                List<GetMthEndRpt_ComplexDtlResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetMthEndRpt_ComplexDtl(pCompNo, pCageCodeIn, pYearMth, pAgentCodeIn, pLineGrp, "H", pIsSHRMode, pLocationGrp, pTryRunMode, pShowType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetMthEndRpt_ComplexDtlResult> GetMthEndRptDetail_ComplexDtl(int? pCompNo, string pCageCodeIn, string pYearMth, string pAgentCodeIn, string pLineGrp, string pIsSHRMode,
                                                                        string pLocationGrp, string pTryRunMode, string pShowType) {
            try {
                List<GetMthEndRpt_ComplexDtlResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetMthEndRpt_ComplexDtl(pCompNo, pCageCodeIn, pYearMth, pAgentCodeIn, pLineGrp, "D", pIsSHRMode, pLocationGrp, pTryRunMode, pShowType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBPlayCommissionDtlResult> GetBPlayCommissionDtl(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetBPlayCommissionDtlResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetBPlayCommissionDtl(pYearMth, pAgentCodeIn, pTryRunMode).OrderBy(o => o.wLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetEasyBetCommissionDtlResult> GetEasyBetCommissionDtl(string pYearMth, string pAgentCodeIn) {
            try {
                List<GetEasyBetCommissionDtlResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetEasyBetCommissionDtl(pYearMth, pAgentCodeIn).OrderBy(o => o.wLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleTranInstantDtlSum_ReportResult> GetSettleTranInstantDtlSum_Report(string pYearMth, string pAgentCodeIn) {
            try {
                List<GetSettleTranInstantDtlSum_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleTranInstantDtlSum_Report(pYearMth, pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public bool IsManilaLocationGrp(string pLocationGrp) {
            bool _rtn = false;
            try {
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    string[] _manilaLocationGrp = _db.GetSysTable_ByItemCode("MANILA_LOCGRP").FirstOrDefault().wValue.Split(',').ToArray();
                    if (_manilaLocationGrp.Contains(pLocationGrp)) {
                        _rtn = true;
                    }
                    return _rtn;
                }
            } catch (Exception) {
                return false;
            }
        }

        public string GetRptExpensePromotion() {
            string _rtn = "";
            try {
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _rtn = _db.GetSysTable_ByItemCode("EXPRPTPROMOTION").FirstOrDefault().wValue;
                    return _rtn;
                }
            } catch (Exception) {
                return "";
            }
        }

        public List<GetRptCreditControlLabelResult> GetRptCreditControlLabel(string pAgentCodeIn, string pLabels, string pLineGrp) {
            List<GetRptCreditControlLabelResult> _rtn = new List<GetRptCreditControlLabelResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _rtn = _dc.GetRptCreditControlLabel(pAgentCodeIn, pLabels, pLineGrp).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptCreditControlLabel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetRptCreditControl_SummaryResult> GetRptCreditControl_Summary(string pAgentCodeIn) {
            try {
                List<GetRptCreditControl_SummaryResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptCreditControl_Summary(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentTreeResult> GetAgentTree(string pAgentCodeIn) {
            try {
                List<GetAgentTreeResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetAgentTree(pAgentCodeIn, 'N').ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_AllIOUTraceResult> GetAgentSummary_AllIOUTrace(string pAgentCodeIn) {
            try {
                List<GetAgentSummary_AllIOUTraceResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetAgentSummary_AllIOUTrace(pAgentCodeIn, "", "Y", null, "|IOU||CIOU||F||Y|", "", 1, int.MaxValue).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public GetForeignGameSiteResult GetForeignGameSite(long? RowID) {
            try {
                GetForeignGameSiteResult _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetForeignGameSite(RowID).FirstOrDefault();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentListResult> GetCreditControlAgentList(string pAgentCodeIn) {
            List<GetCreditControlAgentListResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentList(
                        "ALL",
                        'N',
                        pAgentCodeIn,
                        "",
                        "",
                        'N',
                        'N',
                        'N',
                        -1,
                        -1,
                        -1,
                        -1,
                        -1,
                        -1,
                        0,
                        0,
                        0,
                        0,
                        0,
                        0,
                        0,
                        0,
                        0,
                        0,
                        0,
                        null,
                        null,
                        null,
                        null,
                        null,
                        null,
                        'N',
                        'N',
                        'Y', 'A', "", ""
                        ).ToList();
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentContactHistoryResult> GetCreditControlAgentContactHistory(string pAgentCodeIn, int size = 20) {
            List<GetCreditControlAgentContactHistoryResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentContactHistory(pAgentCodeIn, 'N', "", size, 1).ToList();
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentContactPersonResult> GetCreditControlAgentContactPerson(string pAgentCodeIn, int size = 20) {
            List<GetCreditControlAgentContactPersonResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentContactPerson(pAgentCodeIn, size, 1).ToList();
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentIOUOutstandingResult> GetCreditControlAgentIOUOutstanding(string pAgentCodeIn, int size = 20) {
            List<GetCreditControlAgentIOUOutstandingResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentIOUOutstanding(pAgentCodeIn, 'N', 'N', 'N', size, 1).ToList();
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentDocumentResult> GetCreditControlAgentDocument(string pAgentCodeIn, int size = 20) {
            List<GetCreditControlAgentDocumentResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentDocument(pAgentCodeIn, 'N', 'A', "O", size, 1).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlAgentIOUReturnResult> GetCreditControlAgentIOUReturn(string pAgentCodeIn, int size = 20) {
            List<GetCreditControlAgentIOUReturnResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlAgentIOUReturn(pAgentCodeIn, 'N', size, 1).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSettleTranDtlSumResult> GetSettleTranDtlSum(string pYearMth, string pSettleTranNo, string pAgentCodeIn, string pLocationGrp, string pLineGrp, string pTryRun, string pType) {
            List<GetSettleTranDtlSumResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetSettleTranDtlSum(pYearMth, pSettleTranNo, pAgentCodeIn, pLocationGrp, pLineGrp, pTryRun, pType).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMthEndRptForeignRolling_V2Result> GetMthEndRptForeignRolling_V2(string pYearMonth, string pAgentCodeIn, string pLocationGrp) {
            List<GetMthEndRptForeignRolling_V2Result> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetMthEndRptForeignRolling_V2(pYearMonth, pAgentCodeIn, pLocationGrp).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptRollingShareResult> GetRptRollingShare(DateTime? pDate, string pLineGrp, string pIncludeInactiveAccount = "Y", string pIncludeProgramRolling = "N", string pWithHiddenPlay = "N") {
            List<GetRptRollingShareResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptRollingShare(pDate, pLineGrp, pIncludeInactiveAccount, pIncludeProgramRolling, pWithHiddenPlay).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptLangResult> GetRptLang(string pLang, string pType) {
            List<GetRptLangResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptLang(pLang, pType).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptLang", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public string GetRptTranslatedCode(List<GetRptLangResult> __langList, string pLang, string pFieldName, string pDefaultValue, string pType = "GLOBAL") {
            string _rtn = string.Empty;
            _rtn = pDefaultValue;
            if (__langList.Count() > 0) {
                if (__langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).Any()) {
                    _rtn = __langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).FirstOrDefault().wValue;
                } else if (__langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").Any()) {
                    _rtn = __langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").FirstOrDefault().wValue;
                }
            }
            // prevent : char in the db, add in coding
            if (!string.IsNullOrEmpty(_rtn)) {
                _rtn = _rtn.TrimEnd(':', ' ', '：');
            }
            return _rtn;
        }

        public List<GetSettleTranDtlSumByTypeResult> GetSettleTranDtlSumByType(string pYearMth, string pSettleTranNo, string pAgentCodeIn, string pLocationGrp, string pLineGrp, string pTryRun) {
            List<GetSettleTranDtlSumByTypeResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetSettleTranDtlSumByType(pYearMth, pSettleTranNo, pAgentCodeIn, pLocationGrp, pLineGrp, pTryRun).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAgentSummaryCreditResult> GetRptAgentSummaryCredit(string pAgentCodeIn, string pLocation, string pShowSubLevel, string pLineGrp, string pIncludeInactiveAccount) {
            List<GetRptAgentSummaryCreditResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptAgentSummaryCredit(pAgentCodeIn, pLocation, pShowSubLevel, pLineGrp, pIncludeInactiveAccount).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAgentCreditPresetResult> GetRptAgentCreditPreset(string pAgentCodeIn, string pCurrCode, char? pStatus, DateTime? pCreditStartDateFm, DateTime? pCreditStartDateTo, DateTime? pCreditEndDateFm, DateTime? pCreditEndDateTo, string pLineGrp, string pIncludeInactiveAccount) {
            List<GetRptAgentCreditPresetResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptAgentCreditPreset(pAgentCodeIn, pCurrCode, pStatus, pCreditStartDateFm, pCreditStartDateTo, pCreditEndDateFm, pCreditEndDateTo, pLineGrp, pIncludeInactiveAccount).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMthEndRptComplexDtlSumResult> GetMthEndRptComplexDtlSum(string pYearMth, string pAgentCodeIn, string pLineGrp, string pLocationGrp, string pTryRunMode) {
            try {
                List<GetMthEndRptComplexDtlSumResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetMthEndRptComplexDtlSum(pYearMth, pAgentCodeIn, pLineGrp, pLocationGrp, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetFoodDrinkBalSummaryForReportResult> GetFoodDrinkBalSummaryForReport(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            List<GetFoodDrinkBalSummaryForReportResult> _rtn = new List<GetFoodDrinkBalSummaryForReportResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    //Call Month end sp to calculate
                    //_dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    //_dc.SetMthEndInfo(pRt.pCompNo, pRt.pYearMth, pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pTranType,
                    //                    pRt.pIsSummary, pRt.pCreateRec, pRt.pTryRunMode, pRt.pLocationGrp, pRt.pGlobalPointFxRate,
                    //                    pRt.pFxRate_ForeignToHKD, null, pRt.pUpdBy, ref ErrCode, ref pMsg);

                    //Get Data from eSettleTran_TryRun
                    _rtn = _dc.GetFoodDrinkBalSummaryForReport(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                    //pMsg = "OK";
                }
            } catch (Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetFoodDrinkBalSummaryForReportResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetSettleTranDtlSumPointExpDtl_ReportResult> GetSettleTranDtlSumPointExpDtl_Report(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            List<GetSettleTranDtlSumPointExpDtl_ReportResult> _rtn = new List<GetSettleTranDtlSumPointExpDtl_ReportResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _rtn = _dc.GetSettleTranDtlSumPointExpDtl_Report(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
            } catch (Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranDtlSumPointExpDtl_ReportResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetMthEndBPointExp_ReportResult> GetMthEndBPointExp_Report(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            List<GetMthEndBPointExp_ReportResult> _rtn = new List<GetMthEndBPointExp_ReportResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _rtn = _dc.GetMthEndBPointExp_Report(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
            } catch (Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetMthEndBPointExp_Report", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetTripPointSummary_ReportResult> GetTripPointSummary_Report(string pAgentCodeIn, string pYear, string pMonth) {
            List<GetTripPointSummary_ReportResult> _rtn = new List<GetTripPointSummary_ReportResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _rtn = _dc.GetTripPointSummary_Report(pAgentCodeIn, pYear, pMonth).ToList();
                }
            } catch (Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTripPointSummary_Report", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<GetSettleTranDtlSumDeduct_ReportResult> GetSettleTranDtlSumDeduct_Report(string pYearMth, string pAgentCodeIn, string pTryRunMode, string pLang, string pIsRewards) {
            List<GetSettleTranDtlSumDeduct_ReportResult> _rtn = new List<GetSettleTranDtlSumDeduct_ReportResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _rtn = _dc.GetSettleTranDtlSumDeduct_Report(pYearMth, pAgentCodeIn, pTryRunMode, pLang, pIsRewards).ToList();
                }
            } catch (Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetSettleTranDtlSumPointExpDtl_ReportResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetRptStoreTypeTranLstResult> GetRptStoreTypeTranLst(DateTime pFDate, DateTime pTDate, int pCompNo, string pAgentCodeIn, string pCurrCode, string pType, string pLineGrp, string pIncludeInactiveAccount = "Y") {
            List<GetRptStoreTypeTranLstResult> _rtn = new List<GetRptStoreTypeTranLstResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _rtn = _dc.GetRptStoreTypeTranLst(pFDate, pTDate, pCompNo, pAgentCodeIn, pCurrCode, pType, pLineGrp, pIncludeInactiveAccount).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptStoreTypeTranLstResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<WS_OPDB.OPDB_GetReportOperateCompOptLst_REPORTResult> OPDB_GetReportOperateCompOptLst_REPORT(ref string pMsg) {
            List<WS_OPDB.OPDB_GetReportOperateCompOptLst_REPORTResult> _rtnList = null;
            try {
                if (IsOperateNewDbFlow()) {
                    WS_OPDB.OperateDbSoapClient _ops = new WS_OPDB.OperateDbSoapClient();
                    _rtnList = _ops.OPDB_GetReportOperateCompOptLst_REPORT(ref pMsg).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OPDB_GetReportOperateCompOptLst_REPORT", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public bool IsOperateNewDbFlow() {
            using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                if (_dc.GetSysTable_ByItemCode_Report(ConstantString.KEY_IS_OPERATE_NEW_DB_FLOW).Select(s => s.wValue).FirstOrDefault() == "Y") {
                    return true;
                }
            }
            return false;
        }

        private DataTable ConvertTo<T>(IList<T> list) {
            DataTable table = CreateTable<T>();
            Type entityType = typeof(T);
            PropertyDescriptorCollection properties = TypeDescriptor.GetProperties(entityType);

            foreach (T item in list) {
                DataRow row = table.NewRow();

                foreach (PropertyDescriptor prop in properties) {
                    row[prop.Name] = prop.GetValue(item);
                }

                table.Rows.Add(row);
            }

            return table;

        }
        private static DataTable CreateTable<T>() {
            Type entityType = typeof(T);
            DataTable table = new DataTable(entityType.Name);
            PropertyDescriptorCollection properties = TypeDescriptor.GetProperties(entityType);

            foreach (PropertyDescriptor prop in properties) {
                table.Columns.Add(prop.Name);
            }

            return table;
        }

        public List<GetCompNameList_ByCompNoListResult> GetCompNameList_ByCompNoList(GetCompNameList_ByCompNoListRt _rt) {
            List<GetCompNameList_ByCompNoListResult> _list = new List<GetCompNameList_ByCompNoListResult>();
            try {
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _list = _db.GetCompNameList_ByCompNoList(_rt.pCompNo, _rt.pLang).ToList();
                }
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
            return _list;
        }

        public List<GetCageNameList_ByCageNoListResult> GetCageNameList_ByCageNoList(GetCageNameList_ByCageNoListRt _rt) {
            List<GetCageNameList_ByCageNoListResult> _list = new List<GetCageNameList_ByCageNoListResult>();
            try {
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _list = _db.GetCageNameList_ByCageNoList(_rt.pCageCodeIn, _rt.pLang).ToList();
                }
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
            return _list;
        }

        public List<GetLookUpLangResult> GetLookUpLang(string pType, string pCode, string pLang) {
            List<GetLookUpLangResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetLookUpLang(pType, pCode, pLang).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetLookUpLang", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public string GetLookUpTranslatedByCode(List<GetLookUpLangResult> __lookUplangList, string pType, string pCode, string pLang, string pDefaultValue) {
            string _rtn = string.Empty;
            _rtn = pDefaultValue;
            if (__lookUplangList.Count() > 0) {
                if (__lookUplangList.Where(q => q.wType == pType && q.wCode == pCode && q.wLang == pLang).Any()) {
                    _rtn = __lookUplangList.Where(q => q.wType == pType && q.wCode == pCode && q.wLang == pLang).FirstOrDefault().wTitle;
                } else if (__lookUplangList.Where(q => q.wType == pType && q.wCode == pCode && q.wLang == "zh-TW").Any()) {
                    _rtn = __lookUplangList.Where(q => q.wType == pType && q.wCode == pCode && q.wLang == "zh-TW").FirstOrDefault().wTitle;
                }
            }
            // prevent : char in the db, add in coding
            if (!string.IsNullOrEmpty(_rtn)) {
                _rtn = _rtn.TrimEnd(':', ' ', '：');
            }
            return _rtn;
        }


        public List<GetRoveListResult> GetRoveList(GetRoveListRt pRt, ref string pMsg) {
            List<GetRoveListResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoveList(pRt.pAgentCodeIn, pRt.pCompNo, pRt.pIsBlacklist, pRt.pFDate, pRt.pTDate, pRt.pCustCName, pRt.pCountry, pRt.pSourceOfFund, pRt.pRowID, pRt.pLineGrp, pRt.bPageSize, pRt.bPageNum).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoveDtlListResult> GetRoveDtlList(GetRoveDtlListRt pRt, ref string pMsg) {
            List<GetRoveDtlListResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoveDtlList(pRt.pTranNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoveIdentity_ByTranNoResult> GetRoveIdentity_ByTranNo(GetRoveIdentity_ByTranNoRt pRt, ref string pMsg) {
            List<GetRoveIdentity_ByTranNoResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoveIdentity_ByTranNo(pRt.pTranNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoveIdentity_ByTranNoWithDocResult> GetRoveIdentity_ByTranNoWithDoc(GetRoveIdentity_ByTranNoRt pRt, ref string pMsg) {
            List<GetRoveIdentity_ByTranNoWithDocResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnList = _dc.GetRoveIdentity_ByTranNoWithDoc(pRt.pTranNo).ToList();

                    pMsg = "OK";
                    return _rtnList;
                }
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentSummary_ForAgentDataRptResult> GetAgentSummary_ForAgentDataRpt(string pAgentCodeIn) {
            List<GetAgentSummary_ForAgentDataRptResult> _rtn = new List<GetAgentSummary_ForAgentDataRptResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _rtn = _dc.GetAgentSummary_ForAgentDataRpt("", "", "", "", pAgentCodeIn, "").ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentSummary_ForAgentDataRptResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetAgentYearMonthResult> GetAgentYearMonth(string pAgentCodeIn) {
            List<GetAgentYearMonthResult> _rtn = new List<GetAgentYearMonthResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetAgentYearMonth(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentYearMonthResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetRptAgentDataResult> GetRptAgentData(string pAgentCodeIn) {
            List<GetRptAgentDataResult> _rtn = new List<GetRptAgentDataResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetRptAgentData(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptAgentDataResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }

        public List<GetCreditTran_ForAgentDataRptResult> GetCreditTran_ForAgentDataRpt(string pAgentCodeIn) {
            List<GetCreditTran_ForAgentDataRptResult> _rtn = new List<GetCreditTran_ForAgentDataRptResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtn = _dc.GetCreditTran_ForAgentDataRpt(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetCreditTran_ForAgentDataRptResult", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }
        public List<GetRptCompNameByLangResult> GetRptCompNameByLang(string pLang = "zh-TW") {
            List<GetRptCompNameByLangResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptCompNameByLang(pLang).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptCompNameByLang", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptGroupMarkerResult> GetRptGroupMarker(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pYearMth) {
            List<GetRptGroupMarkerResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptGroupMarker(pAgentCodeIn, pFDate, pTDate, pYearMth).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptGroupMarker", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptCalAgentTypeResult> GetRptCalAgentType(string pAgentCodeIn, string pFromYear, string pFromMonth, string pToYear, string pToMonth, string pIncludeInactiveAccount = "Y") {
            List<GetRptCalAgentTypeResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptCalAgentType(pAgentCodeIn, pFromYear, pFromMonth, pToYear, pToMonth, pIncludeInactiveAccount).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptCalAgentType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDBusinessAssitResult> GetRptMDBusinessAssit(string pAgentType, DateTime pYearMthFrom, DateTime pYearMthTo, string pMDOnly) {
            List<GetRptMDBusinessAssitResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDBusinessAssit(pYearMthFrom, pYearMthTo, pAgentType, pMDOnly).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDBusinessAssit", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetBPlaySettleItemSetResult> GetBPlaySettleItemSet(int pCompNo, string pCageCodeIn, string pYearMth, string pCapitalType, char? pCustType, string pType, string pStatus, string pAgentCodeIn, string pAgentSrcMode,
                                                        string pAgentCName, string pAgentEName, string pTel, string pLang, DateTime? pOpenFrDate, DateTime? pOpenToDate, decimal? pCommRate,
                                                        decimal? pDrinkRate, string pRollingOnly, string pUserLineGrp) {
            try {
                List<GetBPlaySettleItemSetResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetBPlaySettleItemSet(pCompNo, pCageCodeIn, pYearMth, pCapitalType, pCustType, null, null, null, pType, pStatus, pAgentCodeIn, pAgentSrcMode, pAgentCName, pAgentEName, pTel, pLang, pOpenFrDate,
                                                          pOpenToDate, pCommRate, pDrinkRate, pRollingOnly, pUserLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSalaryPDF_ByAgentCodeInResult> GetSalaryPDF_ByAgentCodeIn(string pAgentCodeIn, string pYearMth, string pType) {
            List<GetSalaryPDF_ByAgentCodeInResult> _rtn = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _rtn = _dc.GetSalaryPDF_ByAgentCodeIn(pAgentCodeIn, pYearMth, pType).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtn;
        }


        public List<WS_OPDB.GetRptOperateCust_TopAnalysisResult> OPDB_GetRptOperateCust_TopAnalysis(WS_OPDB.OPDB_GetValue_GetRefNoRt pRt) {
            try {
                List<WS_OPDB.GetRptOperateCust_TopAnalysisResult> _lst = null;

                if (IsOperateNewDbFlow()) {
                    WS_OPDB.OperateDbSoapClient _opDbs = new WS_OPDB.OperateDbSoapClient();
                    _lst = _opDbs.OPDB_GetRptOperateCust_TopAnalysis(pRt).ToList();
                }

                return _lst;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDAgentFollowMovementDtlResult> GetRptMDAgentFollowMovementDtl(long pAgentFollowMovementRid, long pExportPDFBy, string pLineGrp, ref string pOutExportPDFVersion, ref DateTime? pOutExportPDFDate, ref string pOutExportPDFByCName) {
            try {
                List<GetRptMDAgentFollowMovementDtlResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDAgentFollowMovementDtl(pAgentFollowMovementRid, pExportPDFBy, pLineGrp, ref pOutExportPDFVersion, ref pOutExportPDFDate, ref pOutExportPDFByCName).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public bool GetIsEnableCompGroupRollingShare() {
            string _isEnable = "";
            try {
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _isEnable = _db.GetSysTable_ByItemCode("IS_ENABLE_COMPGROUP_ROLLINGSHARE").Select(s => s.wValue).FirstOrDefault();
                    if (_isEnable == "Y") {
                        return true;
                    } else {
                        return false;
                    }
                }
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAccountingIncomeResult> GetRptAccountingIncome(string pLocationGrp, string pGroup, string pYearMth, char pStatus) {
            try {
                List<GetAccountingIncomeResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetAccountingIncome(pLocationGrp, pGroup, pYearMth, pStatus, 'Y').ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAccountingIncomeItemResult> GetRptAccountingIncomeItem(string pLocationGrp, string pGroup, string pYearMth, char pStatus) {
            try {
                List<GetAccountingIncomeItemResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetAccountingIncomeItem(pLocationGrp, pGroup, pYearMth, pStatus).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAccountingMiscResult> GetRptAccountingMisc(string pLocationGrp, string pGroup, string pYearMth, char pStatus) {
            try {
                List<GetAccountingMiscResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetAccountingMisc(pLocationGrp, pGroup, pYearMth, pStatus, 'Y').ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAccountingMiscItemResult> GetRptAccountingMiscItem(string pLocationGrp, string pGroup, string pYearMth, char pStatus) {
            try {
                List<GetAccountingMiscItemResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetAccountingMiscItem(pLocationGrp, pGroup, pYearMth, pStatus).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccountingIncomeDividendRollingHKDResult> GetRptAccountingIncomeDividendRollingHKD(string pYearMth, string pLocationGrp) {
            try {
                List<GetRptAccountingIncomeDividendRollingHKDResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptAccountingIncomeDividendRollingHKD(pYearMth, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccountingCompSalaryRollingAHKDResult> GetRptAccountingCompSalaryRollingAHKD(string pYearMth, string pLocationGrp) {
            try {
                List<GetRptAccountingCompSalaryRollingAHKDResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptAccountingCompSalaryRollingAHKD(pYearMth, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccountingShareholderProfitAndLossResult> GetRptAccountingShareholderProfitAndLoss(DateTime? pDate) {
            try {
                List<GetRptAccountingShareholderProfitAndLossResult> _return = new List<GetRptAccountingShareholderProfitAndLossResult>();
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptAccountingShareholderProfitAndLoss(pDate).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccountingLineGrpRollingResult> GetRptAccountingLineGrpRolling(string pYearMth, string pIncludeProgramRolling) {
            try {
                List<GetRptAccountingLineGrpRollingResult> _return = new List<GetRptAccountingLineGrpRollingResult>();
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptAccountingLineGrpRolling(pYearMth, pIncludeProgramRolling).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAccountingAdditionalCompLstResult> GetRptAccountingAdditionalCompLst(char pStatus, string pGroup, string pLangCd, int pPageNum, int pPageSize) {
            try {
                List<GetAccountingAdditionalCompLstResult> _return = new List<GetAccountingAdditionalCompLstResult>();
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetAccountingAdditionalCompLst(pStatus, pGroup, pLangCd, pPageNum, pPageSize).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetRptAccountingCompRollingAHKDResult> GetRptAccountingCompRollingAHKD(string pYearMth, string pLocationGrp) {
            try {
                List<GetRptAccountingCompRollingAHKDResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptAccountingCompRollingAHKD(pYearMth, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccountingLineGrpRollingByRatioResult> GetRptAccountingLineGrpRollingByRatio(string pYearMth) {
            try {
                List<GetRptAccountingLineGrpRollingByRatioResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptAccountingLineGrpRollingByRatio(pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDContactTranListResult> GetRptMDContactTranList(long pUsrRid, string pYearMth, string pLineGrp, string pRole, long pTeamRid) {
            try {
                List<GetRptMDContactTranListResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptMDContactTranList(pUsrRid, pYearMth, pLineGrp, pRole, pTeamRid).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDContactTranList", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccountingShareExpByCompResult> GetRptAccountingShareExpByComp(string pYearMth, string pLocationGrp) {
            try {
                List<GetRptAccountingShareExpByCompResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptAccountingShareExpByComp(pYearMth, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDKPIRollCommResult> GetRptMDKPIRollComm(long pUsrRid, string pYearMth, string pIncludeProgramRolling = "N") {
            try {
                List<GetRptMDKPIRollCommResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptMDKPIRollComm(pUsrRid, pYearMth, pIncludeProgramRolling).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDKPIIOUCommResult> GetRptMDKPIIOUComm(long pUsrRid, string pYearMth) {
            try {
                List<GetRptMDKPIIOUCommResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptMDKPIIOUComm(pUsrRid, pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetExtraCommissionByIOUReportResult> GetExtraCommissionByIOUReport(string pLocationGrp, int? pCompNo, string pAgentCodeIn, string pYearMth, string pRefNo, DateTime? pSettleDate, string pLineGrp, string pIncludeInactiveAccount) {
            try {
                List<GetExtraCommissionByIOUReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetExtraCommissionByIOUReport(pLocationGrp, pCompNo, pAgentCodeIn, pYearMth, pRefNo, pSettleDate, pLineGrp, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptAgentStatusResult> GetRptAgentStatus(string pAgentCodeIn, int pCompNo, string pCageCodeIn, DateTime? pFromDate, DateTime? pToDate, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptAgentStatusResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgentStatus(pAgentCodeIn, pCompNo, pCageCodeIn, pFromDate, pToDate, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        public List<GetRptSalary_SettleTranIOUSpecialCommResult> GetRptSalary_SettleTranIOUSpecialComm(string pYearMth, string pAgentCodeIn, string pLineGrp, string pLocationGrp, string pTryRunMode) {
            List<GetRptSalary_SettleTranIOUSpecialCommResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptSalary_SettleTranIOUSpecialComm(pYearMth, pAgentCodeIn, pLineGrp, pLocationGrp, pTryRunMode).ToList();
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptSalary_SettleTranIOUSpecialComm", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCRMContactTranResult> GetRptCRMContactTran(string pXMLFilter, string pLangCd) {
            List<GetRptCRMContactTranResult> _lst = null;
            try {
                using (var _dc = new ReportDataContext(connectionString_rpt)) {
                    _lst = _dc.GetRptCRMContactTran(XElement.Parse(pXMLFilter), pLangCd).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptCRMContactTran", e);
                throw new Exception(e.Message);
            }
        }

        //GetRtpTelebetTranTransferFund
        public List<DataContext.SUNERP.ReportContext.GetRptTelebetTranTransferFundResult> GetRptTelebetTranTransferFund(DateTime? pFDate, DateTime? pTDate, int pTelbTranVer) {
            List<DataContext.SUNERP.ReportContext.GetRptTelebetTranTransferFundResult> _lst = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _lst = _dc.GetRptTelebetTranTransferFund(pFDate, pTDate, pTelbTranVer).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRtpTelebetTranTransferFund", e);
                throw new Exception(e.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptTelebeWalletTranResult> GetRptTelebeWalletTran(string pAgentCodeIn, string pCurrCode, System.DateTime? pFDate, System.DateTime? pTDate, string pLineGrp, int pTelbTranVer) {
            List<DataContext.SUNERP.ReportContext.GetRptTelebeWalletTranResult> _lst = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _lst = _dc.GetRptTelebeWalletTran(pAgentCodeIn, pCurrCode, pFDate, pTDate, pLineGrp, pTelbTranVer).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptTelebeWalletTran", e);
                throw new Exception(e.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptTelebetDailyInfoResult> GetRptTelebetDailyInfo(DateTime? pDate, char pIncludeMonth, char pIncludeAll, int pTelbTranVer) {
            List<DataContext.SUNERP.ReportContext.GetRptTelebetDailyInfoResult> _lst = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _lst = _dc.GetRptTelebetDailyInfo(pDate, pIncludeMonth, pIncludeAll, pTelbTranVer).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptTelebetDailyInfo", e);
                throw new Exception(e.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptTelebetResult> GetRptTelebet(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, int? pTelbTranVe, string pAlreadyExit) {
            List<DataContext.SUNERP.ReportContext.GetRptTelebetResult> _lst = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _lst = _dc.GetRptTelebet(pAgentCodeIn, pFDate, pTDate, pTelbTranVe, pAlreadyExit).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptTelebet", e);
                throw new Exception(e.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptTelebetRollingResult> GetRptTelebetRolling(string pAgentCodeIn, string pYearMth, int? pTelbTranVe) {
            List<DataContext.SUNERP.ReportContext.GetRptTelebetRollingResult> _lst = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _lst = _dc.GetRptTelebetRolling(pAgentCodeIn, pYearMth, pTelbTranVe).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptTelebetRolling", e);
                throw new Exception(e.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptTelebetRollingSumByCageResult> GetRptTelebetRollingSumByCage(string pAgentCodeIn, string pYearMth, int? pTelbTranVe) {
            List<DataContext.SUNERP.ReportContext.GetRptTelebetRollingSumByCageResult> _lst = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _lst = _dc.GetRptTelebetRollingSumByCage(pAgentCodeIn, pYearMth, pTelbTranVe).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptTelebetRollingSumByCage", e);
                throw new Exception(e.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptTelebetWalletRemainAmountResult> GetRptTelebetWalletRemainAmountSCMv3(string pAgentCodeIn, string pCurrCode, decimal? pRatio, string pLineGrp) {
            List<DataContext.SUNERP.ReportContext.GetRptTelebetWalletRemainAmountResult> _lst = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _lst = _dc.GetRptTelebetWalletRemainAmount(pAgentCodeIn, pCurrCode, pRatio, pLineGrp).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptTelebetWalletRemainAmount", e);
                throw new Exception(e.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptTelebetTipsResult> GetRptTelebetTips(string pAgentCodeIn, string pCurrCode, System.DateTime? pFDate, System.DateTime? pTDate, string pLineGrp) {
            List<DataContext.SUNERP.ReportContext.GetRptTelebetTipsResult> _lst = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _lst = _dc.GetRptTelebetTips(pAgentCodeIn, pCurrCode, pFDate, pTDate, pLineGrp).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptTelebetTips", e);
                throw new Exception(e.Message);
            }
        }

        public List<GetRptAgentRemarkHisResult> GetRptAgentRemarkHis(string pLineGrp, string pAgentCodeIn, string pLocation, int pForCompNo, string pCrtDept, int pCompNo, int pImportance, DateTime? pExpireDatetime, DateTime? pFUpdDt, DateTime? pTUpdDt,
                                                               string pCrtByCName, string pUpdByCName, string pForFunc, string pStatus, string pAgentStatus, string pKeyWords, string pSort) {
            List<GetRptAgentRemarkHisResult> _lst = null;
            try {
                using (var _dc = new ReportDataContext(connectionString_rpt)) {
                    _lst = _dc.GetRptAgentRemarkHis(pLineGrp, pAgentCodeIn, pLocation, pForCompNo, pCrtDept, pCompNo, pImportance, pExpireDatetime, pFUpdDt, pTUpdDt, pCrtByCName, pUpdByCName, pForFunc, pStatus, pAgentStatus, pKeyWords, pSort).ToList();
                }
                return _lst;
            } catch (Exception e) {
                AcsUtils.WriteEvtLog("GetRptAgentRemarkHis", e);
                throw new Exception(e.Message);
            }
        }
        // 2019-07-12 OP#31598 Add 報表: 股東下線設定->操作日誌報表 
        public List<DataContext.SUNERP.ReportContext.GetRptAgentProfileLogResult> GetRptAgentProfileLog(string pAgentCodeIn, DateTime? pFDate, DateTime? pToDate, string pLogGroup) {
            List<DataContext.SUNERP.ReportContext.GetRptAgentProfileLogResult> _rtnList = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetRptAgentProfileLog(pFDate, pToDate, pLogGroup, pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptAgentProfileLog", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<WS_OPDB.GetRptOperateResult> GetRptOperate(WS_OPDB.GetRptOperateRt pRt) {
            List<WS_OPDB.GetRptOperateResult> _lst = new List<WS_OPDB.GetRptOperateResult>();
            WS_OPDB.OperateDbSoapClient _opDbs = new WS_OPDB.OperateDbSoapClient();
            string _msg = string.Empty;
            _lst = _opDbs.GetRptOperate(pRt, ref _msg).ToList();

            if (_msg == "OK" && _lst != null && _lst.Count() > 0) {
                List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
                //mLookUp
                _keyList = (from o in _lst
                            group o by o.wGameSite into g
                            select new OpTableCodeKeyModel() { wTableName = "mLookUp", wKey = g.Key }).ToList();

                //mAgent
                _keyList.AddRange(
                     (from o in _lst
                      group o by o.wAgentCodeIn into g
                      select new OpTableCodeKeyModel() { wTableName = "mAgent", wKey = g.Key }).ToList()
                    );

                //mUsr
                _keyList.AddRange(
                     (from o in _lst
                      group o by o.wUpdBy into g
                      select new OpTableCodeKeyModel() { wTableName = "mUsr", wKey = g.Key.ToString() }).ToList()
                    );


                //_valueRt.pOpTableKeyList = _keyList.ToArray();
                List<OP_GetValue_RptOperateResult> _valueList = OP_GetValue_RptOperate(_keyList, ref _msg).ToList();

                if (_msg == "OK") {
                    //mLookUp
                    _lst.ToList().ForEach(o => o.wGameSiteName = _valueList.Where(s => s.wKey == o.wGameSite && s.wTableName == "mLookUp").Select(c => c.wValueFirst).FirstOrDefault());
                    //mAgent
                    _lst.ToList().ForEach(o => o.wAgentCName = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueFirst).FirstOrDefault());
                    //mAgent
                    _lst.ToList().ForEach(o => o.wAgentCode_Display = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueSecond).FirstOrDefault());
                    //mAgent
                    _lst.ToList().ForEach(o => o.wAgentCode = _valueList.Where(s => s.wKey == o.wAgentCodeIn && s.wTableName == "mAgent").Select(c => c.wValueThird).FirstOrDefault());
                    //mUsr
                    _lst.ToList().ForEach(o => o.wUpdByCName = _valueList.Where(s => s.wKey == o.wUpdBy.ToString() && s.wTableName == "mUsr").Select(c => c.wValueFirst).FirstOrDefault());

                }

            }

            return _lst;
        }

        public string GetRptOperateGameSiteName(string pGameSite) {
            string _gameSiteCName = string.Empty;
            string _msg = string.Empty;
            List<OpTableCodeKeyModel> _keyList = new List<OpTableCodeKeyModel>();
            //mLookUp
            _keyList.Add(new OpTableCodeKeyModel() {
                wTableName = "mLookUp",
                wKey = pGameSite
            });

            List<OP_GetValue_RptOperateResult> _valueList = OP_GetValue_RptOperate(_keyList, ref _msg).ToList();

            if (_msg == "OK") {
                _gameSiteCName = _valueList.Where(s => s.wKey == pGameSite && s.wTableName == "mLookUp").Select(c => c.wValueFirst).FirstOrDefault();
            }
            return _gameSiteCName;
        }

        public List<OP_GetValue_RptOperateResult> OP_GetValue_RptOperate(List<OpTableCodeKeyModel> TableKeyList, ref string pMsg) {
            List<OP_GetValue_RptOperateResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    XElement _pXml;
                    string _pXmlStr = Transform.ToXML<OpTableCodeKeyModel>(TableKeyList).InnerXml;
                    _pXml = XElement.Parse(_pXmlStr);
                    _rtnList = _dc.OP_GetValue_RptOperate(_pXml).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("OP_GetValue_RptOperate", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //2019-10-10 OP#31166 Add 報表: MD報表->尊悅會升降級報表    
        public List<GetRptAgentAccTypeGUpDownLevelResult> GetRptAgentAccTypeGUpDownLevel(string pYearMth) {
            try {
                List<GetRptAgentAccTypeGUpDownLevelResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptAgentAccTypeGUpDownLevel(pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //2019-11-19 OP#34955報表--MD報表->尊悅卡（內部條件）報表  
        public List<DataContext.SUNERP.ReportContext.GetRptAgentAccTypeGInternalCondResult> GetRptAgentAccTypeGInternalCond(string pAgentCodeIn, string pSpecialAccountType, string pToYear, string pToMth) {
            try {
                List<DataContext.SUNERP.ReportContext.GetRptAgentAccTypeGInternalCondResult> _return = null;
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _return = _dc.GetRptAgentAccTypeGInternalCond(pAgentCodeIn, pSpecialAccountType, pToYear, pToMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptAgentAccTypeGInternalCond", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetLookUpByTypeByActiveResult> GetLookUpByTypeByActive(string pType, string pCode) {
            try {
                List<GetLookUpByTypeByActiveResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetLookUpByTypeByActive(pType, pCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetLookUpByTypeByActive", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDAgentDetailInfoResult> GetRptMDAgentDetailInfo(string pAgentCodeIn, string pIncludeInactiveAccount) {
            try {
                List<GetRptMDAgentDetailInfoResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptMDAgentDetailInfo(pAgentCodeIn, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDAgentDetailInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptBlackListTranLogResult> GetRptBlackListTranLog(DateTime? pFDate, DateTime? pToDate, string pAgentCodeIn, int pCompNo, string pLogTransferType) {
            List<DataContext.SUNERP.ReportContext.GetRptBlackListTranLogResult> _rtnList = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetRptBlackListTranLog(pFDate, pToDate, pAgentCodeIn, pCompNo, pLogTransferType).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptAgentProfileLog", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<DataContext.SUNERP.ReportContext.GetRptBlackListByFilterResult> GetVwBlackListByFilter(string pBlackListName, string pBlackListTransliterate, string pNationality, DateTime? pBeginBirthDate, DateTime? pEndBirthDate, string pIDTypeName, string pIDNo, string pBlackListType, DateTime? pProhibitBeginDate, DateTime? pProhibitEndDate) {
            List<DataContext.SUNERP.ReportContext.GetRptBlackListByFilterResult> _rtnList = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetRptBlackListByFilter(pBlackListName, pBlackListTransliterate, pNationality, pBeginBirthDate, pEndBirthDate, pIDTypeName, pIDNo, pBlackListType, pProhibitBeginDate, pProhibitEndDate).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptBlackListByFilter", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRollingCenterLstResult> GetRollingCenterLst(string pAgentCodeIn, string pLocation, int pCompNo, DateTime? pStartDate, DateTime? pEndDate, string pRefNo, char? pStatus,
                                                                char? pShowOutStanding, int pPageSize, int pPageNum, string pCurrCode, string pRefTranNo, string pSort) {
            try {
                List<GetRollingCenterLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRollingCenterLst(pAgentCodeIn, pLocation, pCompNo, pStartDate, pEndDate, pRefNo, pStatus,
                                                      pShowOutStanding, pPageSize, pPageNum, pCurrCode, pRefTranNo, 0, "", pSort).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public Dictionary<string, List<GetRollingCenterDetailsLstResult>> GetRollingCenterDetailsLst(List<RollingCentreGuidModel> pGuidBatchList) {
            try {
                Dictionary<string, List<GetRollingCenterDetailsLstResult>> _return = null;
                XElement pXML = null;
                string _pXMLStr = Transform.ToXML<RollingCentreGuidModel>(pGuidBatchList).InnerXml;
                pXML = XElement.Parse(_pXMLStr);
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRollingCenterDetailsLst(pXML).GroupBy(r => r.wBatchGuid).ToDictionary(r => r.Key, r => r.ToList());
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptMDV4CreditControlExtSummaryResult> GetRptMDV4CreditControlExtSummary(string pAgentCodeIn) {
            List<DataContext.SUNERP.ReportContext.GetRptMDV4CreditControlExtSummaryResult> _rtnList = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4CreditControlExtSummary(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4CreditControlExtSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptAccTypeWillUpDnResult> GetRptAccTypeWillUpDn(string pAgentCodeIn, DateTime? pDate, string pSearchType, string pIncludeInactiveAgent) {
            try {
                List<GetRptAccTypeWillUpDnResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    int _timeout = _dc.CommandTimeout;
                    //尊華會將升級&維持身份報表->實時計算會籍， 時間會比較久， 所以更改CommandTimeout時間 
                    _dc.CommandTimeout = 20 * 60;
                    _return = _dc.GetRptAccTypeWillUpDn(pAgentCodeIn, pDate, pSearchType, pIncludeInactiveAgent).ToList();
                    _dc.CommandTimeout = _timeout;
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptAccTypeWillUpDn", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.SUNERP.ReportContext.GetRptMDV4AgentProgramRecordResult> GetRptMDV4AgentProgramRecord(string pAgentCodeIn) {
            List<DataContext.SUNERP.ReportContext.GetRptMDV4AgentProgramRecordResult> _rtnList = null;
            try {
                using (var _dc = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4AgentProgramRecord(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4AgentProgramRecord", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDAgentLossRecoverResult> GetRptMDAgentLossRecover(string pStatus, string pAccountType, DateTime? pStartDate, DateTime? pEndDate) {
            List<GetRptMDAgentLossRecoverResult> _rtnList = null;
            try {
                using (var _dc = new ReportDataContext(connectionString)) {
                    _rtnList = _dc.GetRptMDAgentLossRecover(pStatus, pAccountType, pStartDate, pEndDate).ToList();
                }
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDV5AgentContributionResult> GetRptMDV5AgentContribution(string pAgentCodeIn) {
            List<GetRptMDV5AgentContributionResult> _rtnList = null;
            try {
                using (var _dc = new ReportDataContext(SUNERP_WarehouseConnectionString)) {
                    _rtnList = _dc.GetRptMDV5AgentContribution(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV5AgentContribution", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDV5AgentCumulativePerformanceResult> GetRptMDV5AgentCumulativePerformance(string pAgentCodeIn) {
            List<GetRptMDV5AgentCumulativePerformanceResult> _rtnList = null;
            try {
                using (var _dc = new ReportDataContext(SUNERP_WarehouseConnectionString)) {
                    _rtnList = _dc.GetRptMDV5AgentCumulativePerformance(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV5AgentCumulativePerformance", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_AgentDividendResult> SetProcessAgentContributionCurrMth_AgentDividend(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_AgentDividendResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_AgentDividend(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;

            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_AgentDividend", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_CHIOU_OutStandingResult> SetProcessAgentContributionCurrMth_CHIOU_OutStanding(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_CHIOU_OutStandingResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_CHIOU_OutStanding(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_CHIOU_OutStanding", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_CommRewardResult> SetProcessAgentContributionCurrMth_CommReward(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_CommRewardResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_CommReward(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_CommReward", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_GiftResult> SetProcessAgentContributionCurrMth_Gift(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_GiftResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_Gift(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_Gift", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_InterestResult> SetProcessAgentContributionCurrMth_Interest(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_InterestResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_Interest(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_Interest", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_IOU_OutStandingResult> SetProcessAgentContributionCurrMth_IOU_OutStanding(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_IOU_OutStandingResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_IOU_OutStanding(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_IOU_OutStanding", _ex);
                throw new Exception(_ex.Message);
            }
        }



        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_MonthlyInterestResult> SetProcessAgentContributionCurrMth_MonthlyInterest(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_MonthlyInterestResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_MonthlyInterest(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_MonthlyInterest", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_PenaltyResult> SetProcessAgentContributionCurrMth_Penalty(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_PenaltyResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_Penalty(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_Penalty", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_SettleTranResult> SetProcessAgentContributionCurrMth_SettleTran(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_SettleTranResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_SettleTran(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_SettleTran", _ex);
                throw new Exception(_ex.Message);
            }
        }




        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_SettleTranInstantResult> SetProcessAgentContributionCurrMth_SettleTranInstant(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_SettleTranInstantResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_SettleTranInstant(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_SettleTranInstant", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_WinLossResult> SetProcessAgentContributionCurrMth_WinLoss(string pAgentCodeIn) {
            List<RollsMary.Data.DataContext.SUNERP.ReportContext.SetProcessAgentContributionCurrMth_WinLossResult> _rtnList = null;
            int? ErrCode = 0;
            string ErrMsg = "";

            try {
                using (var _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERP_WarehouseConnectionString)) {

                    _rtnList = _dc.SetProcessAgentContributionCurrMth_WinLoss(pAgentCodeIn, 10, ref ErrCode, ref ErrMsg).ToList();

                }
                if (AcsUtils.IsOutputMessageOK(ErrMsg, ErrCode)) {
                    ErrMsg = "OK";
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessAgentContributionCurrMth_WinLoss", _ex);
                throw new Exception(_ex.Message);
            }
        }




        public List<GetPersonalPerformanceResult> GetPersonalPerformance(string pAgentCodeIn) {
            try {
                List<GetPersonalPerformanceResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetPersonalPerformance(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<RollsMary.Data.DataContext.SUNERP.ReportContext.GetRptProgramCentreSettleResult> GetRptProgramCentreSettle(string pRefNo, DateTime? pFDate, DateTime? pTDate, DateTime? pSettleFDate, DateTime? pSettleTDate, string pAgentCodeIn) {
            try {
                List<RollsMary.Data.DataContext.SUNERP.ReportContext.GetRptProgramCentreSettleResult> _return = null;
                using (RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext _dc = new RollsMary.Data.DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _return = _dc.GetRptProgramCentreSettle(pRefNo, pFDate, pTDate, pSettleFDate, pSettleTDate, pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptChipTranONResult
        public List<GetRptChipTranONResult> GetRptChipTranON(string pAgentCodeIn, string pDepositor, int pCompNo, string pCageCodeIn, DateTime? pFDateTime, DateTime? pTDateTime, string pType) {
            try {
                List<GetRptChipTranONResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptChipTranON(pAgentCodeIn, pDepositor, pCompNo, pCageCodeIn, pFDateTime, pTDateTime, pType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetChipTrandDiscountChipResult
        public List<GetRpteChipTranDiscountChipResult> GetRpteChipTranDiscountChip(string pAgentCodeIn, string pAgentCName, string pDepositor, int pCompNo, string pCageCodeIn, DateTime? pFDateTime, DateTime? pTDateTime,  string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRpteChipTranDiscountChipResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRpteChipTranDiscountChip(pAgentCodeIn, pAgentCName, pDepositor, pCompNo, pCageCodeIn, pFDateTime, pTDateTime, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


    }

}
