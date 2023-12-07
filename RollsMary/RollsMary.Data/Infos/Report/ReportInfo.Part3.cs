using RollsMary.Data.DataContext.SUNERP.ReportContext;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Data.Infos {
    public partial class ReportInfo {
        public List<GetRptGiftTranResult> GetRptGiftTran(string pFilterJson) {
            List<GetRptGiftTranResult> _rtnList = new List<GetRptGiftTranResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetRptGiftTran(pFilterJson, null, null).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetActionAuthority_ReportPermission", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptGiftSummaryResult> GetRptGiftSummary(ref string pGiftTicketLstJSON) {
            List<GetRptGiftSummaryResult> _rtnList = new List<GetRptGiftSummaryResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetRptGiftSummary(ref pGiftTicketLstJSON).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetActionAuthority_ReportPermission", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptGiftApprovalRecordsResult> GetRptGiftApprovalRecords(string pFilterJson) {
            List<GetRptGiftApprovalRecordsResult> _rtnList = new List<GetRptGiftApprovalRecordsResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetRptGiftApprovalRecords(pFilterJson).ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetActionAuthority_ReportPermission", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

        public List<GetRptGiftTicketLstResult> GetRptGiftTicketLst(RequestModels.OnlyBaseRt pRt) {
            List<GetRptGiftTicketLstResult> _rtnList = new List<GetRptGiftTicketLstResult>();
            try {
                using (ReportDataContext _dc = new ReportDataContext(SUNERPconnectionString_rpt)) {
                    _rtnList = _dc.GetRptGiftTicketLst().ToList();
                }
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog("GetActionAuthority_ReportPermission", _ex);
                throw new Exception(_ex.Message);
            }
            return _rtnList;
        }

    }
}

