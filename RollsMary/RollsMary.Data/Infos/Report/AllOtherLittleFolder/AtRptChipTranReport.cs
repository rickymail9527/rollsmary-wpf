using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Share;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 報表-->存碼報表
    /// ExportAtRptChipTran
    /// </summary>
    public class AtRptChipTranReport : BaseActiveReport, IActiveReport {

        public AtRptChipTranReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            //if (__valCollect["pFDate"] is string) DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            //if (__valCollect["pTDate"] is string) DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            var _info = new ReportInfo();
            try {
                //if (_wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Any()) {
                //    pCompaniesStr = string.Join(",", _wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Select(q => q.wCName).ToArray<string>());
                //}
                pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);
            }
            catch (Exception) {
            }

            AtRptChipTran rpt = new AtRptChipTran();
            rpt.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
            rpt.SetParam(pCompaniesStr);
            if (pDate != null)
                pDate = pDate.AddDays(1).AddSeconds(-1);
            List<GetRptChipTranResult> _chipTranDataLst = _info.GetRptChipTran(pLineGrp, pCompNo, pAgentCodeIns, pType, pFDate, pTDate).OrderBy(c => c.wAgentCode).ThenBy(c => c.wCompanyCName).ToList();
            if (_chipTranDataLst.Count() > 0) {
                foreach (var item in _chipTranDataLst) {
                    item.wTotSetAmt_Cash = item.wTotSetAmt_Cash / 10000;
                    if (!__isMacauTime) {
                        foreach (GetRptChipTranResult _rec in _chipTranDataLst) {
                            if (_rec.wCurDateTime != null) {
                                _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                            }
                        }
                    }
                }
                rpt.DataSource = _chipTranDataLst;

                rpt.Run(false);

                return ExportPDF(rpt.Document);
            }
            else {
                PrintNotRecord();
                return EmptyPDFDocument;
            }
        }
    }
}