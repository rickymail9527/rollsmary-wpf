using AcsFabric.Data.Helper;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.RequestModels.Report;
using RollsMary.Share;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos {

    public partial class ReportInfo {

        public string GetRptCurrShiftYearMth() {
            string _yearMth = null;
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                _spDbCtx.GetCurrShiftYearMth(ref _yearMth);
            }
            return _yearMth;
        }

        //add
        public List<GetCustWinLossTranByCompResult> GetVwCustWinLossTranByComp(string pLocation, string pLocationGrp, int pCompNo, string pCageCodeIn, string pLineGrp) {
            try {
                List<GetCustWinLossTranByCompResult> _lst = null;
                string _wPlaceExcludeLineGrp = GetPlaceExcludeLineGrp(pLineGrp, "", pCompNo, pCageCodeIn);
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    //_lst = _db.GetCustWinLossTranByComp(pCompNo, pLocation, pLineGrp, _wPlaceExcludeLineGrp, pLocationGrp).ToList();//sp被改了暫時後面date傳null
                    _lst = _db.GetCustWinLossTranByComp(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pLineGrp, _wPlaceExcludeLineGrp, null, "", int.MaxValue, 1).ToList();

                }
                return _lst;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public string GetPlaceExcludeLineGrp(string pLineGrp, string pYearMth, int pCompNo, string pCageCodeIn) {
            try {
                string _placeExcludeLineGrp = "";
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _placeExcludeLineGrp = _db.GetPlaceExcludeLineGrp(pCompNo, pCageCodeIn, pLineGrp, pYearMth).FirstOrDefault().wPlaceExcludeLineGrp;
                }
                return _placeExcludeLineGrp;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<spqCheckMthEndCommBalResult> GetCheckMthEndCommBal(string pYearMth, string pRateCheckList, string pLineGrp, string pLocationGrp, string pIsTryRun) {
            try {
                List<spqCheckMthEndCommBalResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.spqCheckMthEndCommBal(0, pYearMth, "Y", "Y", pRateCheckList, pLineGrp, pLocationGrp, pIsTryRun, "Y").ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptOutstandingCommResult> GetRptOutstandingComm(string pFmYearMth, string pToYearMth, string pAgentCodeIn, string pLineGrp, string pLocationGrp, string pIncludeInactiveAccount) {
            try {
                List<GetRptOutstandingCommResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptOutstandingComm(pFmYearMth, pToYearMth, pAgentCodeIn, pLineGrp, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<DataContext.ReportContext.GetCounterBalResult> GetCounterBal(string pType, int? pCompNo, string bCageCodeIn, string pDate, string pShift,
             string pCounter, string pTranNo, decimal? pNNChip_Cur, decimal? pNNChip_Safes, decimal? pCChip_Cur, decimal? pCChip_Safes, decimal? pCompCapital, decimal? pCompCapital_Lend,
             decimal? pStoreChip_Lend, decimal? pCash, decimal? pCheque, decimal? pIOU, string pLineGrp) {
            DateTime _date = DateTime.Now.Date;
            //DateTime.TryParse(pDate, out _date);
            try {
                List<DataContext.ReportContext.GetCounterBalResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetCounterBal(pType, pCompNo, bCageCodeIn, _date, pShift, pCounter, pTranNo, pNNChip_Cur, pNNChip_Safes, pCChip_Cur, pCChip_Safes,
                            pCompCapital, pCompCapital_Lend, pStoreChip_Lend, pCash, pCheque, pIOU, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCreditTranResult> GetCreditTranReport(string pAgentCodeIn, string pIncludeAll, decimal? puCredit, decimal? puCreditShare, decimal? pShareCredit, decimal? pMthInt,
                         int pCompNo, string pType, string pLineGrp, decimal? pCashLoan, decimal? pYellowCredit, decimal? pForeignCredit, decimal? pPokerCredit, string pIncludeDownLine, string pDirectCreditAcc,
                         string pIsLvl2Credit, string pSearchType, DateTime? pFDate, DateTime? pTDate, decimal? pForeignCapital, string pDisplayInactiveAccount, string pDeductFreezeM, string pNoBadDebts) {
            try {
                List<GetRptCreditTranResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptCreditTran(pAgentCodeIn, pIncludeAll, puCredit, puCreditShare, pShareCredit, pMthInt, pCompNo, pType, pLineGrp, pCashLoan,
                                 pYellowCredit, pForeignCredit, pPokerCredit, pIncludeDownLine, pDirectCreditAcc, pIsLvl2Credit, pSearchType, pFDate, pTDate, pForeignCapital, pDisplayInactiveAccount, pDeductFreezeM, pNoBadDebts).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCreditIsDirectAccExpireResult> GetRptCreditIsDirectAccExpire(DateTime? pFDate, DateTime? pTDate, string pYearMth, string pIncludeAll, string pDirectCreditAcc, string pDisplayInactiveAccount, string pNoBadDebts, string pLineGrp) {
            try {
                List<GetRptCreditIsDirectAccExpireResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptCreditIsDirectAccExpire(pFDate, pTDate, pYearMth, pIncludeAll, pDirectCreditAcc, pDisplayInactiveAccount, pNoBadDebts, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptAgentExpNoRollingLstResult
        public List<GetRptAgentExpNoRollingLstResult> GetAgentExpenseWithoutRollingList(string pLocation, string pLocationGrp, int pCompNo, string pCageCodeIn, string pYearMth, string pLineGrp, DateTime pDateTime) {
            try {
                List<GetRptAgentExpNoRollingLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgentExpNoRollingLst(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pYearMth, pLineGrp, pDateTime).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptAgentFirstCheckInInfoResult
        public List<GetRptAgentFirstCheckInInfoResult> GetAgentFirstCheckInInfo(decimal pCapitalAmt, string pShareGrp, string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pSearchType, string pLineGrp) {
            try {
                List<GetRptAgentFirstCheckInInfoResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgentFirstCheckInInfo(pCapitalAmt, pShareGrp, pAgentCodeIn, pFDate, pTDate, pSearchType, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetAgentInfoResult
        public List<GetRptAgentInfoResult> GetAgentInfo(DateTime? pFCreateDate, DateTime? pTCreateDate, string pLineGrp, string pAgentCodeIn, string pIncludeAll, string pStoreNegative, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptAgentInfoResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgentInfo(pFCreateDate, pTCreateDate, pLineGrp, pAgentCodeIn, pIncludeAll, pStoreNegative, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptAgentLevelInfoResult
        public List<GetRptAgentLevelInfoResult> GetRptAgentLevelInfo(DateTime? pFCreateDate, DateTime? pTCreateDate, string pLineGrp, string pAgentCodeIn, string pIncludeAll, int pCompNo, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptAgentLevelInfoResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgentLevelInfo(pFCreateDate, pTCreateDate, pLineGrp, pAgentCodeIn, pIncludeAll, pCompNo, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAgentNegativeStoreResult> GetRptAgentNegativeStore(DateTime? pFCreateDate, DateTime? pTCreateDate, string pLineGrp, string pAgentCodeIn, string pIncludeAll, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptAgentNegativeStoreResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgentNegativeStore(pFCreateDate, pTCreateDate, pLineGrp, pAgentCodeIn, pIncludeAll, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptAgentLevelListResult
        public List<GetRptAgentLevelListResult> GetAgentLeveList(string pAgentCodeIn, string pLineGrp, string pMonth, string pYear) {
            try {
                List<GetRptAgentLevelListResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgentLevelList(pAgentCodeIn, pYear, pMonth, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptAgWLYearMthResult
        public List<GetRptAgWLYearMthResult> GetAgWLYearMth(string pLocation, string pLocationGrp, int pCompNo, string pCageCodeIn, string pAgentCodeIn, string pYearMth, string pLineGrp, string pIncludeInactiveAccount = "Y", string pWithHiddenPlay = "N") {
            try {
                List<GetRptAgWLYearMthResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgWLYearMth(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pAgentCodeIn, pYearMth, pLineGrp, pIncludeInactiveAccount, pWithHiddenPlay).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //spqGetBFControlLstResult
        public List<GetBFControlLstResult> GetBFControlLst(string pAgentCodeIn, string pItemGrp, int pAssignedCompNo, char pIsMgr, char pRecType) {
            try {
                List<GetBFControlLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetBFControlLst(pRecType, pAgentCodeIn, pItemGrp, pAssignedCompNo, pIsMgr).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptCRM30Result
        public List<GetRptCRM30Result> GetCRM30Report(string pAPIName, int? pCompNo, string pCageCodeIn, string pAgentCodeIn, DateTime? pFromDate, DateTime? pToDate, string pYearMth, string pYear,
            string pSeason, decimal? pCreditAmt, int pPageNo, string pLineGrp) {
            try {
                List<GetRptCRM30Result> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptCRM30(pAPIName, pCompNo, pCageCodeIn, pAgentCodeIn, pFromDate, pToDate, pYearMth, pYear, pSeason, "", pCreditAmt, pPageNo, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //spqGetExpenseBFResult
        public List<GetRptExpenseBFResult> GetExpenseBF(string pLocation, string pLocationGrp, int pCompNo, string pAgentCodeIn, string pYear, string pMonth, string pShowSettle,
                                                 string pShowCurrent, string pLineGrp, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptExpenseBFResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptExpenseBF(pLocation, pLocationGrp, pCompNo, pAgentCodeIn, pYear, pMonth, pShowSettle, pShowCurrent, pLineGrp, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetFoodDrinkBFResult
        public List<GetRptFoodDrinkBFResult> GetFoodDrinkBF(int pCompNo, string pCageCodeIn, string pAgentCodeIn, string pYear, string pMonth, string pExpirePeriod, string pShowSettle,
                                             string pShowCurrent, string pLineGrp, string pLocationGrp, string pIsSHRMode, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptFoodDrinkBFResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptFoodDrinkBF(pCompNo, pCageCodeIn, pAgentCodeIn, pYear, pMonth, pExpirePeriod, pShowSettle, pShowCurrent, pLineGrp, pLocationGrp, pIsSHRMode, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        //2020-01-22 OP#42165 [新會籍] 行程積分  Add 報表:食津累數報表->行程積分報表 ExRptTripPoint
        public List<GetRptTripPointResult> GetRptTripPoint(string pAgentCodeIn, string pYear, string pMonth, string pCurrCode) {
            try {
                List<GetRptTripPointResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptTripPoint(pAgentCodeIn, pYear, pMonth, pCurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        //GetRptMembershipComplexResult 會籍部綜合報表        
        public List<GetRptMembershipComplexResult> GetRptMembershipComplex(string pYearMth, string pAgentCodeIn, string pLineGrp, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptMembershipComplexResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _db.CommandTimeout = 10 * 60;
                    _return = _db.GetRptMembershipComplex(pAgentCodeIn, pYearMth, pLineGrp, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptMembershipResult 會籍部報表        
        public List<DataContext.SUNERP.ReportContext.GetRptMembershipResult> GetRptMembership(string pAgentCodeIn, string pMembershipCard, string pInlucdeAgentType_Company, string pInlucdeAgentType_Oversea, string pInlucdeAgentType_Sleep_A, string pInlucdeAgentType_Sleep_G, string pInlucdeAgentType_Notype, string pInlucdeAgentType_Expense, string pHighDeposit, DateTime? pCreateDateFm, DateTime? pCreateDateTo, string pLineGrp) {
            try {
                List<DataContext.SUNERP.ReportContext.GetRptMembershipResult> _return = null;
                using (DataContext.SUNERP.ReportContext.ReportDataContext _db = new DataContext.SUNERP.ReportContext.ReportDataContext(SUNERPconnectionString_rpt)) {
                    _db.CommandTimeout = 10 * 60;
                    _return = _db.GetRptMembership(pAgentCodeIn, pMembershipCard, pInlucdeAgentType_Company, pInlucdeAgentType_Oversea, pInlucdeAgentType_Sleep_A, pInlucdeAgentType_Sleep_G, pInlucdeAgentType_Notype, pInlucdeAgentType_Expense, pHighDeposit, pCreateDateFm, pCreateDateTo, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        //GetRptMonthTotalPointResult 月結總積分        
        public List<GetRptMonthTotalPointResult> GetRptMonthTotalPoint(string pYearMth) {
            try {
                List<GetRptMonthTotalPointResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _db.CommandTimeout = 10 * 60;
                    _return = _db.GetRptMonthTotalPoint(pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //spqGetHaveStoreChipNotRollingByHourResult
        public List<GetHaveStoreChipNotRollingByHourResult> GetHaveStoreChipNotRollingByHour(int pCompNo, string bCageCodeIn, string pFAgentCode, string pTAgentCode, int pHour, string pLineGrp) {
            try {
                List<GetHaveStoreChipNotRollingByHourResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetHaveStoreChipNotRollingByHour(pCompNo, bCageCodeIn, pFAgentCode, pTAgentCode, pHour, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //spqGetIOUPenalty_DtlResult
        public List<GetRptIOUPenalty_DtlResult> GetRptIOUPenalty_Dtl(int pCompMainNo, int pCompNo, string pAgentCodeIn, string pRefNo, DateTime? pGenerateDate,
                             string pYearMth, DateTime? pStartDate, DateTime? pCutOffDate, string pLineGrp, string pShowDisable, string pShowRemainPenalty, string pShowLineGrp,
                             string pPreview, long? pUpdBy) {
            try {
                List<GetRptIOUPenalty_DtlResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptIOUPenalty_Dtl(pCompMainNo, pCompNo, pAgentCodeIn, pRefNo, pGenerateDate, pYearMth,
                                                        pStartDate, pCutOffDate, pLineGrp, pShowDisable, pShowRemainPenalty, pShowLineGrp, pPreview, pUpdBy).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetIOUPenaltyStatusResult
        public List<GetRptIOUPenaltyStatusResult> GetIOUPenaltyStatus(string pAgentCodeIn, string pYear, string pMonth,
                                                                              string pShowSettle, string pLineGrp, string pShowLineGrp, string pPenaltyType, string pShowSubLevel, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptIOUPenaltyStatusResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptIOUPenaltyStatus(pAgentCodeIn, pYear, pMonth, pShowSettle, pLineGrp, pShowLineGrp, pPenaltyType, pShowSubLevel, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptSplitIOUPenaltyStatus
        public List<GetRptSplitIOUPenaltyStatusResult> GetRptSplitIOUPenaltyStatus(string pAgentCodeIn, string pYear, string pMonth, DateTime? pFromDate, DateTime? pToDate, DateTime? pCutOffDate, string pShowPenaltyOpt,
                                                                              string pLineGrp, string pShowLineGrp, string pMType, string pShowSubLevel, string pIsShowRtn, string pIncludeInactiveAccount, string pPreviewSettle) {
            try {
                List<GetRptSplitIOUPenaltyStatusResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptSplitIOUPenaltyStatus(pAgentCodeIn, pYear, pMonth, pFromDate, pToDate, pCutOffDate, pShowPenaltyOpt, pLineGrp, pShowLineGrp, pMType, pShowSubLevel, pIsShowRtn, pIncludeInactiveAccount, pPreviewSettle).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptFreezePenaltyStatus
        public List<GetRptFreezePenaltyStatusResult> GetRptFreezePenaltyStatus(string pAgentCodeIn, string pYear, string pMonth,
                                                            string pLineGrp, string pShowLineGrp, string pPenaltyType, string pShowSubLevel, DateTime? pCutOffDate, string pUsePeriod, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptFreezePenaltyStatusResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptFreezePenaltyStatus(pAgentCodeIn, pYear, pMonth, pLineGrp, pShowLineGrp, pPenaltyType, pShowSubLevel, pCutOffDate, pUsePeriod, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //__wcf.GetIOUWarnList
        public List<GetIOUWarnListResult> GetIOUWarnList(string pAgentCodeIn, string pTranType, string pShowSubLevel, string pShowOverDue, DateTime? pCutOffDate, String pShowLevel,
                                                             string pShowLineGrp, int? pOverDueDays, string pLineGrp, string pGenSMS, long? pUpdBy, string pMType) {
            try {
                List<GetIOUWarnListResult> _return = null;
                List<GetSpecialIOUWarnListResult> _sList = null;
                List<GetIOUWarnListCHResult> _rtnListCH = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    //_db.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    if (pMType == "Y" || pMType == "F") { //營運, 海外
                        if (pGenSMS == "Y") {
                            _sList = _db.GetSpecialIOUWarnList(pAgentCodeIn, pTranType, pShowSubLevel, pShowOverDue, pCutOffDate, pShowLevel, pShowLineGrp, pOverDueDays,
                                                                                                  pLineGrp, pGenSMS, pUpdBy, pMType).ToList();
                        } else {
                            _sList = _db.GetSpecialIOUWarnList(pAgentCodeIn, pTranType, pShowSubLevel, pShowOverDue, pCutOffDate, pShowLevel, pShowLineGrp, pOverDueDays,
                                                                                                  pLineGrp, pGenSMS, pUpdBy, pMType).ToList();
                        }

                        _return = new List<GetIOUWarnListResult>();
                        foreach (var item in _sList) {
                            _return.Add(item.CastWithPropertyNames<GetIOUWarnListResult>());
                        }
                    } else if (pMType == "CH") {   //個人
                        _rtnListCH = _db.GetIOUWarnListCH(pAgentCodeIn, pTranType, pShowSubLevel, pShowOverDue, pCutOffDate, pShowLevel, pShowLineGrp, pOverDueDays,
                                                                                                  pLineGrp, pGenSMS, pUpdBy).ToList();
                        _return = new List<GetIOUWarnListResult>();
                        foreach (var item in _rtnListCH) {
                            _return.Add(item.CastWithPropertyNames<GetIOUWarnListResult>());
                        }
                    } else { // 普通IOU
                        if (pGenSMS == "Y") {
                            _return = _db.GetIOUWarnList(pAgentCodeIn, pTranType, pShowSubLevel, pShowOverDue, pCutOffDate, pShowLevel, pShowLineGrp, pOverDueDays,
                                                                                                  pLineGrp, pGenSMS, pUpdBy).ToList();
                        } else {
                            _return = _db.GetIOUWarnList(pAgentCodeIn, pTranType, pShowSubLevel, pShowOverDue, pCutOffDate, pShowLevel, pShowLineGrp, pOverDueDays,
                                                                                                  pLineGrp, pGenSMS, pUpdBy).ToList();
                        }
                    }
                    return _return;
                }
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetMarkerListResult
        public List<GetRptMarkerListResult> GetMarkerList(string pAgentCodeIn, string pCompNo, string pCageCodeIn, string pRefNo, string pShowSubLevel, string pLineGrp, string pShowOverDueOnly,
                                                           DateTime? pCutOffDate, string pShowLineGrp, string pIncludeOthLineGrp, string pType, string pIOUSource, string pLang, string pIncludeInactiveAccount = "Y", string pIncludeShareS2 = "N") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptMarkerListResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMarkerList(pAgentCodeIn, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pRefNo, pShowOverDueOnly, pCutOffDate, pShowLineGrp, pIncludeOthLineGrp, pLineGrp, pType, pIOUSource, pLang, pIncludeInactiveAccount, pIncludeShareS2).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetMarkerListTran2Result
        public List<GetRptMarkerListTranResult> GetMakrerListTran2(string pAgentCodeIn, string pCompNo, string pCageCodeIn,
            DateTime? pFDate, DateTime? pTDate, string pRefNo, string pShowSubLevel, string pLineGrp, string pType, string pIOUSource, string pLang, string pIncludeInactiveAccount = "Y") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptMarkerListTranResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMarkerListTran(pAgentCodeIn, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pFDate, pTDate, pRefNo, pLineGrp, pType, pIOUSource, pLang, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptMarkerResult
        public List<GetRptMarkerResult> GetMarkerReport(string pAgentCodeIn, string pIOUType, string pTranType, string pShowSubLevel, string pCompNo, string pCageCodeIn, string pRefNo, DateTime? pDate,
                                     string pShift, string pLineGrp, string pShowLevel, string pShowOverDueOnly, string pShowLineGrp, string pIncludeOthLineGrp, int? pOverDueDays, string pType, string pIOUSource, string pLang = "zh-TW", string pIncludeInactiveAccount = "Y") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptMarkerResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMarker(pAgentCodeIn, pIOUType, pTranType, pShowSubLevel, pShowOverDueOnly, _XMLCompNo, _XMLCageCodeIn,
                        pRefNo, pDate, pShift, pShowLevel, pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, pLineGrp, pType, pIOUSource, pLang, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetMarkerReturnTypeLstResult
        public List<GetRptMarkerReturnTypeLstResult> GetMarkerReturnTypeList(string pAgentCodeIn, string pShowSubLevel, string pCompNo, string pCageCodeIn, DateTime? pFDate, DateTime? pTDate, string pRefNo,
                                 string pReturnType, string pUseCurDateTimeFilter, string pLineGrp, string pType, string pMarkerType, DateTime pSettleDate, string pIOUSource, string pLang, string pIncludeNonSettle, string pIncludeInactiveAccount = "Y") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptMarkerReturnTypeLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMarkerReturnTypeLst(pAgentCodeIn, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pFDate, pTDate, pRefNo, pReturnType, pUseCurDateTimeFilter, pLineGrp, pType, pMarkerType, pSettleDate, pIOUSource, pLang, pIncludeNonSettle, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetMarkerTran2Result
        public List<GetRptMarkerTranResult> GetMarkerTran2(string pAgentCodeIn, string pShowSubLevel, string pCompNo, string pCageCodeIn, DateTime? pFDate, DateTime? pTDate, string pIOUGroup, string pRefNo,
            string pLineGrp, string pType, string pIOUSource, string pLang = "zh-TW", string pIncludeInactiveAccount = "Y") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptMarkerTranResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMarkerTran(pAgentCodeIn, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pFDate, pTDate, pIOUGroup, pRefNo, pLineGrp, pType, pIOUSource, pLang, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptMarker_Report
        public List<GetRptMarker_ReportResult> GetMarker_Report(string pAgentCodeIn, string pIOUType, string pTranType, string pShowSubLevel, string pCompNo, string pCageCodeIn, string pRefNo, DateTime? pDate,
                                     string pShift, string pLineGrp, string pShowLevel, string pShowOverDueOnly, string pShowLineGrp, string pIncludeOthLineGrp, int? pOverDueDays, string pType, string pLang) {
            try {
                List<GetRptMarker_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMarker_Report(pAgentCodeIn, pIOUType, pTranType, pShowSubLevel, pShowOverDueOnly, pCompNo, pCageCodeIn, pRefNo, pDate, pShift, pShowLevel,
                                                    pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, pLineGrp, pType, pLang).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //spqGetMthAccTypeUpDnResult
        public List<GetMthAccTypeUpDnResult> GetMthAccTypeUpDn(string pFAgentCode, string pTAgentCode, DateTime? pFDate, DateTime? pTDate, string pStatus, string pLineGrp, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetMthAccTypeUpDnResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetMthAccTypeUpDn(pFAgentCode, pTAgentCode, pFDate, pTDate, pStatus, pLineGrp, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        //spqGetGetRptHighDepositAgentLstResult
        public List<GetRptHighDepositAgentLstResult> GetRptHighDepositAgentLst(string pAgentCodeIn) {
            try {
                List<GetRptHighDepositAgentLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptHighDepositAgentLst(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //spqGetMthEndInfoResult
        public List<SetMthEndInfoResult> GetMthEndInfo(int? pCompNo, string pYearMonth, string pAgentCodeIn, string pLineGrp, string pTranType, string pIsSummary, string pCreateRec,
            string pTryRunMode, string pLocationGrp, decimal? pGlobalPointFxRate, decimal? pFxRate_ForeignToHKD, Int64 pUpdBy, string pCurrFxRateLst) {
            int _compNo = Convert.ToInt16(pCompNo);
            int? _rtnCode = null;
            string _errMessage = string.Empty;
            List<SetMthEndInfoResult> _rtnList = new List<SetMthEndInfoResult>();

            pCurrFxRateLst = (pCurrFxRateLst == "") ? null : pCurrFxRateLst;
            try {
                System.Xml.Linq.XElement pXml = null;
                if (!string.IsNullOrWhiteSpace(pCurrFxRateLst)) {
                    // try parse string to xml
                    try {
                        pXml = System.Xml.Linq.XElement.Parse(pCurrFxRateLst);
                    } catch (Exception _ex) {
                        pXml = null;
                        throw new Exception(_ex.Message);
                    }
                }
                if (pCreateRec == "Y") {
                    //Rollex.DataDomain.SubmitJobAction _action = new DataDomain.SubmitJobAction(__ConnectionString);
                    //Rollex.DataDomain.Models.GetMthEndInfoSubmitJobModel _model = new DataDomain.Models.GetMthEndInfoSubmitJobModel();
                    //_model.pCompNo = pCompNo;
                    //_model.pYearMth = pYearMonth;
                    //_model.pAgentCodeIn = pAgentCodeIn;
                    //_model.pLineGrp = pLineGrp;
                    //_model.pTranType = pTranType;
                    //_model.pIsSummary = pIsSummary;
                    //_model.pCreateRec = pCreateRec;
                    //_model.pTryRunMode = pTryRunMode;
                    //_model.pLocationGrp = pLocationGrp;
                    //_model.pGlobalPointFxRate = pGlobalPointFxRate;
                    //_model.pFxRate_ForeignToHKD = pFxRate_ForeignToHKD;
                    //_model.pCurrFxRateLst = pCurrFxRateLst;
                    //_model.pUpdBy = pUpdBy;
                    //_action.Run<Rollex.DataDomain.Models.GetMthEndInfoSubmitJobModel>(_model, "spqGetMthEndInfo");
                    using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                        _db.SetMthEndInfo(pCompNo, pYearMonth, pAgentCodeIn, pLineGrp, pTranType, pIsSummary, pCreateRec, pTryRunMode, pLocationGrp, pGlobalPointFxRate, pFxRate_ForeignToHKD,
                            pXml, pUpdBy, ref _rtnCode, ref _errMessage);
                    }
                } else {
                    // run this because some time have error when run spqGetCommRate inside the sp spqGetMthEndInfo
                    // but if run spqGetCommRate first, it can prevent the error
                    //List<spqGetCommRateResult> _temp = this.ObjectContext.spqGetCommRate(pCompNo, "200101", "000", "000", "N").ToList();
                    //Add_ErrorLog(_compNo, _compNo, "spqGetMthEndInfo", "pYearMth:" + pYearMonth + " ,pAgentCodeIn:" + pAgentCodeIn + " ,pLineGrp:" + pLineGrp +
                    //             " ,pTranType:"+pTranType+" ,pIsSummary:"+pIsSummary+" ,pCreateRec:"+pCreateRec);
                    using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                        _rtnList = _db.SetMthEndInfo(pCompNo, pYearMonth, pAgentCodeIn, pLineGrp, pTranType, pIsSummary, pCreateRec, pTryRunMode, pLocationGrp, pGlobalPointFxRate,
                            pFxRate_ForeignToHKD, pXml, pUpdBy, ref _rtnCode, ref _errMessage).ToList();
                    }
                    if (_rtnCode != null) {
                        if (_rtnCode.Value.ToString() != "0")
                            throw new Exception(_errMessage.ToString());
                    }
                }
            } catch (Exception ex) {
                if (_errMessage is string && _errMessage.ToString() != "") {
                    string _errMessageStr = (_errMessage.ToString() != "") ? _errMessage.ToString() : "SP No Return";
                    throw new Exception(_errMessageStr);
                } else {
                    throw ex;
                }
            }
            // * 
            return _rtnList;                                                    //check
        }

        //spqGetMthEndRpt
        public List<GetRptMthEndResult> GetMthEndRptHeader(int? pCompNo, string pCageCodeIn, string pYearMonth, string pAgentCodeIn, string pLingGrp, string pIsSHRMode, string pLocationGrp, string pTryRunMode) {
            try {
                List<GetRptMthEndResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMthEnd(pCompNo, pCageCodeIn, pYearMonth, pAgentCodeIn, pLingGrp, "H", pIsSHRMode, pLocationGrp, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //spqGetRollChkSumResult
        public List<GetRollChkSumResult> GetRollChkSum(string pAgentCodeIn, string pYearMth) {
            try {
                string pYear = "";
                string pMonth = "";
                if (pYearMth.Length == 6) {
                    pYear = pYearMth.Substring(0, 4);
                    pMonth = pYearMth.Substring(4, 2);
                }
                List<GetRollChkSumResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRollChkSum(pAgentCodeIn, pYear, pMonth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptRollingLstDtlResult
        public List<GetRptRollingLstDtlResult> GetRollingListDtl(string pAgentCodeIn, string pShowSubLevel, string pCompNo, string pCageCodeIn, DateTime? pShiftDate, string pShift, DateTime? pFDate,
            DateTime? pTDate, string pIncludeOthLineGrp, string pYearMth, string pLineGrp, string pGroupByCardCode, string pShowTour, string pRtnCur, string pLocationGrp, string pChipType,
            string pChipCode, string pCurrCode, string pPlayType, string pCustType, string pAgentCodeIn_CompRelate, string pLang, string pIncludeInactiveAccount = "Y", string pIsExcludePropsChipAcctRolling = "N", string pIncludeProgramRolling = "N", string pWithHiddenPlay = "N") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));


                List<GetRptRollingLstDtlResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptRollingLstDtl(pAgentCodeIn, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pShiftDate, pShift, pFDate, pTDate, pIncludeOthLineGrp, pYearMth, pLineGrp, pGroupByCardCode,
                        pShowTour, pRtnCur, pLocationGrp, pChipType, pChipCode, pCurrCode, pPlayType, pCustType, pAgentCodeIn_CompRelate, pLang, pIncludeInactiveAccount, pIsExcludePropsChipAcctRolling, pIncludeProgramRolling, pWithHiddenPlay).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRollingListDtlV2Result
        public List<GetRollingListDtlV2Result> GetRollingListDtlV2(string pAgentCodeIn, string pShowSubLevel, string pCompNo, string pCageCodeIn, DateTime? pShiftDate, string pShift, DateTime? pFDate,
            DateTime? pTDate, string pIncludeOthLineGrp, string pYearMth, string pLineGrp, string pGroupByCardCode, string pShowTour, string pRtnCur, string pLocationGrp, string pCounterChipCode,
            string pShowType) {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));
                List<GetRollingListDtlV2Result> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRollingListDtlV2(pAgentCodeIn, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pShiftDate, pShift, pFDate, pTDate, pIncludeOthLineGrp, pYearMth, pLineGrp, pGroupByCardCode,
                           pShowTour, pRtnCur, pLocationGrp, pCounterChipCode, pShowType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //spqGetRollingSumDailyResult
        //public List<spqGetRollingSumDailyResult> GetRollingListDtlV2(string pAgentCodeIn, string pShowSubLevel, string pCompNo, DateTime? pShiftDate, string pShift, DateTime? pFDate, DateTime? pTDate, string pIncludeOthLineGrp, string pYearMth, string pLineGrp, string pGroupByCardCode, string pShowTour, string pRtnCur, string pLocationGrp, string pCurrCode) {
        //    try {spqgetrol
        //        List<spqGetRollingSumDailyResult> _return = null;
        //        using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
        //            _return = _db.spqGetRollingListDtl(pAgentCodeIn, pShowSubLevel, pCompNo, pShiftDate, pShift, pFDate, pTDate, pIncludeOthLineGrp, pYearMth, pLineGrp, pGroupByCardCode, pShowTour, pRtnCur, pLocationGrp, pChipType).ToList();
        //        }
        //        return _return;
        //    }
        //    catch (Exception _ex) {
        //        throw new Exception(_ex.Message);
        //    }
        //}
        //spqGetRollingSumResult
        public List<GetRptRollingSumResult> GetRollingSum(int pAgentLevel, string pAgentCodeIn, string pShowLineGrp, string pShowSubLevel, string pCompNo, string pCageCodeIn, DateTime? pFromDate,
            DateTime? pToDate, string pYearMth, decimal? pRollingAmt, string pIncludeOthLineGrp, string pLineGrp, string pGroupByCardCode, string pGroupByMType, string pShowTour = "", string pRtnCur = "",
            string pLocationGrp = "mac01", string pChipType = "", string pChipCode = "", string pCurrCode = "", string pPlayType = "", string pCustType = "", string pIsCompAcc = "N", string pIsSCMTelB = "N",
            string pAgentCodeIn_CompRelate = "", string pIsSpecialCashAcc = "N", string pIsSpecialMAcc = "N", string pIsSpecAppMAcc = "N", string pIsEasyBet = "N", string pLang = "zh-TW", string pIsIncludeSecLine = "N", string pIncludeInactiveAccount = "Y",
            string pIsExcludePropsChipAcctRolling = "N", string pIncludeProgramRolling = "N", string pWithHiddenPlay = "N", string pIncludeStore="N") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptRollingSumResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptRollingSum(pAgentLevel, pAgentCodeIn, pShowLineGrp, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pFromDate, pToDate, pYearMth, pRollingAmt, pIncludeOthLineGrp, pLineGrp,
                        pGroupByCardCode, pGroupByMType, pShowTour, pRtnCur, pLocationGrp, pChipType, pChipCode, pCurrCode, pPlayType, pCustType, pIsCompAcc, pIsSCMTelB, pAgentCodeIn_CompRelate, pIsSpecialCashAcc,
                        pIsSpecialMAcc, pIsSpecAppMAcc, pIsEasyBet, pLang, pIsIncludeSecLine, pIncludeInactiveAccount, pIsExcludePropsChipAcctRolling, pIncludeProgramRolling, pWithHiddenPlay, pIncludeStore)
                        .Where(q => pLineGrp == "" || q.wLineGrp == pLineGrp || q.wViewGrp == pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptRollingDtlResult
        public List<GetRptRollRatioEnqResult> GetRptRollRatioEnq(string pAgentCodeIn, string pCompNo, string pCageCodeIn, DateTime? pFromDate, DateTime? pToDate, string pYearMth, string pIncludeOthLineGrp, string pLineGrp,
            string pGroupByCardCode, string pShowTour, string pChipType, string pChipCode, string pCurrCode, string pPlayType, string pCustType, decimal? pAmt, string pAgentCodeIn_CompRelate, string pIncludeInactiveAccount = "Y", string pIncludeProgramRolling = "N", string pWithHiddenPlay = "N") {
            try {
                List<GetRptRollRatioEnqResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptRollRatioEnq(pAgentCodeIn, Convert.ToInt16(pCompNo), pCageCodeIn, pFromDate, pToDate, pYearMth, pIncludeOthLineGrp, pLineGrp, pGroupByCardCode, pShowTour, pChipType, pChipCode, pCurrCode, pPlayType, pCustType, pAmt, pAgentCodeIn_CompRelate, pIncludeInactiveAccount, pIncludeProgramRolling, pWithHiddenPlay).ToList();//2015-05-05 pLineGrp的處理已經放到sp裡面
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptAccAppFormResult
        public List<GetRptAccAppFormResult> GetRptAccAppForm(string pAgentCodeIn) {
            try {
                List<GetRptAccAppFormResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAccAppForm(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentResult> GetDocument(GetDocumentByRowIDRt pRt) {
            List<GetDocumentResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _rtnList = _dc.GetDocument(pRt.pAgentCodeIn, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByRowIDResult> GetDocumentByRowID(GetDocumentByRowIDRt pRt) {
            List<GetDocumentByRowIDResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _rtnList = _dc.GetDocumentByRowID(pRt.pAgentCodeIn, pRt.pRowID, pRt.bPageSize, pRt.bPageNum).ToList();
                }
                return _rtnList;
            } catch (System.Exception _ex) {
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SetDocumentResult> SetDocument(SetDocumentRt pRt, ref int? pErrCode, ref string pMsg) {
            List<SetDocumentResult> _rtnLst = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    XElement pXML = null;
                    string _pXMLStr = Transform.ToXML<GetDocumentResult>(pRt.pDocumentModel).InnerXml;
                    pXML = XElement.Parse(_pXMLStr);
                    _rtnLst = _dc.SetDocument(pXML, pRt.bActionType, pRt.bMainCompNo, new System.Data.Linq.Binary(pRt.pByteFile), 'N', pRt.bNonceToken, ref pErrCode, ref pMsg).ToList();
                }
                if (AcsUtils.IsOutputMessageOK(pMsg, pErrCode)) {
                    pMsg = "OK";
                }
                return _rtnLst;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                //AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //public List<GetRptRollingDtlResult> GetRptRollingDtl(string pAgentCodeIn, string pCompNo, DateTime? pFromDate, DateTime? pToDate, string pYearMth, string pLineGrp,
        //    string pGroupByCardCode, string pShowTour, string pChipType) {
        //    try {
        //        List<GetRptRollingDtlResult> _return = null;
        //        using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
        //            _return = _db.GetRptRollingDtl(Convert.ToInt16(pCompNo), pAgentCodeIn, pFromDate, pToDate, pYearMth, pLineGrp, pGroupByCardCode, pShowTour, pChipType)
        //                                            .Where(q => pLineGrp == "" || q.wLineGrp == pLineGrp || q.wViewGrp == pLineGrp).ToList();
        //        }
        //        return _return;
        //    }
        //    catch (Exception _ex) {
        //        throw new Exception(_ex.Message);
        //    }
        //}

        //GetRptMthEndExpenseSum
        public List<GetRptMthEndExpenseSumResult> GetRptMthEndExpenseSum(string pAgentCodeIn, string pYear, string pMonth) {
            try {
                List<GetRptMthEndExpenseSumResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMthEndExpenseSum(pAgentCodeIn, pYear, pMonth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //GetRptAgentCardCreditAmt
        public List<GetRptAgentCardCreditAmtResult> GetRptAgentCardCreditAmt(string pAgentCodeIn, string pHolderName, string pCardNo, string pStatus, string pLineGrp) {
            try {
                List<GetRptAgentCardCreditAmtResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgentCardCreditAmt(pAgentCodeIn, pHolderName, pCardNo, pStatus, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        //GetRptAccQueFormDataResult
        public GetRptAccQueFormDataResult GetRptAccQueForm(string pAgentCodeIn) {
            try {
                GetRptAccQueFormDataResult _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAccQueFormData(pAgentCodeIn, 1, "", "", "", "", "").FirstOrDefault();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public GetRptAccQueFormDataV2Result GetRptAccQueFormV2(string pAgentCodeIn) {
            try {
                GetRptAccQueFormDataV2Result _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAccQueFormDataV2(pAgentCodeIn, 2, "", "", "", "", "").FirstOrDefault();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        //GetRptExpTranDtlResult
        public List<GetRptExpTranDtlResult> GetRptExpTranDtl(DateTime? pFromDate, DateTime? pToDate, string pAgentCodeIn, string pLineGrp) {
            try {
                List<GetRptExpTranDtlResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptExpTranDtl(pFromDate, pToDate, pAgentCodeIn, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetCreditControlDailyFollowTipsResult> GetRptCreditControlDailyFollowTips(string pType) {
            List<GetCreditControlDailyFollowTipsResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetCreditControlDailyFollowTips(pType).ToList();
                }
                //pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                //pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public void Add_ErrorLog(int pMainCompNo, int pCompNo, string pFormID, string pError, bool pGenRid = true) {
            int? _errCode = 0;
            string _errMessage = "";
            using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                _dc.WriteErrorLog(pMainCompNo, pCompNo, pFormID, pError, ref _errCode, ref _errMessage);
            }
        }

        public List<GetRptAccQueFormDataByDateResult> GetRptAccQueFormByDate(DateTime? pFromDate, DateTime? pToDate, int? pVersion, string pCompNo, string pLineGrp, string pQ1Ans, string pQ2Ans, string pQ3Ans, string pQ4Ans, string pQ5Ans) {
            try {
                List<GetRptAccQueFormDataByDateResult> _return = null;
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAccQueFormDataByDate(pFromDate, pToDate, pVersion, _XMLCompNo, pLineGrp, pQ1Ans, pQ2Ans, pQ3Ans, pQ4Ans, pQ5Ans).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccQueFormDataByDateV2Result> GetRptAccQueFormByDateV2(DateTime? pFromDate, DateTime? pToDate, int? pVersion, string pCompNo, string pLineGrp, string pQ1Ans, string pQ2Ans, string pQ3Ans, string pQ4Ans, string pQ5Ans) {
            try {
                List<GetRptAccQueFormDataByDateV2Result> _return = null;
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAccQueFormDataByDateV2(pFromDate, pToDate, pVersion, _XMLCompNo, pLineGrp, pQ1Ans, pQ2Ans, pQ3Ans, pQ4Ans, pQ5Ans).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptIOUPenaltySetResult> GetRptIOUPenaltySet(string pLineGrp, string pShareGroup, string pAgentCodeIn_Share, string pAgentCodeIn, string pCompLocationGrp) {
            try {
                List<GetRptIOUPenaltySetResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptIOUPenaltySet(pLineGrp, pShareGroup, pAgentCodeIn_Share, pAgentCodeIn, pCompLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptEMIDepositWithdrawResult> GetRptEMIDepositWithdraw(string pUsrId, string pUsrCName, DateTime? pFromDate, DateTime? pToDate, string pLineGrp) {
            try {
                List<GetRptEMIDepositWithdrawResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptEMIDepositWithdraw(pUsrId, pUsrCName, pFromDate, pToDate, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptForeignWinLossCustV2Result> GetRptForeignWinLossCustListV2(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss, string pShowType, long pForeingCompRID, string pShowCustWinLoss) {
            try {
                List<GetRptForeignWinLossCustV2Result> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptForeignWinLossCustV2(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pForeingCompRID, pShowCustWinLoss).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetTargetRollingResult> GetTargetRolling(string pYearMth) {
            try {
                List<GetTargetRollingResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetTargetRolling(pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        public List<GetRptAccountingSummaryResult> GetRptAccountingSummary(string pYearMth) {
            try {
                List<GetRptAccountingSummaryResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _return = _dc.GetRptAccountingSummary(pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetNumOfCustomersResult> GetNumOfCustomers(string pYearMth) {
            try {
                List<GetNumOfCustomersResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetNumOfCustomers(pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccountingSummaryDailyAmtResult> GetRptAccountingSummaryDailyAmt(DateTime pDate, string pYearMth, string pCurrCode) {
            try {
                List<GetRptAccountingSummaryDailyAmtResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptAccountingSummaryDailyAmt(pDate, pYearMth, pCurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccountingSummaryMonthAmtResult> GetRptAccountingSummaryMonthAmt(DateTime pDate, string pYearMth, string pCurrCode) {
            try {
                List<GetRptAccountingSummaryMonthAmtResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptAccountingSummaryMonthAmt(pDate, pYearMth, pCurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptMDWinLossInfoResult> GetRptMDWinLossInfo(string pAgentCodeIn, string pShowSubLevel) {
            try {
                List<GetRptMDWinLossInfoResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptMDWinLossInfo(pAgentCodeIn, pShowSubLevel).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetAgentCredit_AgentCodeInResult> GetAgentCredit_AgentCodeIn(string pAgentCodeIn, string pLineGrp, string pType) {
            try {
                List<GetAgentCredit_AgentCodeInResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetAgentCredit_AgentCodeIn(pAgentCodeIn, pLineGrp, pType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetDocumentByCategoryTypeResult> GetDocumentByCategoryType(long pRefID, string pCatgory, string pType, int? pPageSize, int? pPageNum) {
            try {
                List<GetDocumentByCategoryTypeResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetDocumentByCategoryType(pRefID, pCatgory, pType, "O", pPageSize, pPageNum).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDWinLossMthDtlResult> GetRptMDWinLossMthDtl(string pAgentCodeIn, string pShowSubLevel, string pLocation) {
            try {
                List<GetRptMDWinLossMthDtlResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(SUNERPconnectionString_rpt)) {
                    _return = _dc.GetRptMDWinLossMthDtl(pAgentCodeIn, pShowSubLevel, pLocation).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDWinLossMthDtl_ByYearResult> GetRptMDWinLossMthDtl_ByYear(string pAgentCodeIn, string pShowSubLevel, string pLocation, string pYear) {
            try {
                List<GetRptMDWinLossMthDtl_ByYearResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptMDWinLossMthDtl_ByYear(pAgentCodeIn, pShowSubLevel, pLocation, pYear).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptMDBusinessInfoResult> GetRptMDBusinessInfoResult(string pIsCurMarketRate, long pTeam, string pYearMth, string pLineGrp) {
            try {
                List<GetRptMDBusinessInfoResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _return = _dc.GetRptMDBusinessInfo(pIsCurMarketRate, pTeam, pYearMth, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDBusinessAmtResult> GetRptMDBusinessAmtResult() {
            try {
                List<GetRptMDBusinessAmtResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _return = _dc.GetRptMDBusinessAmt().ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptBPlaySHRSettleDrinkInOutResult> GetRptBPlaySHRSettleDrinkInOutResult(string pYearMth,
                   string pAgentCodeIn, string pLocationGrp, string pIsTryMonthEnd, string pLineGrp, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptBPlaySHRSettleDrinkInOutResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _return = _dc.GetRptBPlaySHRSettleDrinkInOut(pYearMth, pAgentCodeIn, pLocationGrp,
                        pIsTryMonthEnd, pLineGrp, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }



        //GetRptAgentTypeLogResult
        public List<GetRptAgentTypeLogResult> GetRptAgentTypeLog(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptAgentTypeLogResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgentTypeLog(pAgentCodeIn, pFDate, pTDate, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCustomerConfirmedTelebetResult> GetRptCustomerConfirmedTelebet(string pLocationGrp, int pCompNo, string pAgentCodeIn, DateTime? pFmDateTime,
                                                            DateTime? pToDateTime, char pRequestStatus) {
            try {
                List<GetRptCustomerConfirmedTelebetResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptCustomerConfirmedTelebet(pLocationGrp, pCompNo, pAgentCodeIn, pFmDateTime, pToDateTime, pRequestStatus).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetShiftUserLstResult> GetShiftUserLst(int pCompNo, string pCageCodeIn, DateTime? pFmDate, DateTime? pToDate, string pLineGrp, string pSort, int? pPageNum, int? pPageSize,
                string pDept, string pType, long? pOperateLocationGrp) {
            try {
                List<GetShiftUserLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetShiftUserLst(pCompNo, pCageCodeIn, pFmDate, pToDate, pLineGrp, pSort, pPageNum, pPageSize, pDept, pType, pOperateLocationGrp == 0 ? null : pOperateLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptEasyBetResult> GetRptEasyBet(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pAlreadyExit, string pIsSysTran) {
            try {
                List<GetRptEasyBetResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptEasyBet(pAgentCodeIn, pFDate, pTDate, pAlreadyExit, pIsSysTran).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMthEndEasyBetResult> GetRptMthEndEasyBet(string pYearMth) {
            try {
                List<GetRptMthEndEasyBetResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMthEndEasyBet(pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public GetRoveTranResult GetRoveTran(long pRowID) {
            GetRoveTranResult _rtnList = new GetRoveTranResult();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {

                    _rtnList = _dc.GetRoveTran(pRowID).FirstOrDefault();


                    return _rtnList;
                }
            } catch (Exception _ex) {

                AcsUtils.WriteEvtLog("GetRoveTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public GetRoveTranDtlResult GetRoveTranDtl(long pRowID) {
            GetRoveTranDtlResult _rtnList = new GetRoveTranDtlResult();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {

                    _rtnList = _dc.GetRoveTranDtl(pRowID).ToList().FirstOrDefault();


                    return _rtnList;
                }
            } catch (Exception _ex) {

                AcsUtils.WriteEvtLog("GetRoveTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRoveIdentityResult> GetRoveIdentity(long pRowID, long pUpdateUserRid) {
            List<GetRoveIdentityResult> _rtnList = new List<GetRoveIdentityResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRoveIdentity(pRowID, pUpdateUserRid).ToList();


                    return _rtnList;
                }
            } catch (Exception _ex) {

                AcsUtils.WriteEvtLog("GetRoveTran", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDWinLossInfoV2Result> GetRptMDWinLossInfoV2(string pAgentCodeIn, string pShowSubLevel) {
            List<GetRptMDWinLossInfoV2Result> _rtnList = new List<GetRptMDWinLossInfoV2Result>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDWinLossInfoV2(pAgentCodeIn, pShowSubLevel).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDWinLossInfoV2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentRelationResult> GetAgentRelation(string pAgentCodeIn, char? pOtherAgent) {
            List<GetAgentRelationResult> _rtnList = new List<GetAgentRelationResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentRelation(pAgentCodeIn, pOtherAgent).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentRelation", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentCredit_AgentCodeIn_V2Result> GetAgentCreditV2(string pAgentCodeIn) {
            List<GetAgentCredit_AgentCodeIn_V2Result> _rtnList = new List<GetAgentCredit_AgentCodeIn_V2Result>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentCredit_AgentCodeIn_V2(pAgentCodeIn, "", "MD").ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentCredit_AgentCodeIn_V2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentCreditPreset_AgentCodeInResult> GetAgentCreditPreset_AgentCodeIn(string pAgentCodeIn) {
            List<GetAgentCreditPreset_AgentCodeInResult> _rtnList = new List<GetAgentCreditPreset_AgentCodeInResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentCreditPreset_AgentCodeIn(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentCreditPreset_AgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDLabelResult> GetRptMDLabel(string pAgentCodeIn) {
            List<GetRptMDLabelResult> _rtnList = new List<GetRptMDLabelResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDLabel(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDLabel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptMDV4LabelResult> GetRptMDV4Label(string pAgentCodeIn) {
            List<GetRptMDV4LabelResult> _rtnList = new List<GetRptMDV4LabelResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4Label(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4Label", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentContactCountResult> GetAgentContactCount(string pAgentCodeIn, string pLang) {
            List<GetAgentContactCountResult> _rtnList = new List<GetAgentContactCountResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentContactCount(pAgentCodeIn, pLang).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentContactCount", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentContactDtlResult> GetAgentContactDtl(string pAgentCodeIn, int pRecordCnt, string pLang) {
            List<GetAgentContactDtlResult> _rtnList = new List<GetAgentContactDtlResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentContactDtl(pAgentCodeIn, pRecordCnt, pLang).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentContactDtl", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentPointExpResult> GetAgentPointExp(string pAgentCodeIn, string pYearMth, string pLineGrp) {
            List<GetAgentPointExpResult> _rtnList = new List<GetAgentPointExpResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentPointExp(pAgentCodeIn, pYearMth, pLineGrp).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentPointExp", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentPointExp_V2Result> GetAgentPointExp_V2(string pYearMth, string pAgentCodeIn, string pLineGrp) {
            List<GetAgentPointExp_V2Result> _rtnList = new List<GetAgentPointExp_V2Result>();
            int? _rtnCode = null;
            string _errMessage = string.Empty;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentPointExp_V2(pYearMth, pAgentCodeIn, pLineGrp, ref _rtnCode, ref _errMessage).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentPointExp_V2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptGamblingIOUResult> GetRptGamblingIOU(DateTime? pCurDateFrom, DateTime? pCurDateTo, int? pCompNo,
            string pRefNo, string pCompLocation, string pCompLocationGrp, string pCageCodeIn, string pAgentCodeIn, string pBorrower) {
            List<GetRptGamblingIOUResult> _rtnList = new List<GetRptGamblingIOUResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptGamblingIOU(pCurDateFrom, pCurDateTo, pCompNo, pRefNo, pCompLocation, pCompLocationGrp, pCageCodeIn, pAgentCodeIn, pBorrower).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptGamblingIOU", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptRollingNationLogResult> GetRptRollingNationLog(string pCompNo, string pCageCodeIn, DateTime pFDate, DateTime pTDate, string pUsrID) {
            List<GetRptRollingNationLogResult> _rtnList = new List<GetRptRollingNationLogResult>();
            try {

                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptRollingNationLog(_XMLCompNo, _XMLCageCodeIn, pFDate, pTDate, pUsrID).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptRollingNationLog", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptEasyBetRollingResult> GetRptEasyBetRolling(string pAgentCodeIn, string pYearMth) {
            try {
                List<GetRptEasyBetRollingResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptEasyBetRolling(pAgentCodeIn, pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptEasyBetRollingSumByCageResult> GetRptEasyBetRollingSumByCage(string pAgentCodeIn, string pYearMth) {
            try {
                List<GetRptEasyBetRollingSumByCageResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptEasyBetRollingSumByCage(pAgentCodeIn, pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetBPlayCommissionSummaryResult> GetBPlayCommissionSummary(string pYearMth, string pAgentCodeIn, string pTryRun) {
            try {
                List<GetBPlayCommissionSummaryResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetBPlayCommissionSummary(pYearMth, pAgentCodeIn, pTryRun).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccQueFormDataSumResult> GetRptAccQueFormDataSum(DateTime? pFromDate, DateTime? pToDate, int? pVersion, string pCompNo, string pQ1Ans,
            string pQ2Ans, string pQ3Ans, string pQ4Ans, string pQ5Ans) {
            try {
                List<GetRptAccQueFormDataSumResult> _return = null;
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAccQueFormDataSum(_XMLCompNo, pFromDate, pToDate, pVersion, pQ1Ans, pQ2Ans, pQ3Ans, pQ4Ans, pQ5Ans).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetIOUNewCreditDayUpdateHistoryResult> GetIOUNewCreditDayUpdateHistory(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pDirectCreditAcc, string pChangedPromoDay, string pIncludeInactiveAccount) {
            try {
                List<GetIOUNewCreditDayUpdateHistoryResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetIOUNewCreditDayUpdateHistory(pAgentCodeIn, pFDate, pTDate, pDirectCreditAcc, pChangedPromoDay, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDContactNotesResult> GetRptMDContactNotes(string pCompNo, string pCageCodeIn, DateTime? pFromDate, DateTime? pToDate, string pLineGrp) {
            try {
                List<GetRptMDContactNotesResult> _return = null;

                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDContactNotes(_XMLCompNo, _XMLCageCodeIn, pFromDate, pToDate, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDKPIResult> GetRptMDKPI(long? pUsrRid, string pYearMth, string pLineGrp, string pRole, long? pTeamRID) {
            try {
                List<GetRptMDKPIResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDKPI(pUsrRid, pYearMth, pLineGrp, pRole, pTeamRID).ToList();
                }
                return _return;
            } catch (Exception ex) {
                throw new Exception(ex.Message);
            }
        }

        public List<GetRptMDKPI_ByTargetResult> GetMDManageKpi_ByTarget(string pYearMth) {
            try {
                List<GetRptMDKPI_ByTargetResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDKPI_ByTarget(pYearMth).ToList();
                }
                return _return;
            } catch (Exception ex) {
                throw new Exception(ex.Message);
            }
        }

        public List<GetRptMDKPI_ManageResult> GetMDManageKpi(string pYearMth) {
            try {
                List<GetRptMDKPI_ManageResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDKPI_Manage(pYearMth).ToList();
                }
                return _return;
            } catch (Exception ex) {
                throw new Exception(ex.Message);
            }
        }

        public List<GetRptMDKPI_ByTeamResult> GetMDManageKpi_ByTeam(string pYearMth) {
            try {
                List<GetRptMDKPI_ByTeamResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDKPI_ByTeam(pYearMth).ToList();
                }
                return _return;
            } catch (Exception ex) {
                throw new Exception(ex.Message);
            }
        }

        public List<GetTeamMemberList_MarketingResult> GetTeamMemberList_Marketing(GetTeamMemberList_MarketingRt pRt, ref string pMsg) {
            List<GetTeamMemberList_MarketingResult> _rtnList = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);

                    _rtnList = _dc.GetTeamMemberList_Marketing(pRt.pTeamRid, pRt.pYearMth).ToList();
                }
                pMsg = "OK";
                return _rtnList;
            } catch (System.Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamMemberList_Marketing", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetTeamListByUsrIdResult> GetTeamListByUsrId(GetTeamListByUsrIdRt pRt, ref string pMsg) {
            List<GetTeamListByUsrIdResult> _rtnLst = null;
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString)) {
                    _dc.CommandTimeout = AcsUtils.GetTimeoutTime(pRt);
                    _rtnLst = _dc.GetTeamListByUsrId(pRt.pUsrId).ToList();
                }
                pMsg = "OK";
                return _rtnLst;
            } catch (Exception _ex) {
                pMsg = _ex.Message;
                AcsUtils.WriteEvtLog("GetTeamListByUsrId", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAgentTypeResult> GetRptAgentType(string pAgentCodeIn, string pYear, string pMonth, int pNumOfMonth, string pIncludeInactiveAccount = "Y") {
            List<GetRptAgentTypeResult> _rtnList = new List<GetRptAgentTypeResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptAgentType(pAgentCodeIn, pYear, pMonth, pNumOfMonth, pIncludeInactiveAccount).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptAgentType", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptPointTransferResult> GetRptPointTransfer(string pYearMth, string pAgentCodeIn, string pLineGrp, string pLocationGrp) {
            List<GetRptPointTransferResult> _rtnList = new List<GetRptPointTransferResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptPointTransfer(pYearMth, pAgentCodeIn, pLineGrp, pLocationGrp).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptPointTransfer", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMonthlyIntDtlSumResult> GetRptMonthlyIntDtlSum(string pYearMth, string pAgentCodeIn, string pLineGrp, string pLocationGrp) {
            List<GetRptMonthlyIntDtlSumResult> _rtnList = new List<GetRptMonthlyIntDtlSumResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMonthlyIntDtlSum(pYearMth, pAgentCodeIn, pLineGrp, pLocationGrp).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptPointTransfer", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }



        public List<GetSettleTranRewardsSummary_ReportResult> GetSettleTranRewardsSummary_Report(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetSettleTranRewardsSummary_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleTranRewardsSummary_Report(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetSettleTranRewardsSummary_Report", _ex);
                throw new Exception(_ex.Message);
            }
        }


        public List<GetRptAgentMDContactNoteResult> GetRptAgentMDContactNote(string pYearMonth, long pPrevpDeptRIDiew, long pTeamRID, string pIsValid) {
            List<GetRptAgentMDContactNoteResult> _rtnList = new List<GetRptAgentMDContactNoteResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptAgentMDContactNote(pYearMonth, pPrevpDeptRIDiew, pTeamRID, pIsValid).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptAgentMDContactNote", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetRptMaxRollingKeyResult> GetRptMaxRollingKey(DateTime? pFromDT, DateTime? pToDT, string pAgentCodeIn, string pLineGrp, string pIsMDOnly, decimal? pCapitalAmt, string pRollSource) {
            List<GetRptMaxRollingKeyResult> _rtnList = new List<GetRptMaxRollingKeyResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMaxRollingKey(pFromDT, pToDT, pAgentCodeIn, pLineGrp, pIsMDOnly, pCapitalAmt, pRollSource).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMaxRollingKey", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<SetSettleInstantV3Result> GetSettleInstantRptHeaderV3(int? pCompNo, string pCageCodeIn, DateTime? pDate, string pShift, string pYearMth, string pAgentCodeIn, string pLineGrp, string pMode, string pSettleTranNo, long? pUpdBy,
                                                            int pDeductExpOpt, string pInstantCardCodeIn, string pLocationGrp, decimal? pGlobalPointFxRate, long? pCustomerRid, string pAuthBy, string pCounter, string pRemark,
                                                            string pSettleType, string pHavePoint, string pCurrLst, string pCommLst, string pGuid) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                int _backup = 0;
                try {
                    List<SetSettleInstantV3Result> _rslt;

                    _backup = _spDbCtx.CommandTimeout;
                    _spDbCtx.CommandTimeout = 600;
                    long? _updBy = Convert.ToInt64(pUpdBy);
                    long? _authBy = string.IsNullOrEmpty(pAuthBy) ? 0 : Convert.ToInt64(pAuthBy);

                    pCurrLst = string.IsNullOrEmpty(pCurrLst) ? "<CurrList><Curr/></CurrList>" : pCurrLst;
                    XElement _pEle = XElement.Parse(pCurrLst);

                    pCommLst = string.IsNullOrEmpty(pCommLst) ? "<CommSetLst><CommSet/></CommSetLst>" : pCommLst;
                    XElement _pCompCurr = XElement.Parse(pCommLst);

                    _rslt = _spDbCtx.SetSettleInstantV3(pCompNo, pCageCodeIn, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, "H", "N", pMode, pSettleTranNo, pUpdBy,
                                                        pDeductExpOpt, pInstantCardCodeIn, pLocationGrp, pGlobalPointFxRate, pCustomerRid, _authBy, pCounter, pRemark,
                                                        pSettleType, pHavePoint, _pEle, _pCompCurr, pGuid).ToList();
                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }

        public List<SetSettleInstantV3Result> GetSettleInstantRptDetailV3(int? pCompNo, string pCageCodeIn, DateTime? pDate, string pShift, string pYearMth, string pAgentCodeIn, string pLineGrp, string pMode, string pSettleTranNo, long? pUpdBy,
                                                int pDeductExpOpt, string pInstantCardCodeIn, string pLocationGrp, decimal? pGlobalPointFxRate, long? pCustomerRid, string pAuthBy, string pCounter, string pRemark,
                                                string pSettleType, string pHavePoint, string pCurrLst, string pCommLst, string pGuid) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                int _backup = 0;
                try {
                    List<SetSettleInstantV3Result> _rslt;

                    _backup = _spDbCtx.CommandTimeout;
                    _spDbCtx.CommandTimeout = 600;
                    long? _updBy = Convert.ToInt64(pUpdBy);
                    long? _authBy = string.IsNullOrEmpty(pAuthBy) ? 0 : Convert.ToInt64(pAuthBy);

                    pCurrLst = string.IsNullOrEmpty(pCurrLst) ? "<CurrList><Curr/></CurrList>" : pCurrLst;
                    XElement _pEle = XElement.Parse(pCurrLst);

                    pCommLst = string.IsNullOrEmpty(pCommLst) ? "<CommSetLst><CommSet/></CommSetLst>" : pCommLst;
                    XElement _pCompCurr = XElement.Parse(pCommLst);

                    _rslt = _spDbCtx.SetSettleInstantV3(pCompNo, pCageCodeIn, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, "D", "N", pMode, pSettleTranNo, pUpdBy,
                                                        pDeductExpOpt, pInstantCardCodeIn, pLocationGrp, pGlobalPointFxRate, pCustomerRid, _authBy, pCounter, pRemark,
                                                        pSettleType, pHavePoint, _pEle, _pCompCurr, pGuid).ToList();
                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }

        public List<SetSettleInstantV3_ByTranNoResult> GetSettleInstantRptHeaderV3_ByTranNo(int? pCompNo, string pCageCodeIn, DateTime? pDate, string pShift, string pYearMth, string pAgentCodeIn, string pLineGrp, string pMode, string pSettleTranNo, long? pUpdBy,
                                                            int pDeductExpOpt, string pInstantCardCodeIn, string pLocationGrp, decimal? pGlobalPointFxRate, long? pCustomerRid, string pAuthBy, string pCounter, string pRemark,
                                                            string pSettleType, string pHavePoint, string pCurrLst, string pCommLst, string pGuid) {
            return this.GetSettleInstantRptV3_ByTranNo(pCompNo, pCageCodeIn, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, "H", pMode, pSettleTranNo, pUpdBy,
                                                        pDeductExpOpt, pInstantCardCodeIn, pLocationGrp, pGlobalPointFxRate, pCustomerRid, pAuthBy, pCounter, pRemark,
                                                        pSettleType, pHavePoint, pCurrLst, pCommLst, pGuid).ToList();
        }

        public List<SetSettleInstantV3_ByTranNoResult> GetSettleInstantRptDetailV3_ByTranNo(int? pCompNo, string pCageCodeIn, DateTime? pDate, string pShift, string pYearMth, string pAgentCodeIn, string pLineGrp, string pMode, string pSettleTranNo, long? pUpdBy,
                                                int pDeductExpOpt, string pInstantCardCodeIn, string pLocationGrp, decimal? pGlobalPointFxRate, long? pCustomerRid, string pAuthBy, string pCounter, string pRemark,
                                                string pSettleType, string pHavePoint, string pCurrLst, string pCommLst, string pGuid) {
            return this.GetSettleInstantRptV3_ByTranNo(pCompNo, pCageCodeIn, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, "D", pMode, pSettleTranNo, pUpdBy,
                                                        pDeductExpOpt, pInstantCardCodeIn, pLocationGrp, pGlobalPointFxRate, pCustomerRid, pAuthBy, pCounter, pRemark,
                                                        pSettleType, pHavePoint, pCurrLst, pCommLst, pGuid).ToList();
        }

        public List<SetSettleInstantV3_ByTranNoResult> GetSettleInstantRptV3_ByTranNo(int? pCompNo, string pCageCodeIn, DateTime? pDate, string pShift, string pYearMth, string pAgentCodeIn, string pLineGrp, string pShowType, string pMode, string pSettleTranNo, long? pUpdBy,
                                                int pDeductExpOpt, string pInstantCardCodeIn, string pLocationGrp, decimal? pGlobalPointFxRate, long? pCustomerRid, string pAuthBy, string pCounter, string pRemark,
                                                string pSettleType, string pHavePoint, string pCurrLst, string pCommLst, string pGuid) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString)) {
                int _backup = 0;
                try {
                    List<SetSettleInstantV3_ByTranNoResult> _rslt;

                    _backup = _spDbCtx.CommandTimeout;
                    _spDbCtx.CommandTimeout = 600;
                    long? _updBy = Convert.ToInt64(pUpdBy);
                    long? _authBy = string.IsNullOrEmpty(pAuthBy) ? 0 : Convert.ToInt64(pAuthBy);

                    pCurrLst = string.IsNullOrEmpty(pCurrLst) ? "<CurrList><Curr/></CurrList>" : pCurrLst;
                    XElement _pEle = XElement.Parse(pCurrLst);

                    pCommLst = string.IsNullOrEmpty(pCommLst) ? "<CommSetLst><CommSet/></CommSetLst>" : pCommLst;
                    XElement _pCompCurr = XElement.Parse(pCommLst);

                    _rslt = _spDbCtx.SetSettleInstantV3_ByTranNo(pCompNo, pCageCodeIn, pDate, pShift, pYearMth, pAgentCodeIn, pLineGrp, pShowType, "N", pMode, pSettleTranNo, pUpdBy,
                                                        pDeductExpOpt, pInstantCardCodeIn, pLocationGrp, pGlobalPointFxRate, pCustomerRid, _authBy, pCounter, pRemark,
                                                        pSettleType, pHavePoint, _pEle, _pCompCurr, pGuid).ToList();
                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }

        public List<GetSettleInstantPrintOutV3Result> GetSettleInstantRptV3(string pYearMth, string pLineGrp, string pShowType, string pSettleTranNo, string pLocationGrp) {
            using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                int _backup = 0;
                try {
                    List<GetSettleInstantPrintOutV3Result> _rslt;
                    _backup = _spDbCtx.CommandTimeout;
                    _spDbCtx.CommandTimeout = 600;
                    _rslt = _spDbCtx.GetSettleInstantPrintOutV3(pYearMth, pLineGrp, pShowType, pSettleTranNo, pLocationGrp).ToList();
                    return _rslt;
                } catch (Exception _ex) {
                    throw new Exception(_ex.Message);
                } finally {
                    _spDbCtx.CommandTimeout = _backup;
                }
            }
        }

        public List<GetEAgentMDLstResult> GetEAgentMDLst(string pRefNo, string pAgentCodeIn, long pTeamRid, long pUsrRid, string pIDNo, string pIsAgent) {
            List<GetEAgentMDLstResult> _rtnList = new List<GetEAgentMDLstResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetEAgentMDLst(pRefNo, pAgentCodeIn, "", pTeamRid, pUsrRid, pIDNo, pIsAgent).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEAgentMDLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetEAgentMDCompInfoResult> GetEAgentMDCompInfo(long pRefRID) {
            List<GetEAgentMDCompInfoResult> _rtnList = new List<GetEAgentMDCompInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetEAgentMDCompInfo(pRefRID).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEAgentMDCompInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetEAgentMDInfoResult> GetEAgentMDInfo(long pRefRID, string pAgentCodeIn, string pIDNo) {
            List<GetEAgentMDInfoResult> _rtnList = new List<GetEAgentMDInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetEAgentMDInfo(pRefRID, pAgentCodeIn, pIDNo).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEAgentMDInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfo(long pRefRID) {
            List<GetEAgentMDOtherInfoResult> _rtnList = new List<GetEAgentMDOtherInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetEAgentMDOtherInfo(pRefRID).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetEAgentMDOtherInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetAgentMDTelResult> GetAgentMDTel(long pRefRID, string pType) {
            List<GetAgentMDTelResult> _rtnList = new List<GetAgentMDTelResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetAgentMDTel(pRefRID, pType).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetAgentMDTel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetTeamList_BaseResult> GetTeamList_Base(string pTeamName, long pDeptRID, string pDeptCode,
            string pLineGrp, string pStatus) {
            List<GetTeamList_BaseResult> _rtnList = new List<GetTeamList_BaseResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetTeamList_Base(pTeamName, pDeptRID, pDeptCode, pLineGrp, pStatus).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetTeamList_Base", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetUsrSMSTel_ByAgentCodeInResult> GetUsrSMSTel_ByAgentCodeIn(string pAgentCodeIn) {
            List<GetUsrSMSTel_ByAgentCodeInResult> _rtnList = new List<GetUsrSMSTel_ByAgentCodeInResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetUsrSMSTel_ByAgentCodeIn(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetUsrSMSTel_ByAgentCodeIn", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptTelebetAgentWalletTranResult> GetRptTelebetAgentWalletTran(string pAgentCodeIn, string pCurrCode, DateTime? pFDate, DateTime? pTDate, String pLineGrp) {
            List<GetRptTelebetAgentWalletTranResult> _rtnList = new List<GetRptTelebetAgentWalletTranResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptTelebetAgentWalletTran(pAgentCodeIn, pCurrCode, pFDate, pTDate, pLineGrp).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptTelebetAgentWalletTran", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptReturnMCommResult> GetRptReturnMComm(string pYearMth, string pLineGrp, string pRole) {
            List<GetRptReturnMCommResult> _rtnList = new List<GetRptReturnMCommResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptReturnMComm(pYearMth, pLineGrp, pRole).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptReturnMComm", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptAgentFollowHistoryResult> GetRptAgentFollowHistory(string pAgentCodeIn, string pYearMth) {
            List<GetRptAgentFollowHistoryResult> _rtnList = new List<GetRptAgentFollowHistoryResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptAgentFollowHistory(pAgentCodeIn, pYearMth).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptAgentFollowHistory", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetRptVIPRollTranInTouchResult> GetRptVIPRollTranInTouch(int pCompno, string pAgentCodeIn, DateTime? pFromDate, DateTime? pToDate, string pStatus) {
            List<GetRptVIPRollTranInTouchResult> _rtnList = new List<GetRptVIPRollTranInTouchResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptVIPRollTranInTouch(pCompno, pAgentCodeIn, pFromDate, pToDate, pStatus).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptVIPRollTranInTouch", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptVIPServiceRecordListResult> GetRptVIPServiceRecordList(DateTime? pFDate, DateTime? pTDate, string pAgentCodeIn, long pUsrId, string pStatus) {
            List<GetRptVIPServiceRecordListResult> _rtnList = new List<GetRptVIPServiceRecordListResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptVIPServiceRecordList(pFDate, pTDate, pAgentCodeIn, pUsrId, Convert.ToChar(pStatus)).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptVIPServiceRecordList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptMDGiftResult> GetRptMDGift(string pAgentCodeIn) {
            List<GetRptMDGiftResult> _rtnList = new List<GetRptMDGiftResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDGift(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDGift", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public void GetSuggestCompAmount(string pAgentCodeIn, string pYearMth, ref decimal? pCompAmount, ref decimal? pThisMthCompAmount) {
            decimal? _CompAmount = 0;
            decimal? _ThisMthCompAmount = 0;

            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _dc.GetSuggestCompAmount(pAgentCodeIn, pYearMth, ref _CompAmount, ref _ThisMthCompAmount);

                    pCompAmount = _CompAmount;
                    pThisMthCompAmount = _ThisMthCompAmount;
                }


            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDGift", _ex);
                throw new Exception(_ex.Message);
            }

        }

        public List<GetMDWinLossAgentMthBalResult> GetMDWinLossAgentMthBal(string pYear, string pAgentCodeIn, string pLineGrp) {
            List<GetMDWinLossAgentMthBalResult> _rtnList = new List<GetMDWinLossAgentMthBalResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetMDWinLossAgentMthBal(pYear, pAgentCodeIn, pLineGrp).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDWinLossAgentMthBal", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetMDAssetByCurrCodeResult> GetMDAssetByCurrCode(string pAgentCodeIn, string pYear, string pMonth) {
            try {
                List<GetMDAssetByCurrCodeResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetMDAssetByCurrCode(pAgentCodeIn, pYear, pMonth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDAssetByCurrCode", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDLastCheckInInfoResult> GetMDLastCheckInInfo(string pAgentCodeIn) {
            try {
                List<GetMDLastCheckInInfoResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetMDLastCheckInInfo(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDLastCheckInInfo", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetMDCreditHistoryResult> GetMDCreditHistory(string pYearMth, string pAgentCodeIn) {
            try {
                List<GetMDCreditHistoryResult> _return = null;
                int? pRtnCode = 0;
                string pErrMessage = "";

                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetMDCreditHistory(pAgentCodeIn, pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDCreditHistory", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentFundFlowSummaryResult> SUNCRM_GetAgentFundFlowSummary(string pAgentCodeIn, string pYearMth) {
            try {
                List<SUNCRM_GetAgentFundFlowSummaryResult> _return = null;
                int? pRtnCode = 0;
                string pErrMessage = "";

                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.SUNCRM_GetAgentFundFlowSummary(pAgentCodeIn, pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDCreditHistory", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptEasyBetDailyInfoResult> GetRptEasyBetDailyInfo(DateTime? pDate, char pIncludeMonth, char pIncludeAll) {
            try {
                List<GetRptEasyBetDailyInfoResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptEasyBetDailyInfo(pDate, pIncludeMonth, pIncludeAll).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //OP#20213 Feature  [好e投] 結餘點報表
        public List<GetRptTelebetAgentWalletRemainAmountResult> GetRptTelebetAgentWalletRemainAmount(string pAgentCodeIn, string pCurrCode, decimal? pRatio, string pLineGrp) {
            try {
                List<GetRptTelebetAgentWalletRemainAmountResult> _rtnList = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _db.GetRptTelebetAgentWalletRemainAmount(pAgentCodeIn, pCurrCode, pRatio, pLineGrp).ToList();
                    return _rtnList;
                }

            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptMDWinLossInfo_AchieveChartResult> GetRptMDWinLossInfo_AchieveChart(string pAgentCodeIn, string pYearMth, string pShowSubLevel) {
            try {
                List<GetRptMDWinLossInfo_AchieveChartResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDWinLossInfo_AchieveChart(pAgentCodeIn, pYearMth, pShowSubLevel).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSysTable_ByItemCodeResult> GetSysTable_ByItemCode(string pItemCode) {
            try {
                List<GetSysTable_ByItemCodeResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSysTable_ByItemCode(pItemCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //2018-07-19 OP#19665, 開戶地點轉碼報表
        public List<GetRptRollingSummaryByShareGrpResult> GetRptRollingSummaryByShareGrp(string pYearMth, string pShareGrpStr, string pIncludeInactiveAccount = "Y", string pIncludeProgramRolling = "N", string pWithHiddenPlay = "N") {
            try {
                List<GetRptRollingSummaryByShareGrpResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptRollingSummaryByShareGrp(pYearMth, pShareGrpStr, pIncludeInactiveAccount, pIncludeProgramRolling, pWithHiddenPlay).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetUsr_ByRowIDResult> GetUsr_ByRowID(long? pUsrRid) {
            try {
                List<GetUsr_ByRowIDResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetUsr_ByRowID(pUsrRid ?? 0).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetFollowTeamMember_ByAgentCodeInResult> GetFollowTeamMember_ByAgentCodeIn(string pAgentCodeIn, string pDeptCode) {
            try {
                List<GetFollowTeamMember_ByAgentCodeInResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetFollowTeamMember_ByAgentCodeIn(pAgentCodeIn, pDeptCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<SetProcessMDKPICommResult> SetProcessMDKPIComm(string pYearMonth, string rptName, string pIncludeProgramRolling = "N") {
            List<SetProcessMDKPICommResult> _rtnList = new List<SetProcessMDKPICommResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.SetProcessMDKPIComm(0, pYearMonth, 'Y', rptName, pIncludeProgramRolling).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("SetProcessMDKPIComm", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> SUNCRM_GetAgentPreferenceAndInterestV2_Master() {
            try {
                List<SUNCRM_GetAgentPreferenceAndInterestV2_MasterResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.SUNCRM_GetAgentPreferenceAndInterestV2_Master().ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> SUNCRM_GetAgentPreferenceAndInterestV2_Details(string pAgentCodeIn) {
            try {
                List<SUNCRM_GetAgentPreferenceAndInterestV2_DetailsResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.SUNCRM_GetAgentPreferenceAndInterestV2_Details(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDComplaintNAdviceResult> GetRptMDComplaintNAdvice(string pAgentCodeIn) {
            try {
                List<GetRptMDComplaintNAdviceResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDComplaintNAdvice(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<SUNKPI_GetAgentInLostLstResult> SUNKPI_GetAgentInLostLst(long? pUsrRid, string pYearMth, string pShowType, string pSearchKey, int? pPageNum, int? pPageSize) {
            try {
                List<SUNKPI_GetAgentInLostLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.SUNKPI_GetAgentInLostLst(pUsrRid, pYearMth, pShowType, pSearchKey, pPageNum, pPageSize).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptMDCommFollowResult> GetRptMDCommFollow(string pYearMth, string pAgentCodeIn, string pUsrID, string pUsrName) {
            try {
                List<GetRptMDCommFollowResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDCommFollow(pYearMth, pAgentCodeIn, pUsrID, pUsrName).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptVIPRealTimeWorkRecordListResult> GetRptVIPRealTimeWorkRecordList(DateTime pFromDate, DateTime pToDate, int pUsrRid, long pTeamRid, string pLocation, int pCompNo) {
            List<GetRptVIPRealTimeWorkRecordListResult> _rtnList = new List<GetRptVIPRealTimeWorkRecordListResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptVIPRealTimeWorkRecordList(pFromDate, pToDate, pUsrRid, pTeamRid, pLocation, pCompNo).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptVIPRealTimeWorkRecordList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptTipsTranFilterResult> GetRptTipsTranFilter(string pYearMth, string pRefNo, string pRegion, long? pTipsTranUsrID, long? pTipsTranAgentID, string pStatus) {
            List<GetRptTipsTranFilterResult> _rtnList = new List<GetRptTipsTranFilterResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptTipsTranFilter(pYearMth, pRefNo, pRegion, pTipsTranUsrID, pTipsTranAgentID, pStatus).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptVIPRealTimeWorkRecordList", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptMDAgentRelationResult> GetRptMDAgentRelation(string pAgentCodeIn, char? pOtherAgent) {
            List<GetRptMDAgentRelationResult> _rtnList = new List<GetRptMDAgentRelationResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDAgentRelation(pAgentCodeIn, pOtherAgent).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDAgentRelation", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptAgentSpecialCreateResult> GetRptAgentSpecialCreate(string pAgentCodeIn, DateTime? pFromDate, DateTime? pToDate, string pIncludeInactiveAccount = "Y") {
            try {
                List<GetRptAgentSpecialCreateResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptAgentSpecialCreate(pAgentCodeIn, pFromDate, pToDate, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptSettleTranIOUSpecialCommResult> GetRptSettleTranIOUSpecialComm(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetRptSettleTranIOUSpecialCommResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptSettleTranIOUSpecialComm(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptMDAgentInfoEnquiryHistoryResult> GetRptMDAgentInfoEnquiryHistory(DateTime? pStartDate, DateTime? pEndDate, string pAgentCodeIn, string pAgentCName, string pRefNo) {
            try {
                List<GetRptMDAgentInfoEnquiryHistoryResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDAgentInfoEnquiryHistory(pStartDate, pEndDate, pAgentCodeIn, pAgentCName, pRefNo).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetRptMDKPICreditRollingRatioResult> GetRptMDKPICreditRollingRatio(string pYearMth, string pIncludeProgramRolling) {
            List<GetRptMDKPICreditRollingRatioResult> _rtnList = new List<GetRptMDKPICreditRollingRatioResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDKPICreditRollingRatio(0, pYearMth, pIncludeProgramRolling).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDKPICreditRollingRatio", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetMDAgentList_MDD_V2Result> GetMDAgentList_MDD_V2(string pUsrID, XElement pSearchXML, XElement pXML, string pYearMth, string bSort, string pRole, long pTeamRID, char pSizeType, int bPageNum, int bPageSize) {
            List<GetMDAgentList_MDD_V2Result> _rtnList = new List<GetMDAgentList_MDD_V2Result>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetMDAgentList_MDD_V2(pUsrID, pSearchXML, pXML, pYearMth, bSort, pRole, pTeamRID, pSizeType, bPageNum, bPageSize).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDAgentList_MDD_V2", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        #region 客戶報表 V4

        public List<GetRptMDV4WinLossInfoResult> GetRptMDV4WinLossInfo(string pAgentCodeIn, string pShowSubLevel) {
            List<GetRptMDV4WinLossInfoResult> _rtnList = new List<GetRptMDV4WinLossInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4WinLossInfo(pAgentCodeIn, pShowSubLevel).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4WinLossInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDV5WinLossInfoResult> GetRptMDV5WinLossInfo(string pAgentCodeIn, string pShowSubLevel) {
            List<GetRptMDV5WinLossInfoResult> _rtnList = new List<GetRptMDV5WinLossInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV5WinLossInfo(pAgentCodeIn, pShowSubLevel).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV5WinLossInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptMDV5UpLvAgentInfoResult> GetRptMDV5UpLvAgentInfo(string pAgentCodeIn) {
            List<GetRptMDV5UpLvAgentInfoResult> _rtnList = new List<GetRptMDV5UpLvAgentInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV5UpLvAgentInfo(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV5UpLvAgentInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDV5UpLvAgentBossInfoResult> GetRptMDV5UpLvAgentBossInfo(string pAgentCodeIn) {
            List<GetRptMDV5UpLvAgentBossInfoResult> _rtnList = new List<GetRptMDV5UpLvAgentBossInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV5UpLvAgentBossInfo(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV5UpLvAgentBossInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDV4WinLossMthDtlResult> GetRptMDV4WinLossMthDtl(string pAgentCodeIn, string pShowSubLevel, string pLocation) {
            try {
                List<GetRptMDV4WinLossMthDtlResult> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetRptMDV4WinLossMthDtl(pAgentCodeIn, pShowSubLevel, pLocation).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMDV4EAgentMDCompInfoResult> GetRptMDV4EAgentMDCompInfo(string pAgentCodeIn) {
            List<GetRptMDV4EAgentMDCompInfoResult> _rtnList = new List<GetRptMDV4EAgentMDCompInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4EAgentMDCompInfo(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4EAgentMDCompInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDV5EAgentMDCompInfoResult> GetRptMDV5EAgentMDCompInfo(string pAgentCodeIn) {
            List<GetRptMDV5EAgentMDCompInfoResult> _rtnList = new List<GetRptMDV5EAgentMDCompInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV5EAgentMDCompInfo(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4EAgentMDCompInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDV4GamingProductResult> GetRptMDV4GamingProduct(string pAgentCodeIn, string pShowSubLevel) {
            List<GetRptMDV4GamingProductResult> _rtnList = new List<GetRptMDV4GamingProductResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4GamingProduct(pAgentCodeIn, pShowSubLevel).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4GamingProduct", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDV4UnFinishedComplaintAdviceCntResult> GetRptMDV4UnFinishedComplaintAdviceCnt(string pAgentCodeIn) {
            List<GetRptMDV4UnFinishedComplaintAdviceCntResult> _rtnList = new List<GetRptMDV4UnFinishedComplaintAdviceCntResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4UnFinishedComplaintAdviceCnt(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4UnFinishedComplaintAdviceCnt", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDV4EAgentMDOtherInfoResult> GetRptMDV4EAgentMDOtherInfo(string pAgentCodeIn) {
            List<GetRptMDV4EAgentMDOtherInfoResult> _rtnList = new List<GetRptMDV4EAgentMDOtherInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4EAgentMDOtherInfo(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4EAgentMDOtherInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptMDV4CheckInInfoResult> GetRptMDV4CheckInInfo(string pAgentCodeIn) {
            List<GetRptMDV4CheckInInfoResult> _rtnList = new List<GetRptMDV4CheckInInfoResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4CheckInInfo(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4CheckInInfo", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptMDV4LastTranLstResult> GetRptMDV4LastTranLst(string pAgentCodeIn) {
            List<GetRptMDV4LastTranLstResult> _rtnList = new List<GetRptMDV4LastTranLstResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4LastTranLst(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4LastTranLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }
        public List<GetRptMDV4BookingCatLabelResult> GetRptMDV4BookingCatLabel(string pAgentCodeIn, DateTime pStartDateTime, DateTime pEndDateTime) {
            List<GetRptMDV4BookingCatLabelResult> _rtnList = new List<GetRptMDV4BookingCatLabelResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4BookingCatLabel(pAgentCodeIn, pStartDateTime, pEndDateTime).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4BookingCatLabel", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        public List<GetMDAssetByCurrCodeV2Result> GetMDAssetByCurrCodeV2(string pAgentCodeIn, string pYear, string pMonth, string pShowSubLevel) {
            try {
                List<GetMDAssetByCurrCodeV2Result> _return = null;
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _return = _dc.GetMDAssetByCurrCodeV2(pAgentCodeIn, pYear, pMonth, pShowSubLevel).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetMDAssetByCurrCodeV2", _ex);
                throw new Exception(_ex.Message);
            }
        }

        // Page 7 意見需求
        public List<GetRptMDV4UnFinishedAdviceLstResult> GetRptMDV4UnFinishedAdviceLst(string pAgentCodeIn) {
            try {
                List<GetRptMDV4UnFinishedAdviceLstResult> _return = null;
                using (var _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4UnFinishedAdviceLst(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception e) {
                throw new Exception(e.Message);
            }
        }

        // 7. 消費分析
        public List<SUNCRM_GetAgentExpensesResult> SUNCRM_GetAgentExpenses(string pAgentCodeIn) {
            try {
                List<SUNCRM_GetAgentExpensesResult> _return = null;
                using (var _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.SUNCRM_GetAgentExpenses(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception e) {
                throw new Exception(e.Message);
            }
        }


        public List<SUNCRM_GetAgentExpensesForMDV5Result> SUNCRM_GetAgentExpensesForMDV5(string pAgentCodeIn) {
            try {
                List<SUNCRM_GetAgentExpensesForMDV5Result> _return = null;
                using (var _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.SUNCRM_GetAgentExpensesForMDV5(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception e) {
                throw new Exception(e.Message);
            }
        }


        // 7. 消費排行TOP 10 + 最近半年消費排行TOP 10
        public List<GetRptMDV4ExpCatRankResult> GetRptMDV4ExpCatRank(string pAgentCodeIn) {
            try {
                List<GetRptMDV4ExpCatRankResult> _return = null;
                using (var _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4ExpCatRank(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception e) {
                throw new Exception(e.Message);
            }
        }

        // 7. 消費紀錄(近10次)
        public List<GetRptMDV4ExpRecordLstResult> GetRptMDV4ExpRecordLst(string pAgentCodeIn) {
            try {
                List<GetRptMDV4ExpRecordLstResult> _return = null;
                using (var _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4ExpRecordLst(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception e) {
                throw new Exception(e.Message);
            }
        }

        //8.接觸禮遇
        public List<GetRptMDV4ContactLstResult> GetRptMDV4ContactLst(string pAgentCodeIn) {
            try {
                List<GetRptMDV4ContactLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4ContactLst(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        //8.接觸禮遇
        public List<GetRptMDV4GiftLstResult> GetRptMDV4GiftLst(string pAgentCodeIn) {
            try {
                List<GetRptMDV4GiftLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4GiftLst(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //節目
        public List<GetRptMDV4CorpEventLstResult> GetRptMDV4CorpEventLst(string pAgentCodeIn) {
            try {
                List<GetRptMDV4CorpEventLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4CorpEventLst(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //海外團
        public List<GetRptMDV4ForeignTourLstResult> GetRptMDV4ForeignTourLst(string pAgentCodeIn) {
            try {
                List<GetRptMDV4ForeignTourLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4ForeignTourLst(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //信貸概況
        public List<GetRptMDV4CreditSummaryResult> GetRptMDV4CreditSummary(string pAgentCodeIn) {
            List<GetRptMDV4CreditSummaryResult> _rtnList = new List<GetRptMDV4CreditSummaryResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4CreditSummary(pAgentCodeIn, "Y").ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4CreditSummary", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //批額年資 + 長期批額＋3個月臨時批額記錄
        public List<GetRptMDV4CreditHistoryResult> GetRptMDV4CreditHistory(string pAgentCodeIn, string wYearMth) {
            List<GetRptMDV4CreditHistoryResult> _rtnList = new List<GetRptMDV4CreditHistoryResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4CreditHistory(pAgentCodeIn, wYearMth).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4CreditHistory", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }


        //首次批額記錄/文件
        public List<GetRptMDV4CreditDocLstResult> GetRptMDV4CreditDocLst(string pAgentCodeIn) {
            List<GetRptMDV4CreditDocLstResult> _rtnList = new List<GetRptMDV4CreditDocLstResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptMDV4CreditDocLst(pAgentCodeIn).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4CreditDocLst", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        //投訴
        public List<GetRptMDV4UnFinishedComplaintLstResult> GetRptMDV4UnFinishedComplaintLst(string pAgentCodeIn) {
            try {
                List<GetRptMDV4UnFinishedComplaintLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4UnFinishedComplaintLst(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        //投訴跟進
        public List<GetRptMDV4UnFinishedComplaintFollowResult> GetRptMDV4UnFinishedComplaintFollow(string pAgentCodeIn) {
            try {
                List<GetRptMDV4UnFinishedComplaintFollowResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4UnFinishedComplaintFollow(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        //還款方案 概況
        public List<GetRptMDV4CreditControlContactResult> GetRptMDV4CreditControlContact(string pAgentCodeIn) {
            try {
                List<GetRptMDV4CreditControlContactResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4CreditControlContact(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4CreditControlContact", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //還款方案 凍M
        public List<GetRptMDV4AgentFreezeAmtResult> GetRptMDV4AgentFreezeAmt(string pAgentCodeIn) {
            try {
                List<GetRptMDV4AgentFreezeAmtResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4AgentFreezeAmt(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4AgentFreezeAmt", _ex);
                throw new Exception(_ex.Message);
            }
        }

        //還款方案 Label
        public List<GetRptMDV4CreditControlContactLabelResult> GetRptMDV4CreditControlContactLabel(string pAgentCodeIn) {
            try {
                List<GetRptMDV4CreditControlContactLabelResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMDV4CreditControlContactLabel(pAgentCodeIn).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptMDV4CreditControlContactLabel", _ex);
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptVIPRollTranInTouchManagementResult> GetRptVIPRollTranInTouchManagement(DateTime? pFromDate, DateTime? pEndDate, long pTeamRID, string pLocation, int pCompNo) {
            List<GetRptVIPRollTranInTouchManagementResult> _rtnList = new List<GetRptVIPRollTranInTouchManagementResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetRptVIPRollTranInTouchManagement(pFromDate, pEndDate, pTeamRID, pLocation, pCompNo).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptVIPRollTranInTouch", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        #region 會計>太陽城匯款報表
        public List<GetRptRemittanceTranListResult> GetRptRemittanceTranList(string pAgentCodeIn) {
            try {
                List<GetRptRemittanceTranListResult> _rtnList = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _db.GetRptRemittanceTranList(pAgentCodeIn).ToList();
                }
                return _rtnList;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetRptRemittanceTranList", _ex);
                throw new Exception(_ex.Message);
            }
        }
        #endregion

        public List<GetSettleTranPokerComm_ReportResult> GetSettleTranPokerComm_Report(string pYearMth, string pAgentCodeIn, string pTryRunMode) {
            try {
                List<GetSettleTranPokerComm_ReportResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetSettleTranPokerComm_Report(pYearMth, pAgentCodeIn, pTryRunMode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMarkerCutPenaltyListResult> GetRptMarkerCutPenaltyList(string pAgentCodeIn, string pCompNo, string pCageCodeIn, string pRefNo, string pShowSubLevel, string pLineGrp, string pShowOverDueOnly,
                                                           DateTime? pCutOffDate, string pShowLineGrp, string pIncludeOthLineGrp, string pType, string pIOUSource, string pIncludeInactiveAccount = "Y") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptMarkerCutPenaltyListResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMarkerCutPenaltyList(pAgentCodeIn, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pRefNo, pShowOverDueOnly, pCutOffDate, pShowLineGrp, pIncludeOthLineGrp, pLineGrp, pType, pIOUSource, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptSpecialMarkerCutPenaltyLstResult> GetRptSpecialMarkerCutPenaltyLst(string pAgentCodeIn, string pCompNo, string pCageCodeIn, string pRefNo, string pShowSubLevel, string pLineGrp, string pShowOverDueOnly,
                                           DateTime? pCutOffDate, string pShowLineGrp, string pIncludeOthLineGrp, string pType, string pShowByCurrCode, string pIncludeNonSettle, string pIncludeInactiveAccount = "Y") {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));
                XElement _XMLCageCodeIn = new XElement("DataSet", pCageCodeIn.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCageCodeIn", t))));

                List<GetRptSpecialMarkerCutPenaltyLstResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptSpecialMarkerCutPenaltyLst(pAgentCodeIn, pShowSubLevel, _XMLCompNo, _XMLCageCodeIn, pRefNo, pShowOverDueOnly, pCutOffDate, pShowLineGrp, pIncludeOthLineGrp, pLineGrp, pType, pShowByCurrCode, pIncludeNonSettle, pIncludeInactiveAccount).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMarkerCutPenalty_AA77770_ChipTranSumResult> GetRptMarkerCutPenalty_AA77770_ChipTranSum(string pIBType, string pLineGrp, string pLocation, string pLocationGrp, string pShowByCurrCode) {
            try {

                List<GetRptMarkerCutPenalty_AA77770_ChipTranSumResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptMarkerCutPenalty_AA77770_ChipTranSum(pIBType, pLineGrp, pLocation, pLocationGrp, pShowByCurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
        public List<GetActionAuthority_ReportPermissionResult> GetActionAuthority_ReportPermission(string pFunctionCd, long? pUsrRid) {
            List<GetActionAuthority_ReportPermissionResult> _rtnList = new List<GetActionAuthority_ReportPermissionResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(connectionString_rpt)) {
                    _rtnList = _dc.GetActionAuthority_ReportPermission(pFunctionCd, pUsrRid).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetActionAuthority_ReportPermission", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptRollingGiftRatingByPeriodResult> GetRptRollingGiftRatingByPeriod(DateTime pDateTime) {
            try {
                List<GetRptRollingGiftRatingByPeriodResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptRollingGiftRatingByPeriod(pDateTime).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptRollingGiftRatingDtlByPeriodResult> GetRptRollingGiftRatingDtlByPeriod(string pAgentCodeIn, DateTime pDateTime) {
            try {
                List<GetRptRollingGiftRatingDtlByPeriodResult> _return = null;
                using (ReportDataContext _db = new ReportDataContext(connectionString_rpt)) {
                    _return = _db.GetRptRollingGiftRatingDtlByPeriod(pAgentCodeIn, pDateTime).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCheckOutSettleInstantResult> GetCheckOutSettleInstant(decimal? pAmtFm, decimal? pAmtTo, string pAgentCodeIn, string pCompNo,
            string pCurrCode, string pDepositor, DateTime? pFDate, DateTime? pTDate) {
            try {
                XElement _XMLCompNo = new XElement("DataSet", pCompNo.Split(',').ToList().Select(t => new XElement("Record", new XAttribute("wCompNo", t))));

                List<GetRptCheckOutSettleInstantResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptCheckOutSettleInstant(pAmtFm, pAmtTo, pAgentCodeIn, _XMLCompNo, pCurrCode, pDepositor, pFDate, pTDate).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }



        public List<GetRptRoleFunctionList_ByRoleCdResult> GetRptRoleFunctionList_ByRoleCd(string pRoleCd, string pTitle) {
            try {
                List<GetRptRoleFunctionList_ByRoleCdResult> _return = null;
                using (ReportDataContext _spDbCtx = new ReportDataContext(connectionString_rpt)) {
                    _return = _spDbCtx.GetRptRoleFunctionList_ByRoleCd(pRoleCd, pTitle).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }




    }
}
