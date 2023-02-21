using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Share;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 查詢-->轉碼查詢-->tab轉碼查詢->列印
    /// (H-ShowType)轉碼報表    --ok
    /// (D-ShowType)轉碼報表 (細數表-level Group)    --ok
    /// </summary>
    public class AtRptRollingAllReport : BaseActiveReport, IActiveReport {

        public AtRptRollingAllReport(NameValueCollection valCollect, string pShowType) {
            __valCollect = valCollect;
            base.InitParam();
            this.pShowType = pShowType;
        }

        protected string pShowType = string.Empty;

        public byte[] ExportPDFReport() {
            string pRtnCur = "";
            string pChipType = "";
            var _info = new ReportInfo();

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIns = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pSelectedCompany"] is string) pSelectedCompany = __valCollect["pSelectedCompany"].ToString();
            //if (__valCollect["pFDate"] is string) DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            //if (__valCollect["pTDate"] is string) DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            //DateTime? _FromDate = ((__valCollect["pFDate"] is string) && DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate)) ? (DateTime?)pFDate : null;
            //DateTime? _ToDate = ((__valCollect["pTDate"] is string) && DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate)) ? (DateTime?)pTDate : null;
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());// DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString()); //DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAmt"] is string) Decimal.TryParse(__valCollect["pAmt"].ToString(), out pAmt);
            if (__valCollect["pLevelSet"] is string) pLevelSet = __valCollect["pLevelSet"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pRtnCur"] is string) pRtnCur = __valCollect["pRtnCur"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pChipType"] is string) pChipType = __valCollect["pChipType"].ToString();

            int[] _compNoAry2 = StringArrayToIntArray(pSelectedCompany.Split(','));

            try {
                //if (_wcf.GetMCompany().Where(q => _compNoAry2.Contains(q.wCompNo)).Any()) {
                //    pCompaniesStr = string.Join(",", _wcf.GetMCompany().Where(q => _compNoAry2.Contains(q.wCompNo)).Select(q => q.wCName).ToArray<string>());
                //}
                pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pSelectedCompany, StatusType.ALL);
            }
            catch (Exception) {
            }

            AtRptRolling1 rptRolling1 = new AtRptRolling1();
            //
            List<GetRollEnq_GrpResult> _rollEnqListGrp = null;
            List<GetRollEnqResult> _rollEnqList = null;
            string _agentCode = "";
            string _agentCName = "";
            bool _runReport = false;
            if (pLevelSet != "") {
                _rollEnqListGrp = _info.GetRollEnq_Grp(pAgentCodeIns, pSelectedCompany, pFDate, pTDate, pYearMth, (pAmt * 10000), pShowType, pLineGrp, pLevelSet, pRtnCur, pLocationGrp, pChipType).ToList();
                if (_rollEnqListGrp.Count() > 0) {
                    rptRolling1.DataSource = _rollEnqListGrp;
                    foreach (GetRollEnq_GrpResult _data in _rollEnqListGrp) {
                        if (pShowType == "D") {
                            _data.wAgentCode = _data.wDnAgentCode;
                            _data.wAgentCName = _data.wDnAgentCName;
                        }
                        _data.wCashRollC = _data.wCashRollC / 10000;
                        _data.wCashRollS = _data.wCashRollS / 10000;
                        _data.wIOURoll = _data.wIOURoll / 10000;
                        _data.wCIOURoll = _data.wCIOURoll / 10000;
                        _data.wMIOURoll = _data.wMIOURoll / 10000;
                        _data.wTotRollAmt = _data.wTotRollAmt / 10000;
                    }
                    _agentCode = _rollEnqListGrp.FirstOrDefault().wAgentCode;
                    _agentCName = _rollEnqListGrp.FirstOrDefault().wAgentCName;
                    _runReport = true;
                }
            }
            else {
                _rollEnqList = _info.GetRollEnq(pAgentCodeIns, pSelectedCompany, pFDate, pTDate, pYearMth, (pAmt * 10000), "H", pLineGrp, pRtnCur, pLocationGrp, pChipType).ToList();
                if (_rollEnqList.Count() > 0) {
                    rptRolling1.DataSource = _rollEnqList;
                    foreach (GetRollEnqResult _data in _rollEnqList) {
                        _data.wCashRollC = _data.wCashRollC / 10000;
                        _data.wCashRollS = _data.wCashRollS / 10000;
                        _data.wIOURoll = _data.wIOURoll / 10000;
                        _data.wCIOURoll = _data.wCIOURoll / 10000;
                        _data.wMIOURoll = _data.wMIOURoll / 10000;
                        _data.wTotRollAmt = _data.wTotRollAmt / 10000;
                    }
                    _agentCode = _rollEnqList.FirstOrDefault().wAgentCode;
                    _agentCName = _rollEnqList.FirstOrDefault().wAgentCName;
                    _runReport = true;
                }
            }

            //List<spqGetRollEnqResult> _list2 = _rollEnqList.Where(q => q.wRecType == "H").ToList();

            if (_runReport == true) {
                rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                if (pFDate != null || pTDate != null)
                    rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE)), PromptUser = false });
                else
                    rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = pYearMth.Substring(0, 4) + "-" + pYearMth.Substring(4, 2), PromptUser = false });
                rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgent", Value = _agentCName + "(" + _agentCode + ")", PromptUser = false });
                rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rptRolling1.Run(false);

                return ExportPDF(rptRolling1.Document);
                //ExportExcel(rptRolling1.Document, __reportName);
            }
            else {
                return PrintNotRecord();
            }
        }
    }
}