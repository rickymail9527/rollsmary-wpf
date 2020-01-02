using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// VIP轉碼報表
    /// ExportAtRptTopVIPRollTree
    /// </summary>
    public class AtRptTopVIPRollTreeReport : BaseActiveReport, IActiveReport {

        public AtRptTopVIPRollTreeReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            string pAgentCode = String.Empty;
            int pVIP = 0;
            int pVVIP = 0;
            int pHolder = 0;
            int pGolden = 0;
            int pNormal = 0;

            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentCode"] is string) pAgentCode = __valCollect["pAgentCode"].ToString();
            if (__valCollect["pVIP"] is string) if (!Int32.TryParse(__valCollect["pVIP"].ToString(), out pVIP)) pVIP = -1;
            if (__valCollect["pVVIP"] is string) if (!Int32.TryParse(__valCollect["pVVIP"].ToString(), out pVVIP)) pVVIP = -1;
            if (__valCollect["pHolder"] is string) if (!Int32.TryParse(__valCollect["pHolder"].ToString(), out pHolder)) pHolder = -1;
            if (__valCollect["pGolden"] is string) if (!Int32.TryParse(__valCollect["pGolden"].ToString(), out pGolden)) pGolden = -1;
            if (__valCollect["pNormal"] is string) if (!Int32.TryParse(__valCollect["pNormal"].ToString(), out pNormal)) pNormal = -1;
            var _info = new ReportInfo();
            var _recList = _info.GetTopVIPRollTree(pCompNo, pCageCodeIn, pLineGrp, pAgentCode, pVIP, pVVIP, pHolder, pGolden, pNormal);
            //foreach (spqGetTopVIPRollTreeResult _r in _recList)
            //{
            //    string _separator = "";
            //    string _agentType = "";
            //    if (_r.rHolder == 1)
            //    {
            //        _agentType += Lang.global_txtAgentTypeShare;
            //        _separator = "/";
            //    }
            //    if (_r.rVVIP == 1)
            //    {
            //        _agentType += _separator;
            //        _agentType += Lang.txtVVIP;
            //        _separator = "/";
            //    }
            //    if (_r.rVIP == 1)
            //    {
            //        _agentType += _separator;
            //        _agentType += Lang.txtVIP;
            //        _separator = "/";
            //    }
            //    _r.rAgentCodeIn = _agentType;
            //}
            try {
                //if (_wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Count() >= 0)
                //    pCompaniesStr = _wcf.GetMCompany().Where(q => q.wCompNo == q.wCompNo).First().wCName;
                string _pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                if (_pCompaniesStr != null) {
                    pCompaniesStr = _pCompaniesStr;
                }
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex.Message, ex);
            }

            if (_recList.Count() > 0) {
                AtRptTopVIPRollTree rptTopVIPRollTree = new AtRptTopVIPRollTree();
                rptTopVIPRollTree.SetParam(_recList);
                rptTopVIPRollTree.DataSource = _recList;
                string pLast1MthStr, pLast2MthStr, pLast3MthStr, pLastTree1MthStr, pLastTree2MthStr, pLastTree3MthStr;
                pLast1MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-1).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";
                pLast2MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-2).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";
                pLast3MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-3).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";
                pLastTree1MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-1).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";
                pLastTree2MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-2).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";
                pLastTree3MthStr = DateTime.UtcNow.AddHours(8).AddMonths(-3).ToString("MMM") + DateTime.UtcNow.AddHours(8).ToString("yy") + "(" + Lang.global_txtTenk + ")";

                try {
                    rptTopVIPRollTree.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                    rptTopVIPRollTree.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLast1MthStr", Value = pLast1MthStr, PromptUser = false });
                    rptTopVIPRollTree.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLast2MthStr", Value = pLast2MthStr, PromptUser = false });
                    rptTopVIPRollTree.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLast3MthStr", Value = pLast3MthStr, PromptUser = false });
                    rptTopVIPRollTree.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLastTree1MthStr", Value = pLastTree1MthStr, PromptUser = false });
                    rptTopVIPRollTree.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLastTree2MthStr", Value = pLastTree2MthStr, PromptUser = false });
                    rptTopVIPRollTree.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLastTree3MthStr", Value = pLastTree3MthStr, PromptUser = false });
                    rptTopVIPRollTree.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                    rptTopVIPRollTree.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                    rptTopVIPRollTree.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                } catch (Exception ex) {
                    //SysUtil.WriteEvtLog("error", "ActiveReport-rTopVIPRollTree add Param", ex);
                    AcsUtils.WriteEvtLog(ex.Message, ex);
                }

                rptTopVIPRollTree.Run(false);

                try {
                    ExportPDF(rptTopVIPRollTree.Document);
                } catch (Exception ex) {
                    //SysUtil.WriteEvtLog("error", "ActiveReport-rTopVIPRollTree ExportPDF", ex);
                    AcsUtils.ActiveReportLogAndThrowException(ex.Message, ex);
                }
            } else {
                //PrintNotRecord();
                throw new Exception(Lang.txtMsgNoRecord);
            }
            return EmptyPDFDocument;
        }
    }
}