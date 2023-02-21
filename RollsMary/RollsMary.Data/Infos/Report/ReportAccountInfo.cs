using RollsMary.Data.DataContext.ReportAccountContext;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    public class ReportAccountInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollexAcctConnectionString;
        public List<GetRptBalanceSheetResult> GetRptBalanceSheet(int pCompNo, string pDeptCode, DateTime? pFromDate, DateTime? pToDate, string pLineGrp) {
            try {
                List<GetRptBalanceSheetResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptBalanceSheet(pCompNo, pDeptCode, pFromDate, pToDate, pLineGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCOAOptionsResult> GetRptCOAOptions(string pYearMth) {
            try {
                List<GetRptCOAOptionsResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptCOAOptions(pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptLatestCurrentResult> GetRptLatestCurrent() {
            string _yearMth = (DateTime.Now.Year + DateTime.Now.Month).ToString();
            try {
                List<GetRptLatestCurrentResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptLatestCurrent(_yearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptProfitAndLossResult> GetRptProfitAndLoss(int pCompNo, string pDeptCode, DateTime? pFromDate, DateTime? pToDate, string pLineGrp, string pCurrCode, string pLocationGrp, string pSettleCurrCode) {
            try {
                List<GetRptProfitAndLossResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptProfitAndLoss(pCompNo, pDeptCode, pFromDate, pToDate, pLineGrp, pCurrCode, pLocationGrp, pSettleCurrCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptVouDtlEventCodeResult> GetRptEventCodeOptions(string pEventCode) {
            try {
                List<GetRptVouDtlEventCodeResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptVouDtlEventCode(pEventCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptVouListResult> GetRptVouList(int pVouId, string pYearMth, string pVouNo, string pLocationGrp) {
            try {
                List<GetRptVouListResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptVouList(pVouId, pYearMth, pVouNo, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptYearMthVouDtlReportResult> GetRptYearMthVouDtlReport(string pYearMth) {
            try {
                List<GetRptYearMthVouDtlReportResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptYearMthVouDtlReport(pYearMth).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        // --vwCompExpShare
        public List<GetRptCompExpShareResult> GetRptCompExpShare(decimal pShareRate, int pCompNo, string pLocationGrp) {
            try {
                List<GetRptCompExpShareResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptCompExpShare(pShareRate, pCompNo, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCompExpShareResult> GetRptCompExpShare(decimal pShareRate) {
            return GetRptCompExpShare(pShareRate, 0, string.Empty);
        }

        public List<GetRptGlDeptResult> GetRptGlDept(string pDeptCode) {
            try {
                List<GetRptGlDeptResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptGlDept(pDeptCode).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptVouDtlResult> GetRptVouDtl(string _accCode, int pCompNo, string pDeptCode, string pYearMth, string pLocationGrp, int _vouId, int pPageNum, int pPageSize) {
            try {
                List<GetRptVouDtlResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptVouDtl(_accCode, pCompNo, pDeptCode, pYearMth, pLocationGrp, _vouId, pPageNum, pPageSize).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptCompExpShareGrpListResult> GetRptCompExpShareGrpList(string pYearMth, int pCompNo, string pLocationGrp) {
            try {
                List<GetRptCompExpShareGrpListResult> _return = null;
                using (ReportAccountDataContext _db = new ReportAccountDataContext(connectionString)) {
                    _return = _db.GetRptCompExpShareGrpList(pYearMth, pCompNo, pLocationGrp).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptRoleProgDtlListResult> GetRptRoleProgDtlList(string pRoleCd, string pProgCd, string pType) {
            try {
                List<GetRptRoleProgDtlListResult> _return = null;
                using (ReportAccountDataContext _dc = new ReportAccountDataContext(connectionString)) {
                    _return = _dc.GetRptRoleProgDtlList(pRoleCd, pProgCd, pType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetSysPeriodListResult> GetSysPeriodList() {
            try {
                List<GetSysPeriodListResult> _return = null;
                using (ReportAccountDataContext _dc = new ReportAccountDataContext(connectionString)) {
                    _return = _dc.GetSysPeriodList().ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptAccountRateDiffResult> GetRptAccountRateDiff(string pLocationGrp, int pCompNo, string pAgentCodeIn, DateTime pFDate, DateTime pTDate, string pLineGrp, string pChipType) {
            try {
                List<GetRptAccountRateDiffResult> _return = null;
                using (ReportAccountDataContext _dc = new ReportAccountDataContext(connectionString)) {
                    _dc.CommandTimeout = 20 * 60;
                    _return = _dc.GetRptAccountRateDiff(pLocationGrp, pCompNo, pAgentCodeIn, pFDate, pTDate, pLineGrp, pChipType).ToList();
                    //_return = _dc.GetRptAccountRateDiff("philip02", 0, "", pFDate, pTDate, "").ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }
    }
}