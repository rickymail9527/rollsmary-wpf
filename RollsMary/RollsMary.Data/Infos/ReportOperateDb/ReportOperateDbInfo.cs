using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportOperateDbContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Data.Helpers;

namespace RollsMary.Data.Infos.ReportOperateDb {
    public class ReportOperateDbInfo {
        private string connectionString = RollsMary.Data.Properties.Settings.Default.RollsMary_OperateConnectionString;
        public ReportOperateDbInfo() {
            //InitSysInfo.Instance.Init();
        }
        
        //GetRptOperateWinLossCustResult
        public List<GetRptOperateWinLossCustResult> GetRptOperateWinLossCust(string pAgentCodeIn, DateTime? pFDate, DateTime? pTDate, string pShowCompWinLoss,
                                                        string pShowType, int? pIntroduceMode, long? pOperateCompRID) {
            try {
                List<GetRptOperateWinLossCustResult> _return = null;
                using (ReportOperateDbDataContext _db = new ReportOperateDbDataContext(connectionString)) {
                    _return = _db.GetRptOperateWinLossCust(pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceMode, pOperateCompRID).ToList();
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
                using (ReportOperateDbDataContext _db = new ReportOperateDbDataContext(connectionString)) {
                    _return = _db.GetRptOperateWinLossComp(pType, pOperateCompRID, pAgentCodeIn, pFDate, pTDate, pShowType).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }


        public List<GetRptOperateCapitalByMonthlyResult> GetRptOperateCapitalByMonthly(string pAgentCodeIn, string pYearMth, DateTime? pFromDate, DateTime? pToDate, string pIsSummary, int? pIntroduceMode,long? pOperateCompRID) {
            try {
                List<GetRptOperateCapitalByMonthlyResult> _return = null;
                using (ReportOperateDbDataContext _db = new ReportOperateDbDataContext(connectionString)) {
                    _return = _db.GetRptOperateCapitalByMonthly(pAgentCodeIn, pYearMth,pFromDate, pToDate, pIsSummary, pIntroduceMode, pOperateCompRID).ToList();
                }
                return _return;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

        public List<GetRptMOperateCompResult> GetMOperateCompList(long? pRowId, string pCompGroup, char? pStatus, char? pIsoutside) {
            try {
                List<GetRptMOperateCompResult> _rslt = null;
                using (ReportOperateDbDataContext _spDbCtx = new ReportOperateDbDataContext()) {
                    _rslt = _spDbCtx.GetRptMOperateComp(pRowId, pCompGroup, pStatus, pIsoutside).ToList();
                }
                return _rslt;
            } catch (Exception _ex) {
                throw new Exception(_ex.Message);
            }
        }

    }
}
