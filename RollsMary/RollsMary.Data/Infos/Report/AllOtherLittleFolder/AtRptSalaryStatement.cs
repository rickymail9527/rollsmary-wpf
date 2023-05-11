using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Globalization;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 201604 新版綜合碼佣糧單
    /// ExportAtRptSalaryStatement
    /// </summary>
    public class AtRptSalaryStatement : BaseActiveReport, IActiveReport {
        private string __year = "";
        private string __month = "";
        private string __AgentCode_Display = "";
        private string __AgentCode = "";
        private List<GetMthEndFxRateByYearMth_ReportResult> __rateList;
        private string __rptYear = "";
        private string __rptMonth = "";
        private string __rptAgentName = "";
        private string __rptAccountTypeName = "";

        private Bitmap __watermark;

        private List<GetRptLangResult> __langList;
        private List<GetLookUpLangResult> __lookupLangList;
        private List<GetRptCompNameByLangResult> __compNameByLang;
        private string __langCode;
        private ReportInfo __info;
        private string __rptPrintTime = "";


        public AtRptSalaryStatement(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
            __info = new ReportInfo();
        }

        public byte[] ExportPDFReport() {
            string _useOldFormat = "N";
            string _LocationGrp = "";

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pUseOldFormat"] is string) _useOldFormat = __valCollect["pUseOldFormat"].ToString();
            if (__valCollect["pLocationGrp"] is string) _LocationGrp = __valCollect["pLocationGrp"].ToString();
            //2019-08-13 OP#32688 UE糧單 
            //NOTE: 2023-03-14 變更成 ExportAtRptSalaryStatement_StartEmpire
            if (__IsTelB) {
                //return ExportAtRptSalaryStatement_UE();
                return ExportAtRptSalaryStatement_StarEmpire();
            }
            else {
                return ExportAtRptSalaryStatement();
                //return ExportAtRptSalaryStatement_StarEmpire();
            }
        }

        private byte[] ExportAtRptSalaryStatement() {
            List<GetCountryListResult> _locGrpLst = __info.GetCountryList();
            string pLocationGrp = "";
            string pTryRunMode = "";
            string pIsIncludeSummaryDownDtl = "Y";
            string pIsIncludeFoodDrinkBF = "Y";
            string pIsIncludeMarkerRpt = "Y";
            string pIsIncludeExpenseBF = "Y";
            string pIsIncludeMthEndExpense = "Y";
            string pIsIncludeRewards = "Y";
            string pIsIncludeTripPoint = "Y";
            string pLocationGrpDtl = "";
            string pIsExtraComm = "N";

            //  string _txtTitleName, _txtFullName, _txtC_Comm, _txtS_Comm, _txtI_Comm, _txtTotal;

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pWatermark"] is string) pWatermark = __valCollect["pWatermark"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pTryRunMode"] is string) pTryRunMode = __valCollect["pTryRunMode"].ToString();
            if (__valCollect["pIsIncludeSummaryDownDtl"] is string) pIsIncludeSummaryDownDtl = __valCollect["pIsIncludeSummaryDownDtl"].ToString();
            if (__valCollect["pIsIncludeFoodDrinkBF"] is string) pIsIncludeFoodDrinkBF = __valCollect["pIsIncludeFoodDrinkBF"].ToString();
            if (__valCollect["pIsIncludeMarkerRpt"] is string) pIsIncludeMarkerRpt = __valCollect["pIsIncludeMarkerRpt"].ToString();
            if (__valCollect["pIsIncludeExpenseBF"] is string) pIsIncludeExpenseBF = __valCollect["pIsIncludeExpenseBF"].ToString();
            if (__valCollect["pIsIncludeMthEndExpense"] is string) pIsIncludeMthEndExpense = __valCollect["pIsIncludeMthEndExpense"].ToString();
            if (__valCollect["pIsIncludeRewards"] is string) pIsIncludeRewards = __valCollect["pIsIncludeRewards"].ToString();
            //if (__valCollect["pIsIncludeTripPoint"] is string) pIsIncludeTripPoint = __valCollect["pIsIncludeTripPoint"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pLocationGrpDtl"] is string) pLocationGrpDtl = __valCollect["pLocationGrpDtl"].ToString();
            if (__valCollect["pIsExtraComm"] is string) pIsExtraComm = __valCollect["pIsExtraComm"].ToString();

            Bitmap _watermark = new Bitmap(1000, 800);
            Graphics _g = Graphics.FromImage(_watermark);
            StringFormat _strFormat = new StringFormat();
            _strFormat.Alignment = StringAlignment.Center;
            _strFormat.LineAlignment = StringAlignment.Center;
            _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormat);
            rotateImage(_watermark, 45);

            __watermark = _watermark;

            GetAgentByAgentCodeIn_ReportResult _mAgent = __info.GetAgentByAgentCodeIn_Report(pAgentCodeIns).FirstOrDefault();
            __rateList = __info.GetMthEndFxRateByYearMth_Report(pYearMth);


            __year = pYearMth.Substring(0, 4);
            __month = pYearMth.Substring(4, 2);
            __AgentCode_Display = _mAgent.wAgentCode_Display;
            __AgentCode = _mAgent.wAgentCode;
            __langCode = pLangCode;
            if (__langCode == "en-GB" || __langCode == "ko-KR" || __langCode == "th-TH") {
                string _fullMonthName = new DateTime(2016, Int32.Parse(__month), 1).ToString("MMMM", CultureInfo.InvariantCulture);
                __rptYear = __year;
                __rptMonth = _fullMonthName;
                __rptAccountTypeName = "Identity: " + GetAccountTypeLevelName(_mAgent.wAccountType);
                __rptAgentName = string.IsNullOrEmpty(_mAgent.wEName) ? _mAgent.wCName : _mAgent.wEName;
            }
            else if (__langCode == "ja-JP") {
                __rptYear = __year + " 年";
                __rptMonth = __month + " 月";
                __rptAccountTypeName = "身分: " + _mAgent.wAccountTypeCName;
                __rptAgentName = _mAgent.wCName;
            }
            else {        // default for ja-JP and zh-TW
                __rptYear = __year + " 年";
                __rptMonth = __month + " 月";
                __rptAccountTypeName = "身份: " + _mAgent.wAccountTypeCName;
                __rptAgentName = _mAgent.wCName;
            }



            // New Salary statement active report template
            AtRptSalaryStatement_Summary rptSalaryStatementSummary = new AtRptSalaryStatement_Summary();
            AtRptSalaryStatement_Summary_ExtraComm rptSalaryStatementSummary_ExtraComm = new AtRptSalaryStatement_Summary_ExtraComm();

            #region 第一部份 - 佣金表概要_final
            List<GetSettleTranSummary_ReportResult> _settleTranSummary = __info.GetSettleTranSummary_Report(pYearMth, pAgentCodeIns, pTryRunMode);
            List<GetSettleTranSumLastSixMth_ReportResult> _settleTranSumLastSixMth = __info.GetSettleTranSumLastSixMth_Report(pYearMth, pAgentCodeIns, pTryRunMode);
            List<GetMthEndAgentRanking_ReportResult> _mthEndAgentRanking = __info.GetMthEndAgentRanking_Report(pYearMth, pAgentCodeIns, pTryRunMode);

            // For Part 1,2,3,4
            List<GetSettleTranDtl_ReportResult> _settleTranDtl = __info.GetSettleTranDtl_Report(pYearMth, pAgentCodeIns, pTryRunMode);

            // For Part 1 Rolling subReport
            List<GetSettleTranDtlCount_ReportResult> _etSettleTranDtlCountList = __info.GetSettleTranDtlCount_Report(pYearMth, pAgentCodeIns, pTryRunMode);

            // For Part 1 BFPoint subReport
            List<GetBFPointSummary_ReportResult> _BFPointSummaryList = __info.GetBFPointSummary_Report(pAgentCodeIns, __year, __month);

            // Get lang list record
            __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_Summary");

            __lookupLangList = __info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" || q.wType == "TT_LOCATION" || q.wType == "TT_LINEGRP" || q.wType == "TT_EXPENSE_TYPE").ToList();

            __compNameByLang = __info.GetRptCompNameByLang(pLangCode).ToList();

            List<GetRptLangResult> _PointLangList = __info.GetRptLang(__langCode, "SalaryStatementSum_PointSub");
            List<GetRptLangResult> _RollLangList = __info.GetRptLang(__langCode, "SalaryStatementSum_RollSub");

            if (pIsExtraComm == "Y") {
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                rptSalaryStatementSummary_ExtraComm.SetParam(_settleTranSummary, _settleTranDtl, _settleTranSumLastSixMth, _etSettleTranDtlCountList,
                                                    _BFPointSummaryList, _mthEndAgentRanking, __langList, __langCode, _PointLangList, _RollLangList);

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatementSummary_ExtraComm.Watermark = _watermark;
                rptSalaryStatementSummary_ExtraComm.Run(false);
            }
            else {
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                rptSalaryStatementSummary.SetParam(_settleTranSummary, _settleTranDtl, _settleTranSumLastSixMth, _etSettleTranDtlCountList,
                                                    _BFPointSummaryList, _mthEndAgentRanking, __langList, __langCode, _PointLangList, _RollLangList);

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatementSummary.Watermark = _watermark;
                rptSalaryStatementSummary.Run(false);
            }

            #endregion

            #region 第二部份 - 全線碼佣(按地區分)
            AtRptSalaryStatement_CommAll rptSalaryStatement_CommAll = new AtRptSalaryStatement_CommAll();
            AtRptSalaryStatement_CommAll_ExtraComm rptSalaryStatement_CommAll_ExtraComm = new AtRptSalaryStatement_CommAll_ExtraComm();

            // Get lang list record
            __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_CommAll");

            if (pIsExtraComm == "Y") {
                rptSalaryStatement_CommAll_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatement_CommAll_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatement_CommAll_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatement_CommAll_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatement_CommAll_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
            }
            else {
                rptSalaryStatement_CommAll.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatement_CommAll.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatement_CommAll.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatement_CommAll.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatement_CommAll.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
            }


            var _rptSalaryStatement_CommAll_DataList = _settleTranDtl
                                    .GroupBy(g => new { g.wDataSource, g.wLocationType, g.wCurrCode, g.wCommSettleCurrCode })
                                    .Select(cl => new {
                                        wDataSource = cl.First().wDataSource,
                                        //wLocationType = "(" + ((__langCode == "en-US") ? (cl.First().wLocationTypeEName) : (cl.First().wLocationType)) + ")",
                                        wLocationType = cl.First().wLocationTypeEName,
                                        wCurrCode = cl.First().wCurrCode,
                                        wCommSettleCurrCode = cl.First().wCommSettleCurrCode,
                                        wAgentAll_RollOrg = (cl.Sum(c => c.wAgentAll_RollOrg) ?? 0) / 10000,
                                        wAgentAll_RollOrgHKD = (cl.Sum(c => c.wAgentAll_RollOrgHKD) ?? 0) / 10000,
                                        wDnAgentAll_RollOrg = (cl.Sum(c => c.wDnAgentAll_RollOrg) ?? 0) / 10000,
                                        wDnAgentAll_RollOrgHKD = (cl.Sum(c => c.wDnAgentAll_RollOrgHKD) ?? 0) / 10000,
                                        wAllAgent_RollOrg = (cl.Sum(c => c.wAllAgent_RollOrg) ?? 0) / 10000,
                                        wAllAgent_RollOrgHKD = (cl.Sum(c => c.wAllAgent_RollOrgHKD) ?? 0) / 10000,
                                        wAgentAll_CommOrg = cl.Sum(c => c.wAgentAll_CommOrg) ?? 0,
                                        wAgentAll_CommOrgHKD = cl.Sum(c => c.wAgentAll_CommOrgHKD) ?? 0,
                                        wDnAgentAll_CommOrg = cl.Sum(c => c.wDnAgentAll_CommOrg) ?? 0,
                                        wDnAgentAll_CommOrgHKD = cl.Sum(c => c.wDnAgentAll_CommOrgHKD) ?? 0,
                                        wAllAgent_CommOrg = cl.Sum(c => c.wAllAgent_CommOrg) ?? 0,
                                        wAllAgent_CommOrgHKD = cl.Sum(c => c.wAllAgent_CommOrgHKD) ?? 0,
                                        wAgentAll_ExtraComm = cl.Sum(c => c.wAgentAll_ExtraComm) ?? 0,
                                        wAgentAll_ExtraCommHKD = cl.Sum(c => c.wAgentAll_ExtraCommHKD) ?? 0,
                                        //2018-10-23 OP#22639,特批佣金 分拆為"本月應得" & 上月所得 & "本月保留" & "本月扣減"
                                        wAgentAll_ExtraCommBF = cl.Sum(c => c.wAgentAll_ExtraCommBF) ?? 0,
                                        wAgentAll_ExtraCommBFHKD = cl.Sum(c => c.wAgentAll_ExtraCommBFHKD) ?? 0,
                                        wAgentAll_ExtraComm_CurHold = cl.Sum(c => c.wAgentAll_ExtraComm_CurHold) ?? 0,
                                        wAgentAll_ExtraComm_CurHoldHKD = cl.Sum(c => c.wAgentAll_ExtraComm_CurHoldHKD) ?? 0,
                                        wAgentAll_ExtraComm_CurExpire = cl.Sum(c => c.wAgentAll_ExtraComm_CurExpire) ?? 0,
                                        wAgentAll_ExtraComm_CurExpireHKD = cl.Sum(c => c.wAgentAll_ExtraComm_CurExpireHKD) ?? 0,
                                        //wAgentAll_HoldComm = cl.Sum(c => c.wAgentAll_HoldComm) ?? 0,
                                        //wAgentAll_HoldCommHKD = cl.Sum(c => c.wAgentAll_HoldCommHKD) ?? 0,

                                        wAgentAll_CommSettle = cl.Sum(c => c.wAgentAll_CommSettle) ?? 0,
                                        wAgentAll_CommSettleHKD = cl.Sum(c => c.wAgentAll_CommSettleHKD) ?? 0,
                                        wDnAgentAll_CommSettle = cl.Sum(c => c.wDnAgentAll_CommSettle) ?? 0,
                                        wDnAgentAll_CommSettleHKD = cl.Sum(c => c.wDnAgentAll_CommSettleHKD) ?? 0,
                                        wAllAgent_CommSettle = cl.Sum(c => c.wAllAgent_CommSettle) ?? 0,
                                        wAllAgent_CommSettleHKD = cl.Sum(c => c.wAllAgent_CommSettleHKD) ?? 0
                                    })
                                    .OrderByDescending(o => o.wDataSource).ToList();


            if (pIsExtraComm == "Y") {
                rptSalaryStatement_CommAll_ExtraComm.SetParam(__langList, __langCode);
                rptSalaryStatement_CommAll_ExtraComm.DataSource = _rptSalaryStatement_CommAll_DataList;

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_CommAll_ExtraComm.Watermark = _watermark;
                rptSalaryStatement_CommAll_ExtraComm.Run(false);

                rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalaryStatement_CommAll_ExtraComm.Document.Pages);
            }
            else {
                rptSalaryStatement_CommAll.SetParam(__langList, __langCode);
                rptSalaryStatement_CommAll.DataSource = _rptSalaryStatement_CommAll_DataList;

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_CommAll.Watermark = _watermark;
                rptSalaryStatement_CommAll.Run(false);

                rptSalaryStatementSummary.Document.Pages.AddRange(rptSalaryStatement_CommAll.Document.Pages);
            }
            #endregion

            #region 第三部份 - 澳門碼佣明細
            AtRptSalaryStatement_CommLocal rptSalaryStatement_CommLocal = new AtRptSalaryStatement_CommLocal();
            AtRptSalaryStatement_CommLocal_ExtraComm rptSalaryStatement_CommLocal_ExtraComm = new AtRptSalaryStatement_CommLocal_ExtraComm();


            // Get lang list record
            __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_CommLocal");

            if (pIsExtraComm == "Y") {
                rptSalaryStatement_CommLocal_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatement_CommLocal_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatement_CommLocal_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatement_CommLocal_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatement_CommLocal_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
            }
            else {
                rptSalaryStatement_CommLocal.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatement_CommLocal.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatement_CommLocal.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatement_CommLocal.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatement_CommLocal.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
            }

            List<GetSettleTranDtl_ReportResult> _local = _settleTranDtl.Where(w => w.wDataSource == "LOCAL").OrderBy(o => o.wCurrCode).ToList();
            foreach (var item in _local) {

                //if (__compNameByLang.Where(q => q.wCompNo == item.wCompNo).Any())
                //    item.wCompCName = __compNameByLang.Where(q => q.wCompNo == item.wCompNo).FirstOrDefault().wName;
                if (__compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).Any())
                    item.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).FirstOrDefault().wCageName;
                item.wAgentC_RollOrg = item.wAgentC_RollOrg / 10000;
                item.wAgentC_RollOrgHKD = item.wAgentC_RollOrgHKD / 10000;
                item.wAgentS_RollOrg = item.wAgentS_RollOrg / 10000;
                item.wAgentS_RollOrgHKD = item.wAgentS_RollOrgHKD / 10000;
                item.wAgentMI_RollOrg = item.wAgentMI_RollOrg / 10000;
                item.wAgentMI_RollOrgHKD = item.wAgentMI_RollOrgHKD / 10000;
                item.wAgentTotIOU_RollOrg = item.wAgentTotIOU_RollOrg / 10000;
                item.wAgentTotIOU_RollOrgHKD = item.wAgentTotIOU_RollOrgHKD / 10000;
                item.wAgentAll_RollOrg = item.wAgentAll_RollOrg / 10000;
                item.wAgentAll_RollOrgHKD = item.wAgentAll_RollOrgHKD / 10000;
                item.wDnAgentAll_RollOrg = item.wDnAgentAll_RollOrg / 10000;
                item.wDnAgentAll_RollOrgHKD = item.wDnAgentAll_RollOrgHKD / 10000;
                item.wAllAgent_RollOrg = item.wAllAgent_RollOrg / 10000;
                item.wAllAgent_RollOrgHKD = item.wAllAgent_RollOrgHKD / 10000;
            }


            if (pIsExtraComm == "Y") {
                rptSalaryStatement_CommLocal_ExtraComm.SetParam(__langList, __langCode, __lookupLangList);
                rptSalaryStatement_CommLocal_ExtraComm.DataSource = _local;

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_CommLocal_ExtraComm.Watermark = _watermark;

                rptSalaryStatement_CommLocal_ExtraComm.Run(false);
                rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalaryStatement_CommLocal_ExtraComm.Document.Pages);
            }
            else {
                rptSalaryStatement_CommLocal.SetParam(__langList, __langCode, __lookupLangList);
                rptSalaryStatement_CommLocal.DataSource = _local;

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_CommLocal.Watermark = _watermark;

                rptSalaryStatement_CommLocal.Run(false);
                rptSalaryStatementSummary.Document.Pages.AddRange(rptSalaryStatement_CommLocal.Document.Pages);
            }

            #endregion

            #region 第四部份 - 墨_韓碼佣明細
            AtRptSalaryStatement_CommForeign rptSalaryStatement_CommForeign = new AtRptSalaryStatement_CommForeign();
            AtRptSalaryStatement_CommForeign_ExtraComm rptSalaryStatement_CommForeign_ExtraComm = new AtRptSalaryStatement_CommForeign_ExtraComm();


            // Get lang list record
            __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_CommFor");

            if (pIsExtraComm == "Y") {
                rptSalaryStatement_CommForeign_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatement_CommForeign_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatement_CommForeign_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatement_CommForeign_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatement_CommForeign_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
            }
            else {
                rptSalaryStatement_CommForeign.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatement_CommForeign.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatement_CommForeign.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatement_CommForeign.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatement_CommForeign.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
            }



            List<GetSettleTranDtl_ReportResult> _foreign = _settleTranDtl.Where(w => w.wDataSource == "FOREIGN").OrderBy(o => o.wCurrCode).ToList();
            foreach (var item in _foreign) {
                //if (__compNameByLang.Where(q => q.wCompNo == item.wCompNo).Any())
                //    item.wCompCName = __compNameByLang.Where(q => q.wCompNo == item.wCompNo).FirstOrDefault().wName;
                if (__compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).Any())
                    item.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).FirstOrDefault().wCageName;
                item.wAgentC_RollOrg = item.wAgentC_RollOrg / 10000;
                item.wAgentC_RollOrgHKD = item.wAgentC_RollOrgHKD / 10000;
                item.wAgentS_RollOrg = item.wAgentS_RollOrg / 10000;
                item.wAgentS_RollOrgHKD = item.wAgentS_RollOrgHKD / 10000;
                item.wAgentMI_RollOrg = item.wAgentMI_RollOrg / 10000;
                item.wAgentMI_RollOrgHKD = item.wAgentMI_RollOrgHKD / 10000;
                item.wAgentTotIOU_RollOrg = item.wAgentTotIOU_RollOrg / 10000;
                item.wAgentTotIOU_RollOrgHKD = item.wAgentTotIOU_RollOrgHKD / 10000;
                item.wAgentAll_RollOrg = item.wAgentAll_RollOrg / 10000;
                item.wAgentAll_RollOrgHKD = item.wAgentAll_RollOrgHKD / 10000;
                item.wDnAgentAll_RollOrg = item.wDnAgentAll_RollOrg / 10000;
                item.wDnAgentAll_RollOrgHKD = item.wDnAgentAll_RollOrgHKD / 10000;
                item.wAllAgent_RollOrg = item.wAllAgent_RollOrg / 10000;
                item.wAllAgent_RollOrgHKD = item.wAllAgent_RollOrgHKD / 10000;
            }


            if (pIsExtraComm == "Y") {
                rptSalaryStatement_CommForeign_ExtraComm.SetParam(__langList, __langCode);
                rptSalaryStatement_CommForeign_ExtraComm.DataSource = _foreign;

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_CommForeign_ExtraComm.Watermark = _watermark;

                rptSalaryStatement_CommForeign_ExtraComm.Run(false);

                rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalaryStatement_CommForeign_ExtraComm.Document.Pages);
            }
            else {
                rptSalaryStatement_CommForeign.SetParam(__langList, __langCode);
                rptSalaryStatement_CommForeign.DataSource = _foreign;

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_CommForeign.Watermark = _watermark;

                rptSalaryStatement_CommForeign.Run(false);

                rptSalaryStatementSummary.Document.Pages.AddRange(rptSalaryStatement_CommForeign.Document.Pages);
            }
            #endregion

            #region OP#21076, M特批佣金明細
            if (pIsExtraComm == "Y") {
                var specialCommlst = __info.GetRptSettleTranIOUSpecialComm(pYearMth, pAgentCodeIns, pTryRunMode);
                if (specialCommlst != null && specialCommlst.Count > 0) {
                    AtRptSalaryStatement_MSpecDiffComm rptSalaryStatement_MSpecDiffComm = new AtRptSalaryStatement_MSpecDiffComm();
                    __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_MSpecDiffComm");

                    rptSalaryStatement_MSpecDiffComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                    rptSalaryStatement_MSpecDiffComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                    rptSalaryStatement_MSpecDiffComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                    rptSalaryStatement_MSpecDiffComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                    rptSalaryStatement_MSpecDiffComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                    foreach (var item in specialCommlst) {
                        item.wRolling = item.wRolling == 0 ? null : item.wRolling / 10000;
                        item.wMarkerAmt = item.wMarkerAmt == 0 ? null : item.wMarkerAmt / 10000;
                        item.wSpecialComm = item.wSpecialComm == 0 ? null : item.wSpecialComm / 10000;
                    }

                    rptSalaryStatement_MSpecDiffComm.SetParam(__langList, __langCode);
                    rptSalaryStatement_MSpecDiffComm.DataSource = specialCommlst;
                    if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_MSpecDiffComm.Watermark = _watermark;
                    rptSalaryStatement_MSpecDiffComm.Run(false);
                    rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalaryStatement_MSpecDiffComm.Document.Pages);
                    //rptSalaryStatementSummary.Document.Pages.AddRange(rptSalaryStatement_MSpecDiffComm.Document.Pages);
                }
            }
            #endregion

            #region 2019-07-30 OP#31645, Poker佣金明細
            var pokerCommlst = __info.GetSettleTranPokerComm_Report(pYearMth, pAgentCodeIns, pTryRunMode);
            if (pokerCommlst != null && pokerCommlst.Count > 0) {
                AtRptSalaryStatement_MPokerComm rptSalaryStatement_MPokerComm = new AtRptSalaryStatement_MPokerComm();
                __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_MPokerComm");

                rptSalaryStatement_MPokerComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatement_MPokerComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatement_MPokerComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatement_MPokerComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatement_MPokerComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                foreach (var item in pokerCommlst) {
                    item.wTotalCashAmt = item.wTotalCashAmt / 10000;
                    item.wTotalIOUAmt = item.wTotalIOUAmt / 10000;
                    item.wTotalCommAmt = item.wTotalCommAmt / 10000;
                }

                rptSalaryStatement_MPokerComm.SetParam(__langList, __langCode);
                rptSalaryStatement_MPokerComm.DataSource = pokerCommlst;
                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_MPokerComm.Watermark = _watermark;
                rptSalaryStatement_MPokerComm.Run(false);


                if (pIsExtraComm == "Y") {
                    rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalaryStatement_MPokerComm.Document.Pages);
                }
                else {
                    rptSalaryStatementSummary.Document.Pages.AddRange(rptSalaryStatement_MPokerComm.Document.Pages);
                }
            }
            #endregion

            var _sysTable = __info.GetRptSysTableFirst("IS_MTHEND_BPLAYCOMMRPT_NEWLAYOUT");
            string _useNewLayout = string.Empty;
            if (_sysTable != null) {
                _useNewLayout = _sysTable.wValue;
            }

            if (_useNewLayout == "Y") {
                #region OP#15248, 新B數細數表
                List<GetBPlayCommissionSummaryResult> _bPlayCommSumLst = new List<GetBPlayCommissionSummaryResult>();
                _bPlayCommSumLst = __info.GetBPlayCommissionSummary(pYearMth, pAgentCodeIns, pTryRunMode);
                if (_bPlayCommSumLst.Any()) {

                    AtRptSalaryStatement_BPlaySummary rptBPlayCommissionSummary = new AtRptSalaryStatement_BPlaySummary();

                    // Get lang list record
                    __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_CommDtlB");

                    rptBPlayCommissionSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                    rptBPlayCommissionSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                    rptBPlayCommissionSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                    rptBPlayCommissionSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                    rptBPlayCommissionSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                    foreach (var item in _bPlayCommSumLst) {
                        //if (__compNameByLang.Where(q => q.wCompNo == item.wCompNo).Any())
                        //    item.wCompCName = __compNameByLang.Where(q => q.wCompNo == item.wCompNo).FirstOrDefault().wName;
                        if (__compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).Any())
                            item.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).FirstOrDefault().wCageName;
                        item.wCashRoll = item.wCashRoll == 0 ? null : item.wCashRoll / 10000;
                        item.wCapitalRoll = item.wCapitalRoll == 0 ? null : item.wCapitalRoll / 10000;
                        item.wMIRoll = item.wMIRoll == 0 ? null : item.wMIRoll / 10000;
                        item.wMCashRoll = item.wMCashRoll == 0 ? null : item.wMCashRoll / 10000;
                        item.wIOURoll = item.wIOURoll == 0 ? null : item.wIOURoll / 10000;
                        item.wCIOURoll = item.wCIOURoll == 0 ? null : item.wCIOURoll / 10000;
                        item.wRollSum = item.wRollSum == 0 ? null : item.wRollSum / 10000;
                        item.wSettleCommission = item.wSettleCommission == 0 ? null : item.wSettleCommission / 10000;
                    }

                    rptBPlayCommissionSummary.SetParam(__langList, __langCode);

                    rptBPlayCommissionSummary.DataSource = _bPlayCommSumLst;

                    if (!string.IsNullOrEmpty(pWatermark)) rptBPlayCommissionSummary.Watermark = _watermark;
                    rptBPlayCommissionSummary.Run(false);

                    if (pIsExtraComm == "Y") {
                        rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptBPlayCommissionSummary.Document.Pages);
                    }
                    else {
                        rptSalaryStatementSummary.Document.Pages.AddRange(rptBPlayCommissionSummary.Document.Pages);
                    }
                }
                #endregion
            }
            else {
                #region B數細數表
                // **********************************************************************************************************************
                // BPlay commission details

                List<GetBPlayCommissionDtlResult> _bPlayCommLst = new List<GetBPlayCommissionDtlResult>();
                _bPlayCommLst = __info.GetBPlayCommissionDtl(pYearMth, pAgentCodeIns, pTryRunMode);
                if (_bPlayCommLst.Any()) {

                    AtRptSalaryStatement_CommDtlBPlay rptBPlayCommissionDtl = new AtRptSalaryStatement_CommDtlBPlay();

                    // Get lang list record
                    __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_CommDtlB");

                    rptBPlayCommissionDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                    rptBPlayCommissionDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                    rptBPlayCommissionDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                    rptBPlayCommissionDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                    rptBPlayCommissionDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                    foreach (var item in _bPlayCommLst) {
                        //if (__compNameByLang.Where(q => q.wCompNo == item.wCompNo).Any())
                        //    item.wCompCName = __compNameByLang.Where(q => q.wCompNo == item.wCompNo).FirstOrDefault().wName;
                        if (__compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).Any())
                            item.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).FirstOrDefault().wCageName;
                        item.wRolling = item.wRolling == 0 ? null : item.wRolling / 10000;
                        item.wSettleCommission = item.wSettleCommission == 0 ? null : item.wSettleCommission / 10000;
                    }

                    rptBPlayCommissionDtl.SetParam(__langList, __langCode);

                    rptBPlayCommissionDtl.DataSource = _bPlayCommLst;

                    if (!string.IsNullOrEmpty(pWatermark)) rptBPlayCommissionDtl.Watermark = _watermark;
                    rptBPlayCommissionDtl.Run(false);

                    if (pIsExtraComm == "Y") {
                        rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptBPlayCommissionDtl.Document.Pages);
                    }
                    else {
                        rptSalaryStatementSummary.Document.Pages.AddRange(rptBPlayCommissionDtl.Document.Pages);
                    }
                }

                #endregion

                #region 好e投細數表
                // **********************************************************************************************************************
                // BPlay commission details
                List<GetEasyBetCommissionDtlResult> _easyBetCommLst = new List<GetEasyBetCommissionDtlResult>();
                _easyBetCommLst = __info.GetEasyBetCommissionDtl(pYearMth, pAgentCodeIns);
                if (_easyBetCommLst.Any()) {

                    AtRptSalaryStatement_CommDtlEasyBet rptEasyBetCommissionDtl = new AtRptSalaryStatement_CommDtlEasyBet();

                    // Get lang list record
                    __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_CommDtlE");

                    rptEasyBetCommissionDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                    rptEasyBetCommissionDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                    rptEasyBetCommissionDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                    rptEasyBetCommissionDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                    rptEasyBetCommissionDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                    foreach (var item in _easyBetCommLst) {
                        if (__compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).Any())
                            item.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).FirstOrDefault().wCageName;
                        item.wRolling = item.wRolling == 0 ? null : item.wRolling / 10000;
                        item.wComm = item.wComm == 0 ? null : item.wComm / 10000;
                    }

                    rptEasyBetCommissionDtl.SetParam(__langList, __langCode);

                    rptEasyBetCommissionDtl.DataSource = _easyBetCommLst;

                    if (!string.IsNullOrEmpty(pWatermark)) rptEasyBetCommissionDtl.Watermark = _watermark;
                    rptEasyBetCommissionDtl.Run(false);

                    if (pIsExtraComm == "Y") {
                        rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptEasyBetCommissionDtl.Document.Pages);
                    }
                    else {
                        rptSalaryStatementSummary.Document.Pages.AddRange(rptEasyBetCommissionDtl.Document.Pages);
                    }
                }

                #endregion
            }

            #region 本月已即出佣金部份
            List<GetSettleTranInstantDtlSum_ReportResult> _instantDtlSumLst = new List<GetSettleTranInstantDtlSum_ReportResult>();
            _instantDtlSumLst = __info.GetSettleTranInstantDtlSum_Report(pYearMth, pAgentCodeIns);
            if (_instantDtlSumLst.Any()) {

                AtRptSalaryStatement_CommInstant rptSalaryStatement_CommInstant = new AtRptSalaryStatement_CommInstant();

                // Get lang list record
                __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_CommIns");
                rptSalaryStatement_CommInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatement_CommInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatement_CommInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatement_CommInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatement_CommInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                foreach (var item in _instantDtlSumLst) {
                    //if (__compNameByLang.Where(q => q.wCompNo == item.wSettleCompNo).Any())
                    //    item.wCompCName = __compNameByLang.Where(q => q.wCompNo == item.wSettleCompNo).FirstOrDefault().wName;
                    if (__compNameByLang.Where(q => q.wCageCodeIn == item.wSettleCageCodeIn).Any())
                        item.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == item.wSettleCageCodeIn).FirstOrDefault().wCageName;
                    item.wAgentC_RollOrg = item.wAgentC_RollOrg / 10000;
                    item.wAgentC_RollOrgHKD = item.wAgentC_RollOrgHKD / 10000;
                    item.wAgentMI_RollOrg = item.wAgentMI_RollOrg / 10000;
                    item.wAgentMI_RollOrgHKD = item.wAgentMI_RollOrgHKD / 10000;
                    item.wAllAgent_RollOrg = item.wAllAgent_RollOrg / 10000;
                    item.wAllAgent_RollOrgHKD = item.wAllAgent_RollOrgHKD / 10000;
                }

                rptSalaryStatement_CommInstant.SetParam(__langList, __langCode);

                rptSalaryStatement_CommInstant.DataSource = _instantDtlSumLst;

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_CommInstant.Watermark = _watermark;
                rptSalaryStatement_CommInstant.Run(false);

                if (pIsExtraComm == "Y") {
                    rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalaryStatement_CommInstant.Document.Pages);
                }
                else {
                    rptSalaryStatementSummary.Document.Pages.AddRange(rptSalaryStatement_CommInstant.Document.Pages);
                }
            }

            #endregion


            if (pIsIncludeSummaryDownDtl == "Y") {
                #region 第五部份 - 下線收益
                // **********************************************************************************************************************
                // Include Summary Downline Detail
                AtRptSalaryStatement_DnLine rptSalarySummaryDownDtl = new AtRptSalaryStatement_DnLine();

                // Get lang list record
                __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_DnLine");

                List<GetMthEndRpt_V2Result> _monthEndDtlLst = __info.GetMthEndRptDetailComplex(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrpDtl, pTryRunMode).OrderBy(q => q.wSettleLevel).ThenBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();

                if (_monthEndDtlLst.Count() > 0) {
                    foreach (var item in _monthEndDtlLst) {
                        //if (__compNameByLang.Where(q => q.wCompNo == item.wCompNo).Any())
                        //    item.wCompCName = __compNameByLang.Where(q => q.wCompNo == item.wCompNo).FirstOrDefault().wName;
                        if (__compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).Any())
                            item.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).FirstOrDefault().wCageName;
                        item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                        item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                        item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                        item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                        item.wMI_Roll = item.wMI_Roll == 0 ? null : item.wMI_Roll / 10000;
                        item.wTOTIOU_Roll = item.wTOTIOU_Roll == 0 ? null : item.wTOTIOU_Roll / 10000;
                        item.wDOWN_Roll = item.wDOWN_Roll == 0 ? null : item.wDOWN_Roll / 10000;
                        item.wCI_CommToComp = item.wCI_CommToComp == 0 ? null : -1 * item.wCI_CommToComp;
                    }
                }

                var _downDtlList = (from record in _monthEndDtlLst
                                    group record by new { record.wCurrCode, record.wSettleLevel, record.wDnAgentCode_Display } into temp
                                    select new GetMthEndRpt_V2Result() {
                                        wCurrCode = temp.FirstOrDefault().wCurrCode,
                                        wDnAgentCName = temp.FirstOrDefault().wDnAgentCName,
                                        wDnAgentCodeIn = temp.FirstOrDefault().wDnAgentCodeIn,
                                        wDnAgentCode = temp.FirstOrDefault().wDnAgentCode,
                                        wSettleLevel = temp.FirstOrDefault().wSettleLevel,
                                        wC_Roll = temp.Sum(s => s.wC_Roll),
                                        wS_Roll = temp.Sum(s => s.wS_Roll),
                                        wI_Roll = temp.Sum(s => s.wI_Roll),
                                        wCI_Roll = temp.Sum(s => s.wCI_Roll),
                                        wMI_Roll = temp.Sum(s => s.wMI_Roll),
                                        wC_Comm = temp.Sum(s => s.wC_Comm),
                                        wS_Comm = temp.Sum(s => s.wS_Comm),
                                        wI_Comm = temp.Sum(s => s.wI_Comm),
                                        wCI_Comm = temp.Sum(s => s.wCI_Comm),
                                        wMI_Comm = temp.Sum(s => s.wMI_Comm),
                                        wAllComm = temp.Sum(s => s.wC_Comm + s.wS_Comm + s.wI_Comm + s.wCI_Comm + s.wMI_Comm), //wC_Comm+wS_Comm+wI_Comm+wCI_Comm+wMI_Comm
                                        wC_Drink = temp.Sum(s => s.wC_Drink),
                                        wS_Drink = temp.Sum(s => s.wS_Drink),
                                        wI_Drink = temp.Sum(s => s.wI_Drink),
                                        wCI_Drink = temp.Sum(s => s.wCI_Drink),
                                        wMI_Drink = temp.Sum(s => s.wMI_Drink),
                                        wTOTIOU_Roll = temp.Sum(s => s.wTOTIOU_Roll),
                                        wTOTIOU_Comm = temp.Sum(s => s.wTOTIOU_Comm),
                                        wTOTIOU_Drink = temp.Sum(s => s.wTOTIOU_Drink),
                                        wCI_CommToComp = temp.Sum(s => s.wCI_CommToComp)
                                    }).OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode).ThenBy(o => o.wSettleLevel).ToList();


                rptSalarySummaryDownDtl.SetParam(__langList, __langCode);
                rptSalarySummaryDownDtl.DataSource = _downDtlList;

                rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalarySummaryDownDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryDownDtl.Watermark = _watermark;
                rptSalarySummaryDownDtl.Run(false);
                if (pIsExtraComm == "Y") {
                    rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalarySummaryDownDtl.Document.Pages);
                }
                else {
                    rptSalaryStatementSummary.Document.Pages.AddRange(rptSalarySummaryDownDtl.Document.Pages);
                }
                #endregion
            }

            if (pIsIncludeFoodDrinkBF == "Y") {
                #region 第六部份 - 消費及積分表
                List<GetSettleTranDtlSumPointExpDtl_ReportResult> _foodDrinkBalLst = __info.GetSettleTranDtlSumPointExpDtl_Report(pYearMth, pAgentCodeIns, pTryRunMode);
                List<GetSettleTranDtlSumDeduct_ReportResult> _deductLst = __info.GetSettleTranDtlSumDeduct_Report(pYearMth, pAgentCodeIns, pTryRunMode, __langCode, "N");

                AtRptSalaryStatement_PointExpDtl rptSalaryStatement_PointExpDtl = new AtRptSalaryStatement_PointExpDtl();

                // Get lang list record
                __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_PointExp");

                rptSalaryStatement_PointExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatement_PointExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatement_PointExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatement_PointExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatement_PointExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                rptSalaryStatement_PointExpDtl.SetParam(_foodDrinkBalLst, _deductLst, pYearMth, __langList, __langCode);

                rptSalaryStatement_PointExpDtl.DataSource = _deductLst.Where(w => w.wDataType == "HEADER" || w.wDataType == "COMM" || w.wDataType == "POINT" || w.wDataType == "POINT_DrinkToCash").ToList();
                //if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_PointExpDtl.Watermark = _watermark;

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_PointExpDtl.Watermark = _watermark;
                rptSalaryStatement_PointExpDtl.Run(false);
                if (pIsExtraComm == "Y") {
                    rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalaryStatement_PointExpDtl.Document.Pages);
                }
                else {
                    rptSalaryStatementSummary.Document.Pages.AddRange(rptSalaryStatement_PointExpDtl.Document.Pages);
                }

                #endregion
            }

            if (pIsIncludeMthEndExpense == "Y") {
                #region 第七部份 - 戶口消費總結
                //Parameter in marker details
                NameValueCollection _queryStringForExpSummary = new NameValueCollection();
                _queryStringForExpSummary.Add("pAgentCodeIn", pAgentCodeIns);

                Document _doc_expSum = ExportAtRptExpSummaryReport(_queryStringForExpSummary, false);
                if (!_doc_expSum.Equals(new Document())) {
                    if (pIsExtraComm == "Y") {
                        rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(_doc_expSum.Pages);
                    }
                    else {
                        rptSalaryStatementSummary.Document.Pages.AddRange(_doc_expSum.Pages);
                    }
                }
                #endregion
            }

            if (pIsIncludeMarkerRpt == "Y") {
                #region 第八部份 - 借貸總表
                //Parameter in marker details
                NameValueCollection _queryStringForMarkerSummary = new NameValueCollection();
                _queryStringForMarkerSummary.Add("pAgentCodeIn", pAgentCodeIns);
                _queryStringForMarkerSummary.Add("pCompanies", string.Join(",", __info.GetRptCompanyList(0, pLocationGrp, "A").Select(q => q.wCompNo).ToArray<int>()));
                _queryStringForMarkerSummary.Add("pShowAll", "");
                _queryStringForMarkerSummary.Add("pShowReturn", "N");
                _queryStringForMarkerSummary.Add("pRefNo", "");
                _queryStringForMarkerSummary.Add("pSettleDate", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE));
                _queryStringForMarkerSummary.Add("pLineGrp", pLineGrp);
                _queryStringForMarkerSummary.Add("pIOUType", "N");
                _queryStringForMarkerSummary.Add("pSearchType", "O");
                _queryStringForMarkerSummary.Add("pShowSubLevel", "Y");
                _queryStringForMarkerSummary.Add("pShift", "3");
                _queryStringForMarkerSummary.Add("pShowOverDueOnly", "N");
                _queryStringForMarkerSummary.Add("pShowLevel", "0");

                Document _doc_markerSum = ExportAtRptMarkerSummaryReport(_queryStringForMarkerSummary, false);
                if (!_doc_markerSum.Equals(new Document())) {
                    if (pIsExtraComm == "Y") {
                        rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(_doc_markerSum.Pages);
                    }
                    else {
                        rptSalaryStatementSummary.Document.Pages.AddRange(_doc_markerSum.Pages);
                    }
                }
                #endregion
            }

            if (pIsIncludeMthEndExpense == "Y") {
                #region Details - Expense
                /*
				// BFExpenseDetails start
				List<GetRptExpenseBF_SumResult> _ExpenseBF_SumLst = new List<GetRptExpenseBF_SumResult>();
				_ExpenseBF_SumLst = __info.GetExpenseBF_Sum(pAgentCodeIns, __year, __month, pLineGrp, pLocationGrp);
				if (_ExpenseBF_SumLst.Count > 0) {
					AtRptSalaryStatement_BFExpDtl rptBFExpDtl = new AtRptSalaryStatement_BFExpDtl();
					rptBFExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCodeIn", Value = pAgentCodeIns, PromptUser = false });
					rptBFExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
					rptBFExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
					rptBFExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
					rptBFExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpAgentCode_Display", Value = "_AgentCode_Display", PromptUser = false });
					rptBFExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpCName", Value = "_wCName", PromptUser = false });
					rptBFExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
					rptBFExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

					List<GetRptLangResult> _langLst = __info.GetRptLang(_langCode, "rExpenseBFDownLineSum");
					langDict = new Dictionary<string, string>();
					AddLangDict("txtTitle", __info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeREXPENSEBFSUMRPT_Report, "rExpenseBFDownLineSum"));    //下線欠前消費報表
					AddLangDict("txtWarning", Lang.txtWarningExpense);                                                                                             // **下線消費欠款必需由上線承擔
					AddLangDict("txtYearMth", __info.GetRptTranslatedCode(_langLst, pLangCode, "txtYearMth", Lang.wMontly, "rExpenseBFDownLineSum"));                    //月份:
					AddLangDict("txtPrtDate", __info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrtDate", Lang.txtPrintDate, "rExpenseBFDownLineSum"));                 // 列印日期:
					AddLangDict("txtPrintedSite", __info.GetRptTranslatedCode(_langLst, pLangCode, "txlblPrintedSite", Lang.txtPrintLocation, "rExpenseBFDownLineSum"));         // 列印地點
					AddLangDict("txtPage", __info.GetRptTranslatedCode(_langLst, pLangCode, "lblPage", Lang.wPrtPage, "rExpenseBFDownLineSum"));                         //頁數:
					AddLangDict("txtAgentCode", __info.GetRptTranslatedCode(_langLst, pLangCode, "lblAgentCode", Lang.txtAgentCode, "rExpenseBFDownLineSum"));           // 戶口
					AddLangDict("txtAgentName", __info.GetRptTranslatedCode(_langLst, pLangCode, "lblAgentName", Lang.txtAgentName, "rExpenseBFDownLineSum"));           //名稱
					AddLangDict("txtCurrCode", __info.GetRptTranslatedCode(_langLst, pLangCode, "lblCurrCode", Lang.wCurrCode, "rExpenseBFDownLineSum"));                // 貨幣
					AddLangDict("txtInAmt", __info.GetRptTranslatedCode(_langLst, pLangCode, "lblInAmt", Lang.txtBFExpenseWithDnAgent, "rExpenseBFDownLineSum"));        // 欠前消費(包下線)
					AddLangDict("txtTotSetAmt", __info.GetRptTranslatedCode(_langLst, pLangCode, "lblTotSetAmt", Lang.txtShowSettle, "rExpenseBFDownLineSum"));              //已歸還
					AddLangDict("txtCurBalAmt", __info.GetRptTranslatedCode(_langLst, pLangCode, "lblCurBalAmt", Lang.wCurExpRemain, "rExpenseBFDownLineSum"));          // 當月新增欠費
					AddLangDict("txtBalAmt", __info.GetRptTranslatedCode(_langLst, pLangCode, "lblBalAmt", Lang.wTotExpRemain, "rExpenseBFDownLineSum"));                // 欠費總數
					AddLangDict("txtExpYearMth", __info.GetRptTranslatedCode(_langLst, pLangCode, "lblExpYearMth", Lang.wBFExpByMth, "rExpenseBFDownLineSum"));          // 欠費月份
					AddLangDict("tbTotBalAmt", __info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotBalAmt", Lang.txtSum, "rExpenseBFDownLineSum"));                  //總和

					rptBFExpDtl.DataSource = _ExpenseBF_SumLst;

					rptBFExpDtl.SetParam(langDict, _langCode);

					rptBFExpDtl.Run(false);
					rptSalaryStatementSummary.Document.Pages.AddRange(rptBFExpDtl.Document.Pages);
				}
				// ExpenseBF_Sum end
				*/

                //** Mth End Expense start **********************************************************
                List<GetMthEndExpenseDtl_ReportResult> _rptMthEndExpenseDtlLocGrpLst = new List<GetMthEndExpenseDtl_ReportResult>();
                List<GetMthEndExpenseDtl_ReportResult> _rptMthEndExpenseDtlLst = new List<GetMthEndExpenseDtl_ReportResult>();
                List<GetRptMthEndExpense2Result> _rptMthEndExpenseLst2 = new List<GetRptMthEndExpense2Result>();

                List<string> _LocationGrpLst = new List<string>();
                string _pLocGrp = string.Empty;

                if (pLocationGrpDtl == string.Empty) {
                    //for Loop location
                    _LocationGrpLst = _locGrpLst.Select(q => q.wLocationGrp).ToList();
                    _pLocGrp = string.Empty;
                }
                else {
                    _LocationGrpLst.Add(pLocationGrp);
                    _pLocGrp = pLocationGrp;
                }

                _rptMthEndExpenseDtlLocGrpLst = __info.GetMthEndExpenseDtl_Report(_pLocGrp, pAgentCodeIns, __year, __month);

                if (_rptMthEndExpenseDtlLocGrpLst.Count > 0) {
                    // MultiLang
                    #region MultiLang
                    //__langList = __info.GetRptLang(__langCode, "rMthEndExpenseTran").ToList();

                    //戶口消費總結
                    /*
					string _txtTitle = GetRptTranslatedCode(__langCode, "txtTitle", Lang.typerMthEndExpenseTran_Core, "rMthEndExpenseTran");
					string _txtPrintDate = GetRptTranslatedCode(__langCode, "txtPrintDate", Lang.txtPrintDate);
					string _txtLocation = GetRptTranslatedCode(__langCode, "txtLocation", Lang.txtArea);
					string _txtCurrCode = GetRptTranslatedCode(__langCode, "txtCurrCode", Lang.txtCurrency);
					string _txtDateFrom = GetRptTranslatedCode(__langCode, "txtDateFrom", Lang.wDate + Lang.txtFr, "rMthEndExpenseTran");
					string _txtDateTo = GetRptTranslatedCode(__langCode, "txtDateTo", Lang.txtTo, "rMthEndExpenseTran");
					string _txtAgentCode = GetRptTranslatedCode(__langCode, "txtAgentCode", Lang.wAgentCName, "rMthEndExpenseTran");
					string _txtAgentCName = GetRptTranslatedCode(__langCode, "txtAgentCName", Lang.txtAccName, "rMthEndExpenseTran");

					string _txtTotAmount = GetRptTranslatedCode(__langCode, "txtTotAmount", Lang.wAmount, "rMthEndExpenseTran");
					string _txtTotExpense = GetRptTranslatedCode(__langCode, "txtTotExpense", Lang.txtTtl + Lang.mExpense, "rMthEndExpenseTran");
					string _txtOverSpentRemark = GetRptTranslatedCode(__langCode, "txtOverSpentRemark", Lang.txtMsgOverSpentExpRem, "rMthEndExpenseTran");

					string _txtUpdBy = GetRptTranslatedCode(__langCode, "txtUpdBy", Lang.wUpdBy);
					string _txtPageNo = GetRptTranslatedCode(__langCode, "txtPage", Lang.wPrtPage);
					*/
                    #endregion

                    // Start 月結綜合版 looping
                    foreach (string _tmpLocGrp in _LocationGrpLst) {
                        _rptMthEndExpenseDtlLst = _rptMthEndExpenseDtlLocGrpLst.Where(q => q.wLocationGrp == _tmpLocGrp).ToList();

                        if (_rptMthEndExpenseDtlLst.Count == 0)
                            continue;

                        foreach (var item in _rptMthEndExpenseDtlLst) {
                            //item.wCompName = __compNameByLang.Where(q => q.wCompNo == item.wCompNo).FirstOrDefault().wName;

                            item.wCompName = __compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).FirstOrDefault().wCageName;
                            if (__lookupLangList.Where(q => q.wType == "TT_EXPENSE_TYPE" && q.wCode == item.wTT_ExpTypeCode).Any()) {
                                if (!string.IsNullOrEmpty(__lookupLangList.Where(q => q.wType == "TT_EXPENSE_TYPE" && q.wCode == item.wTT_ExpTypeCode).FirstOrDefault().wTitle))
                                    item.wExpName = __lookupLangList.Where(q => q.wType == "TT_EXPENSE_TYPE" && q.wCode == item.wTT_ExpTypeCode).FirstOrDefault().wTitle;
                            }

                        }

                        _rptMthEndExpenseLst2 = __info.GetRptMthEndExpense2(_tmpLocGrp, pAgentCodeIns, __year, __month, pTryRunMode);

                        string _payExpense = string.Empty;
                        string _sharePoint = string.Empty;
                        string _nonSharePoint = string.Empty;
                        string _amountHKD = string.Empty;

                        _amountHKD = (_rptMthEndExpenseDtlLst.Sum(s => s.wAmount) ?? 0).ToString("#,##0.####");

                        if (_rptMthEndExpenseLst2.FirstOrDefault().wLocationGrp == "mac01") {
                            _payExpense = Lang.txtMthEndExpense + _rptMthEndExpenseLst2.FirstOrDefault().wTtlPayExpense.ToString("#,##0.####");
                            _sharePoint = Lang.txtMthEndShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointShare.Value.ToString("#,##0.####");
                            _nonSharePoint = Lang.txtMthEndNonShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointNonShare.Value.ToString("#,##0.####");
                        }
                        else {
                            _payExpense = Lang.txtMthEndExpense + _rptMthEndExpenseLst2.FirstOrDefault().wTtlPayExpense.ToString("#,##0.####");
                            _sharePoint = Lang.txtMthEndForeignShare + _rptMthEndExpenseLst2.FirstOrDefault().wBalPointShare.Value.ToString("#,##0.####");
                        }
                        AtRptSalaryStatement_ExpDtl _rptMthEndExpenseTran = new AtRptSalaryStatement_ExpDtl();

                        // Get lang list record
                        __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_ExpDtl");

                        _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                        _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                        _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                        _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                        _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
                        _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = __info.GetMCompanyLocationCNameByLocationGrp(_tmpLocGrp, pLangCode), PromptUser = false });
                        _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAmountHKD", Value = _amountHKD, PromptUser = false });
                        _rptMthEndExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = __info.GetCurrCodeLocationGrp(_tmpLocGrp, pLangCode), PromptUser = false });

                        _rptMthEndExpenseTran.SetParam(_rptMthEndExpenseLst2, __langList, __langCode);
                        _rptMthEndExpenseTran.DataSource = _rptMthEndExpenseDtlLst;
                        _rptMthEndExpenseTran.Run(false);

                        if (pIsExtraComm == "Y") {
                            rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(_rptMthEndExpenseTran.Document.Pages);
                        }
                        else {
                            rptSalaryStatementSummary.Document.Pages.AddRange(_rptMthEndExpenseTran.Document.Pages);
                        }

                    }
                }
                #endregion
            }

            if (pIsIncludeMarkerRpt == "Y") {
                #region Details - Marker
                //Parameter in marker details
                NameValueCollection _queryStringForMarkerDetails = new NameValueCollection();
                _queryStringForMarkerDetails.Add("pAgentCodeIn", pAgentCodeIns);
                _queryStringForMarkerDetails.Add("pCompanies", string.Join(",", __info.GetRptCompanyList(0, pLocationGrp, "A").Select(q => q.wCompNo).ToArray<int>()));
                _queryStringForMarkerDetails.Add("pShowAll", "");
                _queryStringForMarkerDetails.Add("pShowReturn", "N");
                _queryStringForMarkerDetails.Add("pRefNo", "");
                _queryStringForMarkerDetails.Add("pSettleDate", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE));
                _queryStringForMarkerDetails.Add("pLineGrp", pLineGrp);
                _queryStringForMarkerDetails.Add("pIOUType", "N");
                _queryStringForMarkerDetails.Add("pSearchType", "O");
                _queryStringForMarkerDetails.Add("pShowSubLevel", "Y");
                _queryStringForMarkerDetails.Add("pShift", "3");
                _queryStringForMarkerDetails.Add("pShowOverDueOnly", "N");
                _queryStringForMarkerDetails.Add("pShowLevel", "0");

                Document _doc = ExportAtRptMarkerReport(_queryStringForMarkerDetails, false);
                if (!_doc.Equals(new Document())) {
                    if (pIsExtraComm == "Y") {
                        rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(_doc.Pages);
                    }
                    else {
                        rptSalaryStatementSummary.Document.Pages.AddRange(_doc.Pages);
                    }
                }
                #endregion
            }

            #region Details - B分消費
            List<GetMthEndBPointExp_ReportResult> _BPointExpLst = __info.GetMthEndBPointExp_Report(pYearMth, pAgentCodeIns, pTryRunMode);
            //List<GetMthEndBPointExp_ReportResult> _BPointExpLst = __info.GetMthEndBPointExp_Report("201704", pAgentCodeIns, pTryRunMode);

            if (_BPointExpLst.Any()) {
                //AtRptSalaryStatement_PointExpDtl rptSalaryStatement_PointExpDtl = new AtRptSalaryStatement_PointExpDtl();
                AtRptSalaryStatement_BPointExpDtl rptSalaryStatement_BPointExpDtl = new AtRptSalaryStatement_BPointExpDtl();

                // Get lang list record
                __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_BPointExp");

                rptSalaryStatement_BPointExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatement_BPointExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatement_BPointExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatement_BPointExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatement_BPointExpDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                rptSalaryStatement_BPointExpDtl.SetParam(_BPointExpLst, __langList, __langCode);
                rptSalaryStatement_BPointExpDtl.DataSource = _BPointExpLst;
                //rptSalaryStatement_PointExpDtl.DataSource = _deductLst.Where(w => w.wDataType == "HEADER" || w.wDataType == "COMM" || w.wDataType == "POINT" || w.wDataType == "POINT_DrinkToCash").ToList();
                ////if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_PointExpDtl.Watermark = _watermark;

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatement_BPointExpDtl.Watermark = _watermark;
                rptSalaryStatement_BPointExpDtl.Run(false);
                if (pIsExtraComm == "Y") {
                    rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalaryStatement_BPointExpDtl.Document.Pages);
                }
                else {
                    rptSalaryStatementSummary.Document.Pages.AddRange(rptSalaryStatement_BPointExpDtl.Document.Pages);
                }
            }
            #endregion

            if (pIsIncludeRewards == "Y") {
                #region 禮遇金
                NameValueCollection _queryStringForRewardsSummary = new NameValueCollection();
                _queryStringForRewardsSummary.Add("pTryRunMode", pTryRunMode);

                Document _doc = ExportAtRptRewardsSummaryReport(_queryStringForRewardsSummary, false);
                if (!_doc.Equals(new Document())) {
                    if (pIsExtraComm == "Y") {
                        rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(_doc.Pages);
                    }
                    else {
                        rptSalaryStatementSummary.Document.Pages.AddRange(_doc.Pages);
                    }
                }
                #endregion
            }

            if (pIsIncludeTripPoint == "Y") {
                #region 行程津貼到期日

                //OP#42165, [新會籍] 行程積分

                List<GetTripPointSummary_ReportResult> _TripPointLst = __info.GetTripPointSummary_Report(pAgentCodeIns, __year, __month);
                //List<GetTripPointSummary_ReportResult> _TripPointLst = __info.GetTripPointSummary_Report("10000000015857", "2020", "09");   //for debug


                if (_TripPointLst.Any()) {
                    AtRptSalaryStatement_TripPointDtl rptSalaryStatement_TripPointDtl = new AtRptSalaryStatement_TripPointDtl();

                    // Get lang list record --dbo.mRptLang
                    __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_TripPointDtl");

                    rptSalaryStatement_TripPointDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                    rptSalaryStatement_TripPointDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                    rptSalaryStatement_TripPointDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                    rptSalaryStatement_TripPointDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                    rptSalaryStatement_TripPointDtl.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                    rptSalaryStatement_TripPointDtl.SetParam(_TripPointLst, __langList, __langCode);
                    rptSalaryStatement_TripPointDtl.DataSource = _TripPointLst;


                    //if (!string.IsNullOrEmpty(pWatermark)) 
                    //    rptSalaryStatement_TripPointDtl.Watermark = _watermark;

                    rptSalaryStatement_TripPointDtl.Run(false);

                    if (pIsExtraComm == "Y") {
                        rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalaryStatement_TripPointDtl.Document.Pages);
                    }
                    else {
                        rptSalaryStatementSummary.Document.Pages.AddRange(rptSalaryStatement_TripPointDtl.Document.Pages);
                    }


                }
                #endregion
            }


            if (pIsExtraComm == "Y") {
                return ExportPDF(rptSalaryStatementSummary_ExtraComm.Document);
            }
            else {
                return ExportPDF(rptSalaryStatementSummary.Document);
            }

        }

        private byte[] ExportAtRptSalaryStatement_UE() {
            List<GetCountryListResult> _locGrpLst = __info.GetCountryList();
            string pLocationGrp = "";
            string pTryRunMode = "";
            string pIsIncludeSummaryDownDtl = "Y";
            string pIsIncludeFoodDrinkBF = "Y";
            string pIsIncludeMarkerRpt = "Y";
            string pIsIncludeExpenseBF = "Y";
            string pIsIncludeMthEndExpense = "Y";
            string pIsIncludeRewards = "Y";
            string pLocationGrpDtl = "";
            string pIsExtraComm = "N";

            //  string _txtTitleName, _txtFullName, _txtC_Comm, _txtS_Comm, _txtI_Comm, _txtTotal;

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pWatermark"] is string) pWatermark = __valCollect["pWatermark"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pTryRunMode"] is string) pTryRunMode = __valCollect["pTryRunMode"].ToString();
            if (__valCollect["pIsIncludeSummaryDownDtl"] is string) pIsIncludeSummaryDownDtl = __valCollect["pIsIncludeSummaryDownDtl"].ToString();
            if (__valCollect["pIsIncludeFoodDrinkBF"] is string) pIsIncludeFoodDrinkBF = __valCollect["pIsIncludeFoodDrinkBF"].ToString();
            if (__valCollect["pIsIncludeMarkerRpt"] is string) pIsIncludeMarkerRpt = __valCollect["pIsIncludeMarkerRpt"].ToString();
            if (__valCollect["pIsIncludeExpenseBF"] is string) pIsIncludeExpenseBF = __valCollect["pIsIncludeExpenseBF"].ToString();
            if (__valCollect["pIsIncludeMthEndExpense"] is string) pIsIncludeMthEndExpense = __valCollect["pIsIncludeMthEndExpense"].ToString();
            if (__valCollect["pIsIncludeRewards"] is string) pIsIncludeRewards = __valCollect["pIsIncludeRewards"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pLocationGrpDtl"] is string) pLocationGrpDtl = __valCollect["pLocationGrpDtl"].ToString();
            if (__valCollect["pIsExtraComm"] is string) pIsExtraComm = __valCollect["pIsExtraComm"].ToString();

            Bitmap _watermark = new Bitmap(1000, 800);
            Graphics _g = Graphics.FromImage(_watermark);
            StringFormat _strFormat = new StringFormat();
            _strFormat.Alignment = StringAlignment.Center;
            _strFormat.LineAlignment = StringAlignment.Center;
            _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormat);
            rotateImage(_watermark, 45);

            __watermark = _watermark;

            GetAgentByAgentCodeIn_ReportResult _mAgent = __info.GetAgentByAgentCodeIn_Report(pAgentCodeIns).FirstOrDefault();
            __rateList = __info.GetMthEndFxRateByYearMth_Report(pYearMth);


            __year = pYearMth.Substring(0, 4);
            __month = pYearMth.Substring(4, 2);
            __AgentCode_Display = _mAgent.wAgentCode_Display;
            __AgentCode = _mAgent.wAgentCode;
            __langCode = pLangCode;
            __rptPrintTime = DateTime.Now.ToString("yyyy-MM-dd");
            if (__langCode == "en-GB" || __langCode == "ko-KR" || __langCode == "th-TH") {
                string _fullMonthName = new DateTime(2016, Int32.Parse(__month), 1).ToString("MMMM", CultureInfo.InvariantCulture);
                __rptYear = __year;
                __rptMonth = _fullMonthName;
                __rptAccountTypeName = "Identity: " + GetAccountTypeLevelName(_mAgent.wAccountType);
                __rptAgentName = string.IsNullOrEmpty(_mAgent.wEName) ? _mAgent.wCName : _mAgent.wEName;
            }
            else if (__langCode == "ja-JP") {
                __rptYear = __year + " 年";
                __rptMonth = __month + " 月";
                __rptAccountTypeName = "身分: " + _mAgent.wAccountTypeCName;
                __rptAgentName = _mAgent.wCName;
            }
            else {        // default for ja-JP and zh-TW
                __rptYear = __year + " 年";
                __rptMonth = __month + " 月";
                __rptAccountTypeName = "身份: " + _mAgent.wAccountTypeCName;
                __rptAgentName = _mAgent.wCName;
            }




            // New Salary statement active report template
            AtRptSalaryStatement_UE_Summary rptSalaryStatementSummary = new AtRptSalaryStatement_UE_Summary();
            AtRptSalaryStatement_UE_Summary rptSalaryStatementSummary_ExtraComm = new AtRptSalaryStatement_UE_Summary();

            #region  佣金單 - 業績概況
            List<GetSettleTranSummary_ReportResult> _settleTranSummary = __info.GetSettleTranSummary_Report(pYearMth, pAgentCodeIns, pTryRunMode);
            List<GetSettleTranSumLastSixMth_ReportResult> _settleTranSumLastSixMth = __info.GetSettleTranSumLastSixMth_Report(pYearMth, pAgentCodeIns, pTryRunMode);
            List<GetMthEndAgentRanking_ReportResult> _mthEndAgentRanking = __info.GetMthEndAgentRanking_Report(pYearMth, pAgentCodeIns, pTryRunMode);

            // For Part 1,2,3,4
            List<GetSettleTranDtl_ReportResult> _settleTranDtl = __info.GetSettleTranDtl_Report(pYearMth, pAgentCodeIns, pTryRunMode);

            // For Part 1 Rolling subReport
            List<GetSettleTranDtlCount_ReportResult> _etSettleTranDtlCountList = __info.GetSettleTranDtlCount_Report(pYearMth, pAgentCodeIns, pTryRunMode);

            // For Part 1 BFPoint subReport
            List<GetBFPointSummary_ReportResult> _BFPointSummaryList = __info.GetBFPointSummary_Report(pAgentCodeIns, __year, __month);

            // Get lang list record
            __langList = __info.GetRptLang(__langCode, "AtRptSS_UE_Summary");

            __lookupLangList = __info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" || q.wType == "TT_LOCATION" || q.wType == "TT_LINEGRP" || q.wType == "TT_EXPENSE_TYPE").ToList();

            __compNameByLang = __info.GetRptCompNameByLang(pLangCode).ToList();

            List<GetRptLangResult> _PointLangList = __info.GetRptLang(__langCode, "AtRptSS_UE_Summary");
            List<GetRptLangResult> _RollLangList = __info.GetRptLang(__langCode, "AtRptSS_UE_Summary");



            if (pIsExtraComm == "Y") {
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
                rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrintTime", Value = __rptPrintTime, PromptUser = false });

                rptSalaryStatementSummary_ExtraComm.SetParam(_settleTranSummary, _settleTranDtl, _settleTranSumLastSixMth, _etSettleTranDtlCountList,
                                                    _BFPointSummaryList, _mthEndAgentRanking, __langList, __langCode, _PointLangList, _RollLangList);

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatementSummary_ExtraComm.Watermark = _watermark;
                rptSalaryStatementSummary_ExtraComm.Run(false);
            }
            else {
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
                rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrintTime", Value = __rptPrintTime, PromptUser = false });

                rptSalaryStatementSummary.SetParam(_settleTranSummary, _settleTranDtl, _settleTranSumLastSixMth, _etSettleTranDtlCountList,
                                                    _BFPointSummaryList, _mthEndAgentRanking, __langList, __langCode, _PointLangList, _RollLangList);

                if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatementSummary.Watermark = _watermark;
                rptSalaryStatementSummary.Run(false);
            }

            #endregion

            #region 佣金單 - 下線收益
            //if (pIsIncludeSummaryDownDtl == "Y") {
            //2019-08-13 佣金單 - 下線收益
            AtRptSalaryStatement_UE_DnLine rptSalarySummaryDownDtl_UE = new AtRptSalaryStatement_UE_DnLine();

            // Get lang list record
            __langList = __info.GetRptLang(__langCode, "AtRptSS_UE_DnLine");

            List<GetMthEndRpt_V2Result> _monthEndDtlLst = __info.GetMthEndRptDetailComplex(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrpDtl, pTryRunMode).OrderBy(q => q.wSettleLevel).ThenBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();

            if (_monthEndDtlLst.Count() > 0) {
                foreach (var item in _monthEndDtlLst) {
                    //if (__compNameByLang.Where(q => q.wCompNo == item.wCompNo).Any())
                    //    item.wCompCName = __compNameByLang.Where(q => q.wCompNo == item.wCompNo).FirstOrDefault().wName;
                    if (__compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).Any())
                        item.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).FirstOrDefault().wCageName;
                    item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                    item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
                    item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
                    item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
                    item.wMI_Roll = item.wMI_Roll == 0 ? null : item.wMI_Roll / 10000;
                    item.wTOTIOU_Roll = item.wTOTIOU_Roll == 0 ? null : item.wTOTIOU_Roll / 10000;
                    item.wDOWN_Roll = item.wDOWN_Roll == 0 ? null : item.wDOWN_Roll / 10000;
                    item.wCI_CommToComp = item.wCI_CommToComp == 0 ? null : -1 * item.wCI_CommToComp;
                }
            }

            var _downDtlList = (from record in _monthEndDtlLst
                                group record by new { record.wCurrCode, record.wSettleLevel, record.wDnAgentCode_Display } into temp
                                select new GetMthEndRpt_V2Result() {
                                    wCurrCode = temp.FirstOrDefault().wCurrCode,
                                    wDnAgentCName = temp.FirstOrDefault().wDnAgentCName,
                                    wDnAgentCodeIn = temp.FirstOrDefault().wDnAgentCodeIn,
                                    wDnAgentCode = temp.FirstOrDefault().wDnAgentCode,
                                    wSettleLevel = temp.FirstOrDefault().wSettleLevel,
                                    wC_Roll = temp.Sum(s => s.wC_Roll),
                                    wS_Roll = temp.Sum(s => s.wS_Roll),
                                    wI_Roll = temp.Sum(s => s.wI_Roll),
                                    wCI_Roll = temp.Sum(s => s.wCI_Roll),
                                    wMI_Roll = temp.Sum(s => s.wMI_Roll),
                                    wC_Comm = temp.Sum(s => s.wC_Comm),
                                    wS_Comm = temp.Sum(s => s.wS_Comm),
                                    wI_Comm = temp.Sum(s => s.wI_Comm),
                                    wCI_Comm = temp.Sum(s => s.wCI_Comm),
                                    wMI_Comm = temp.Sum(s => s.wMI_Comm),
                                    wAllComm = temp.Sum(s => s.wC_Comm + s.wS_Comm + s.wI_Comm + s.wCI_Comm + s.wMI_Comm), //wC_Comm+wS_Comm+wI_Comm+wCI_Comm+wMI_Comm
                                    wC_Drink = temp.Sum(s => s.wC_Drink),
                                    wS_Drink = temp.Sum(s => s.wS_Drink),
                                    wI_Drink = temp.Sum(s => s.wI_Drink),
                                    wCI_Drink = temp.Sum(s => s.wCI_Drink),
                                    wMI_Drink = temp.Sum(s => s.wMI_Drink),
                                    wTOTIOU_Roll = temp.Sum(s => s.wTOTIOU_Roll),
                                    wTOTIOU_Comm = temp.Sum(s => s.wTOTIOU_Comm),
                                    wTOTIOU_Drink = temp.Sum(s => s.wTOTIOU_Drink),
                                    wCI_CommToComp = temp.Sum(s => s.wCI_CommToComp)
                                }).OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode).ThenBy(o => o.wSettleLevel).ToList();


            rptSalarySummaryDownDtl_UE.SetParam(__langList, __langCode);
            rptSalarySummaryDownDtl_UE.DataSource = _downDtlList;

            rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
            rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
            rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
            rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
            rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
            rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrintTime", Value = __rptPrintTime, PromptUser = false });

            if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryDownDtl_UE.Watermark = _watermark;
            rptSalarySummaryDownDtl_UE.Run(false);
            if (pIsExtraComm == "Y") {
                rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalarySummaryDownDtl_UE.Document.Pages);
            }
            else {
                rptSalaryStatementSummary.Document.Pages.AddRange(rptSalarySummaryDownDtl_UE.Document.Pages);
            }

            // }
            #endregion

            #region 佣金單 - 借款概況
            // if (pIsIncludeMarkerRpt == "Y") {
            NameValueCollection _queryStringForMarkerSummaryDtl_UE = new NameValueCollection();
            _queryStringForMarkerSummaryDtl_UE.Add("pAgentCodeIn", pAgentCodeIns);
            _queryStringForMarkerSummaryDtl_UE.Add("pCompanies", string.Join(",", __info.GetRptCompanyList(0, pLocationGrp, "A").Select(q => q.wCompNo).ToArray<int>()));
            _queryStringForMarkerSummaryDtl_UE.Add("pShowAll", "");
            _queryStringForMarkerSummaryDtl_UE.Add("pShowReturn", "N");
            _queryStringForMarkerSummaryDtl_UE.Add("pRefNo", "");
            _queryStringForMarkerSummaryDtl_UE.Add("pSettleDate", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE));
            _queryStringForMarkerSummaryDtl_UE.Add("pLineGrp", pLineGrp);
            _queryStringForMarkerSummaryDtl_UE.Add("pIOUType", "N");
            _queryStringForMarkerSummaryDtl_UE.Add("pSearchType", "O");
            _queryStringForMarkerSummaryDtl_UE.Add("pShowSubLevel", "Y");
            _queryStringForMarkerSummaryDtl_UE.Add("pShift", "3");
            _queryStringForMarkerSummaryDtl_UE.Add("pShowOverDueOnly", "N");
            _queryStringForMarkerSummaryDtl_UE.Add("pShowLevel", "0");

            Document _doc_markerSum = ExportAtRptMarkerSummaryDtl_UE_Report(_queryStringForMarkerSummaryDtl_UE, false);
            if (!_doc_markerSum.Equals(new Document())) {
                if (pIsExtraComm == "Y") {
                    rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(_doc_markerSum.Pages);
                }
                else {
                    rptSalaryStatementSummary.Document.Pages.AddRange(_doc_markerSum.Pages);
                }
            }

            //  }
            #endregion

            #region  佣金單 - 借款概況(4)
            //Parameter in marker details
            NameValueCollection _queryStringForMarkerDetails_UE = new NameValueCollection();
            _queryStringForMarkerDetails_UE.Add("pAgentCodeIn", pAgentCodeIns);
            _queryStringForMarkerDetails_UE.Add("pCompanies", string.Join(",", __info.GetRptCompanyList(0, pLocationGrp, "A").Select(q => q.wCompNo).ToArray<int>()));
            _queryStringForMarkerDetails_UE.Add("pShowAll", "");
            _queryStringForMarkerDetails_UE.Add("pShowReturn", "N");
            _queryStringForMarkerDetails_UE.Add("pRefNo", "");
            _queryStringForMarkerDetails_UE.Add("pSettleDate", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE));
            _queryStringForMarkerDetails_UE.Add("pLineGrp", pLineGrp);
            _queryStringForMarkerDetails_UE.Add("pIOUType", "N");
            _queryStringForMarkerDetails_UE.Add("pSearchType", "O");
            _queryStringForMarkerDetails_UE.Add("pShowSubLevel", "Y");
            _queryStringForMarkerDetails_UE.Add("pShift", "3");
            _queryStringForMarkerDetails_UE.Add("pShowOverDueOnly", "N");
            _queryStringForMarkerDetails_UE.Add("pShowLevel", "0");

            Document _doc = ExportAtRptMarker_UE_Report(_queryStringForMarkerDetails_UE, false);
            if (!_doc.Equals(new Document())) {
                if (pIsExtraComm == "Y") {
                    rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(_doc.Pages);
                }
                else {
                    rptSalaryStatementSummary.Document.Pages.AddRange(_doc.Pages);
                }
            }
            #endregion





            if (pIsExtraComm == "Y") {
                return ExportPDF(rptSalaryStatementSummary_ExtraComm.Document);
            }
            else {
                return ExportPDF(rptSalaryStatementSummary.Document);
            }

        }

        //NOTE: 2023-03-14 針對越南增加糧單 template 對應
        private byte[] ExportAtRptSalaryStatement_StarEmpire() {
            List<GetCountryListResult> _locGrpLst = __info.GetCountryList();
            string pLocationGrp = "";
            string pTryRunMode = "";
            string pIsIncludeSummaryDownDtl = "Y";
            string pIsIncludeFoodDrinkBF = "Y";
            string pIsIncludeMarkerRpt = "Y";
            string pIsIncludeExpenseBF = "Y";
            string pIsIncludeMthEndExpense = "Y";
            string pIsIncludeRewards = "Y";
            string pLocationGrpDtl = "";
            string pIsExtraComm = "N";

            //  string _txtTitleName, _txtFullName, _txtC_Comm, _txtS_Comm, _txtI_Comm, _txtTotal;

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pWatermark"] is string) pWatermark = __valCollect["pWatermark"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pTryRunMode"] is string) pTryRunMode = __valCollect["pTryRunMode"].ToString();
            if (__valCollect["pIsIncludeSummaryDownDtl"] is string) pIsIncludeSummaryDownDtl = __valCollect["pIsIncludeSummaryDownDtl"].ToString();
            if (__valCollect["pIsIncludeFoodDrinkBF"] is string) pIsIncludeFoodDrinkBF = __valCollect["pIsIncludeFoodDrinkBF"].ToString();
            if (__valCollect["pIsIncludeMarkerRpt"] is string) pIsIncludeMarkerRpt = __valCollect["pIsIncludeMarkerRpt"].ToString();
            if (__valCollect["pIsIncludeExpenseBF"] is string) pIsIncludeExpenseBF = __valCollect["pIsIncludeExpenseBF"].ToString();
            if (__valCollect["pIsIncludeMthEndExpense"] is string) pIsIncludeMthEndExpense = __valCollect["pIsIncludeMthEndExpense"].ToString();
            if (__valCollect["pIsIncludeRewards"] is string) pIsIncludeRewards = __valCollect["pIsIncludeRewards"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pLocationGrpDtl"] is string) pLocationGrpDtl = __valCollect["pLocationGrpDtl"].ToString();
            if (__valCollect["pIsExtraComm"] is string) pIsExtraComm = __valCollect["pIsExtraComm"].ToString();

            Bitmap _watermark = new Bitmap(1000, 800);
            Graphics _g = Graphics.FromImage(_watermark);
            StringFormat _strFormat = new StringFormat();
            _strFormat.Alignment = StringAlignment.Center;
            _strFormat.LineAlignment = StringAlignment.Center;
            _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormat);
            rotateImage(_watermark, 45);

            __watermark = _watermark;

            GetAgentByAgentCodeIn_ReportResult _mAgent = __info.GetAgentByAgentCodeIn_Report(pAgentCodeIns).FirstOrDefault();
            __rateList = __info.GetMthEndFxRateByYearMth_Report(pYearMth);


            __year = pYearMth.Substring(0, 4);
            __month = pYearMth.Substring(4, 2);
            __AgentCode_Display = _mAgent.wAgentCode_Display;
            __AgentCode = _mAgent.wAgentCode;
            __langCode = pLangCode;
            __rptPrintTime = DateTime.Now.ToString("yyyy-MM-dd");
            //TODO: 2023-03-14 應該會需要有 VN 的語系對應處理
            if (__langCode == "en-GB" || __langCode == "ko-KR" || __langCode == "th-TH") {
                string _fullMonthName = new DateTime(2016, Int32.Parse(__month), 1).ToString("MMMM", CultureInfo.InvariantCulture);
                __rptYear = __year;
                __rptMonth = _fullMonthName;
                __rptAccountTypeName = "Identity: " + GetAccountTypeLevelName(_mAgent.wAccountType);
                __rptAgentName = string.IsNullOrEmpty(_mAgent.wEName) ? _mAgent.wCName : _mAgent.wEName;
            }
            else if (__langCode == "ja-JP") {
                __rptYear = __year + " 年";
                __rptMonth = __month + " 月";
                __rptAccountTypeName = "身分: " + _mAgent.wAccountTypeCName;
                __rptAgentName = _mAgent.wCName;
            }
            else {        // default for ja-JP and zh-TW
                __rptYear = __year + " 年";
                __rptMonth = __month + " 月";
                __rptAccountTypeName = "身份: " + _mAgent.wAccountTypeCName;
                __rptAgentName = _mAgent.wCName;
            }




            // New Salary statement active report template
            //AtRptSalaryStatement_UE_Summary rptSalaryStatementSummary = new AtRptSalaryStatement_UE_Summary();
            //AtRptSalaryStatement_UE_Summary rptSalaryStatementSummary_ExtraComm = new AtRptSalaryStatement_UE_Summary();
            var rptSalaryStatementSummary = new AtRptSalaryStatement_Summary_For_StarEmpire();
            #region  佣金單 - 業績概況
            List<GetSettleTranSummary_ReportResult> _settleTranSummary = __info.GetSettleTranSummary_Report(pYearMth, pAgentCodeIns, pTryRunMode);
            List<GetSettleTranSumLastSixMth_ReportResult> _settleTranSumLastSixMth = __info.GetSettleTranSumLastSixMth_Report(pYearMth, pAgentCodeIns, pTryRunMode);
            List<GetMthEndAgentRanking_ReportResult> _mthEndAgentRanking = __info.GetMthEndAgentRanking_Report(pYearMth, pAgentCodeIns, pTryRunMode);

            // For Part 1,2,3,4
            List<GetSettleTranDtl_ReportResult> _settleTranDtl = __info.GetSettleTranDtl_Report(pYearMth, pAgentCodeIns, pTryRunMode);

            // For Part 1 Rolling subReport
            List<GetSettleTranDtlCount_ReportResult> _etSettleTranDtlCountList = __info.GetSettleTranDtlCount_Report(pYearMth, pAgentCodeIns, pTryRunMode);

            // For Part 1 BFPoint subReport
            List<GetBFPointSummary_ReportResult> _BFPointSummaryList = __info.GetBFPointSummary_Report(pAgentCodeIns, __year, __month);

            // Get lang list record
            // TODO: 語系對應該要有針對越南的部分
            __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_Summary");

            __lookupLangList = __info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" || q.wType == "TT_LOCATION" || q.wType == "TT_LINEGRP" || q.wType == "TT_EXPENSE_TYPE").ToList();

            __compNameByLang = __info.GetRptCompNameByLang(pLangCode).ToList();

            List<GetRptLangResult> _PointLangList = __info.GetRptLang(__langCode, "SalaryStatementSum_PointSub");
            List<GetRptLangResult> _RollLangList = __info.GetRptLang(__langCode, "SalaryStatementSum_RollSub");



            //if (pIsExtraComm == "Y") {
            //    rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
            //    rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
            //    rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
            //    rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
            //    rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
            //    rptSalaryStatementSummary_ExtraComm.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrintTime", Value = __rptPrintTime, PromptUser = false });

            //    rptSalaryStatementSummary_ExtraComm.SetParam(_settleTranSummary, _settleTranDtl, _settleTranSumLastSixMth, _etSettleTranDtlCountList,
            //                                        _BFPointSummaryList, _mthEndAgentRanking, __langList, __langCode, _PointLangList, _RollLangList);

            //    if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatementSummary_ExtraComm.Watermark = _watermark;
            //    rptSalaryStatementSummary_ExtraComm.Run(false);
            //}
            //else {
            rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
            rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
            rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
            rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
            rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
            rptSalaryStatementSummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrintTime", Value = __rptPrintTime, PromptUser = false });

            rptSalaryStatementSummary.SetParam(_settleTranSummary, _settleTranDtl, _settleTranSumLastSixMth, _etSettleTranDtlCountList,
                                                _BFPointSummaryList, _mthEndAgentRanking, __langList, __langCode, _PointLangList, _RollLangList);

            if (!string.IsNullOrEmpty(pWatermark)) rptSalaryStatementSummary.Watermark = _watermark;
            rptSalaryStatementSummary.Run(false);
            //}

            #endregion

            #region 佣金單 - 下線收益
            //if (pIsIncludeSummaryDownDtl == "Y") {
            //2019-08-13 佣金單 - 下線收益
            //AtRptSalaryStatement_UE_DnLine rptSalarySummaryDownDtl_UE = new AtRptSalaryStatement_UE_DnLine();

            // Get lang list record
            //__langList = __info.GetRptLang(__langCode, "AtRptSS_UE_DnLine");

            //List<GetMthEndRpt_V2Result> _monthEndDtlLst = __info.GetMthEndRptDetailComplex(0, string.Empty, pYearMth, pAgentCodeIns, pLineGrp, "N", pLocationGrpDtl, pTryRunMode).OrderBy(q => q.wSettleLevel).ThenBy(q => q.wDnAgentCode).ThenBy(q => q.wCompNo).ToList();

            //if (_monthEndDtlLst.Count() > 0) {
            //    foreach (var item in _monthEndDtlLst) {
            //if (__compNameByLang.Where(q => q.wCompNo == item.wCompNo).Any())
            //    item.wCompCName = __compNameByLang.Where(q => q.wCompNo == item.wCompNo).FirstOrDefault().wName;
            //        if (__compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).Any())
            //            item.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == item.wCageCodeIn).FirstOrDefault().wCageName;
            //        item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
            //        item.wS_Roll = item.wS_Roll == 0 ? null : item.wS_Roll / 10000;
            //        item.wI_Roll = item.wI_Roll == 0 ? null : item.wI_Roll / 10000;
            //        item.wCI_Roll = item.wCI_Roll == 0 ? null : item.wCI_Roll / 10000;
            //        item.wMI_Roll = item.wMI_Roll == 0 ? null : item.wMI_Roll / 10000;
            //        item.wTOTIOU_Roll = item.wTOTIOU_Roll == 0 ? null : item.wTOTIOU_Roll / 10000;
            //        item.wDOWN_Roll = item.wDOWN_Roll == 0 ? null : item.wDOWN_Roll / 10000;
            //        item.wCI_CommToComp = item.wCI_CommToComp == 0 ? null : -1 * item.wCI_CommToComp;
            //    }
            //}

            //var _downDtlList = (from record in _monthEndDtlLst
            //                    group record by new { record.wCurrCode, record.wSettleLevel, record.wDnAgentCode_Display } into temp
            //                    select new GetMthEndRpt_V2Result() {
            //                        wCurrCode = temp.FirstOrDefault().wCurrCode,
            //                        wDnAgentCName = temp.FirstOrDefault().wDnAgentCName,
            //                        wDnAgentCodeIn = temp.FirstOrDefault().wDnAgentCodeIn,
            //                        wDnAgentCode = temp.FirstOrDefault().wDnAgentCode,
            //                        wSettleLevel = temp.FirstOrDefault().wSettleLevel,
            //                        wC_Roll = temp.Sum(s => s.wC_Roll),
            //                        wS_Roll = temp.Sum(s => s.wS_Roll),
            //                        wI_Roll = temp.Sum(s => s.wI_Roll),
            //                        wCI_Roll = temp.Sum(s => s.wCI_Roll),
            //                        wMI_Roll = temp.Sum(s => s.wMI_Roll),
            //                        wC_Comm = temp.Sum(s => s.wC_Comm),
            //                        wS_Comm = temp.Sum(s => s.wS_Comm),
            //                        wI_Comm = temp.Sum(s => s.wI_Comm),
            //                        wCI_Comm = temp.Sum(s => s.wCI_Comm),
            //                        wMI_Comm = temp.Sum(s => s.wMI_Comm),
            //                        wAllComm = temp.Sum(s => s.wC_Comm + s.wS_Comm + s.wI_Comm + s.wCI_Comm + s.wMI_Comm), //wC_Comm+wS_Comm+wI_Comm+wCI_Comm+wMI_Comm
            //                        wC_Drink = temp.Sum(s => s.wC_Drink),
            //                        wS_Drink = temp.Sum(s => s.wS_Drink),
            //                        wI_Drink = temp.Sum(s => s.wI_Drink),
            //                        wCI_Drink = temp.Sum(s => s.wCI_Drink),
            //                        wMI_Drink = temp.Sum(s => s.wMI_Drink),
            //                        wTOTIOU_Roll = temp.Sum(s => s.wTOTIOU_Roll),
            //                        wTOTIOU_Comm = temp.Sum(s => s.wTOTIOU_Comm),
            //                        wTOTIOU_Drink = temp.Sum(s => s.wTOTIOU_Drink),
            //                        wCI_CommToComp = temp.Sum(s => s.wCI_CommToComp)
            //                    }).OrderBy(o => o.wLocationGrp).ThenBy(o => o.wCurrCode).ThenBy(o => o.wSettleLevel).ToList();


            //rptSalarySummaryDownDtl_UE.SetParam(__langList, __langCode);
            //rptSalarySummaryDownDtl_UE.DataSource = _downDtlList;

            //rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
            //rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
            //rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
            //rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
            //rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
            //rptSalarySummaryDownDtl_UE.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrintTime", Value = __rptPrintTime, PromptUser = false });

            //if (!string.IsNullOrEmpty(pWatermark)) rptSalarySummaryDownDtl_UE.Watermark = _watermark;
            //rptSalarySummaryDownDtl_UE.Run(false);
            //if (pIsExtraComm == "Y") {
            //    rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(rptSalarySummaryDownDtl_UE.Document.Pages);
            //}
            //else {
            //    rptSalaryStatementSummary.Document.Pages.AddRange(rptSalarySummaryDownDtl_UE.Document.Pages);
            //}

            // }
            #endregion

            #region 佣金單 - 借款概況
            // if (pIsIncludeMarkerRpt == "Y") {
            //NameValueCollection _queryStringForMarkerSummaryDtl_UE = new NameValueCollection();
            //_queryStringForMarkerSummaryDtl_UE.Add("pAgentCodeIn", pAgentCodeIns);
            //_queryStringForMarkerSummaryDtl_UE.Add("pCompanies", string.Join(",", __info.GetRptCompanyList(0, pLocationGrp, "A").Select(q => q.wCompNo).ToArray<int>()));
            //_queryStringForMarkerSummaryDtl_UE.Add("pShowAll", "");
            //_queryStringForMarkerSummaryDtl_UE.Add("pShowReturn", "N");
            //_queryStringForMarkerSummaryDtl_UE.Add("pRefNo", "");
            //_queryStringForMarkerSummaryDtl_UE.Add("pSettleDate", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE));
            //_queryStringForMarkerSummaryDtl_UE.Add("pLineGrp", pLineGrp);
            //_queryStringForMarkerSummaryDtl_UE.Add("pIOUType", "N");
            //_queryStringForMarkerSummaryDtl_UE.Add("pSearchType", "O");
            //_queryStringForMarkerSummaryDtl_UE.Add("pShowSubLevel", "Y");
            //_queryStringForMarkerSummaryDtl_UE.Add("pShift", "3");
            //_queryStringForMarkerSummaryDtl_UE.Add("pShowOverDueOnly", "N");
            //_queryStringForMarkerSummaryDtl_UE.Add("pShowLevel", "0");

            //Document _doc_markerSum = ExportAtRptMarkerSummaryDtl_UE_Report(_queryStringForMarkerSummaryDtl_UE, false);
            //if (!_doc_markerSum.Equals(new Document())) {
            //    if (pIsExtraComm == "Y") {
            //        rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(_doc_markerSum.Pages);
            //    }
            //    else {
            //        rptSalaryStatementSummary.Document.Pages.AddRange(_doc_markerSum.Pages);
            //    }
            //}

            //  }
            #endregion

            #region  佣金單 - 借款概況(4)
            //Parameter in marker details
            //NameValueCollection _queryStringForMarkerDetails_UE = new NameValueCollection();
            //_queryStringForMarkerDetails_UE.Add("pAgentCodeIn", pAgentCodeIns);
            //_queryStringForMarkerDetails_UE.Add("pCompanies", string.Join(",", __info.GetRptCompanyList(0, pLocationGrp, "A").Select(q => q.wCompNo).ToArray<int>()));
            //_queryStringForMarkerDetails_UE.Add("pShowAll", "");
            //_queryStringForMarkerDetails_UE.Add("pShowReturn", "N");
            //_queryStringForMarkerDetails_UE.Add("pRefNo", "");
            //_queryStringForMarkerDetails_UE.Add("pSettleDate", DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE));
            //_queryStringForMarkerDetails_UE.Add("pLineGrp", pLineGrp);
            //_queryStringForMarkerDetails_UE.Add("pIOUType", "N");
            //_queryStringForMarkerDetails_UE.Add("pSearchType", "O");
            //_queryStringForMarkerDetails_UE.Add("pShowSubLevel", "Y");
            //_queryStringForMarkerDetails_UE.Add("pShift", "3");
            //_queryStringForMarkerDetails_UE.Add("pShowOverDueOnly", "N");
            //_queryStringForMarkerDetails_UE.Add("pShowLevel", "0");

            //Document _doc = ExportAtRptMarker_UE_Report(_queryStringForMarkerDetails_UE, false);
            //if (!_doc.Equals(new Document())) {
            //    if (pIsExtraComm == "Y") {
            //        rptSalaryStatementSummary_ExtraComm.Document.Pages.AddRange(_doc.Pages);
            //    }
            //    else {
            //        rptSalaryStatementSummary.Document.Pages.AddRange(_doc.Pages);
            //    }
            //}
            #endregion





            //if (pIsExtraComm == "Y") {
            //    return ExportPDF(rptSalaryStatementSummary_ExtraComm.Document);
            //}
            //else {
            return ExportPDF(rptSalaryStatementSummary.Document);
            //}

        }

        private Document ExportAtRptExpSummaryReport(NameValueCollection _valCollect, Boolean export = true) {
            // MultiLang
            string _langCode = pLangCode;
            if (_valCollect["pAgentCodeIn"] is string) pAgentCodeIn = _valCollect["pAgentCodeIn"].ToString();
            if (_valCollect["pAgentCodeIn"] is string) pAgentCodeIn = _valCollect["pAgentCodeIn"].ToString();

            //__langList = __info.GetRptLang(_langCode, "rMarkerReport").ToList();

            List<GetRptMthEndExpenseSumResult> _expenseSumLst = __info.GetRptMthEndExpenseSum(pAgentCodeIn, __year, __month);

            List<GetLookUpLangResult> _lookUpLangList = __info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_EXPENSE_TYPE" || q.wType == "TT_LOCATION").ToList();

            if (_expenseSumLst.Count() > 0) {
                AtRptSalaryStatement_ExpSum rptExpSum = new AtRptSalaryStatement_ExpSum();

                // Get lang list record
                __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_ExpSum");

                List<GetRptLangResult> _ExpSumSubLangList = __info.GetRptLang(__langCode, "SalaryStatementExpSum_Sub");

                try {
                    rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                    rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                    rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                    rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                    rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                    if (__rateList != null) {
                        rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCNYRate", Value = __rateList.Where(w => w.wCurrCode == "CNY" && w.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily.ToString("#,##0.######")).FirstOrDefault(), PromptUser = false });
                        rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPHPRate", Value = __rateList.Where(w => w.wCurrCode == "PHP" && w.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily.ToString("#,##0.######")).FirstOrDefault(), PromptUser = false });
                        rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAUDRate", Value = __rateList.Where(w => w.wCurrCode == "AUD" && w.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily.ToString("#,##0.######")).FirstOrDefault(), PromptUser = false });
                        rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pKRWRate", Value = __rateList.Where(w => w.wCurrCode == "KRW" && w.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily.ToString("#,##0.######")).FirstOrDefault(), PromptUser = false });
                        rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTWDRate", Value = __rateList.Where(w => w.wCurrCode == "TWD" && w.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily.ToString("#,##0.######")).FirstOrDefault(), PromptUser = false });
                        rptExpSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUSDRate", Value = __rateList.Where(w => w.wCurrCode == "USD" && w.wToCurrCode == "HKD").Select(s => s.wFxRateDivideDaily.ToString("#,##0.######")).FirstOrDefault(), PromptUser = false });
                    }

                    rptExpSum.SetParam(_expenseSumLst, __langList, __langCode, _ExpSumSubLangList, _lookUpLangList);

                }
                catch (Exception ex) {
                    AcsUtils.WriteEvtLog(ex.Message, ex);
                }

                if (!string.IsNullOrEmpty(pWatermark)) rptExpSum.Watermark = __watermark;
                rptExpSum.Run(false);
                if (export) {
                    ExportPDF(rptExpSum.Document);
                }
                else {
                    return rptExpSum.Document;
                }
            }
            else {
                Document _rtn = new Document();
                return _rtn;
            }
            /*
			if (_markerDataLst.Count() > 0) {
				AtRptSalaryStatement_MarkerSum rptMarkerFinal = new AtRptSalaryStatement_MarkerSum();
				AtRptSalaryStatement_MarkerSum rptMarker = new AtRptSalaryStatement_MarkerSum();

				try {
					rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
					rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
					rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode_Display, PromptUser = false });
					rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });

					rptMarker.SetParam(_markerDataLst, langDict, _langCode);

					var _sumDataList = _markerDataLst
									.GroupBy(g => new { g.wAgentCode, g.wLocationCName, g.wCurrCode })
									.Select(cl => new {
										wAgentCode = cl.First().wAgentCode,
										wLocationCName = cl.First().wLocationCName,
										wCurrCode = cl.First().wCurrCode,
										wAmount = cl.Sum(c => c.wAmount) ?? 0,
										wPenalty = cl.Sum(c => c.wPenalty) ?? 0,
										wOutstanding = cl.Sum(c => c.wOutstanding) ?? 0
									})
									.OrderBy(o => o.wAgentCode).ToList();
					rptMarker.DataSource = _sumDataList;

				} catch (Exception ex) {
					AcsUtils.WriteEvtLog(ex.Message, ex);
				}

				rptMarker.Run(false);
				rptMarkerFinal.Document.Pages.AddRange(rptMarker.Document.Pages);
				if (export) {
					ExportPDF(rptMarkerFinal.Document);
				} else {
					return rptMarkerFinal.Document;
				}

			} else {
				Document _rtn = new Document();
				return _rtn;
			}
			*/
            return new Document();
        }

        private Document ExportAtRptMarkerSummaryReport(NameValueCollection _valCollect, Boolean export = true) {
            string pAgentCodeIn = "";
            string pIOUType = "";
            string pSearchType = "";
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pAgentSubLevelCName = "";
            string pShowLevel = "";
            string pShowLineGrp = "";
            string pIncludeOthLineGrp = "";
            string pLocation = "";
            string pLocationName = "";
            string pLocationGrp = "";
            int? pOverDueDays = null;

            if (_valCollect["pAgentCodeIn"] is string) pAgentCodeIn = _valCollect["pAgentCodeIn"].ToString();
            if (_valCollect["pCompanies"] is string) pCompanies = _valCollect["pCompanies"].ToString();
            if (_valCollect["pCages"] is string) pCages = _valCollect["pCages"].ToString();
            if (_valCollect["pShowAll"] is string) pShowAll = _valCollect["pShowAll"].ToString();
            if (_valCollect["pShowReturn"] is string) pShowReturn = _valCollect["pShowReturn"].ToString();
            if (_valCollect["pRefNo"] is string) pRefNo = _valCollect["pRefNo"].ToString();
            if (_valCollect["pSettleDate"] is string) DateTime.TryParse(_valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (_valCollect["pLineGrp"] is string) pLineGrp = _valCollect["pLineGrp"].ToString();
            if (_valCollect["pIOUType"] is string) pIOUType = _valCollect["pIOUType"].ToString();
            if (_valCollect["pSearchType"] is string) pSearchType = _valCollect["pSearchType"].ToString();
            if (_valCollect["pShowSubLevel"] is string) pShowSubLevel = _valCollect["pShowSubLevel"].ToString();
            if (_valCollect["pShift"] is string) pShift = _valCollect["pShift"].ToString();
            if (_valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = _valCollect["pShowOverDueOnly"].ToString();
            if (_valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = _valCollect["pAgentSubLevelCName"].ToString();
            if (_valCollect["pShowLevel"] is string) pShowLevel = _valCollect["pShowLevel"].ToString();
            if (_valCollect["pShowLineGrp"] is string) pShowLineGrp = _valCollect["pShowLineGrp"].ToString();
            if (_valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = _valCollect["pIncludeOthLineGrp"].ToString();
            if (_valCollect["pOverDueDays"] is string && _valCollect["pOverDueDays"].ToString() != "") pOverDueDays = Convert.ToInt16(_valCollect["pOverDueDays"].ToString());
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();

            //For display
            string pAgentID = "";
            string pAgentCName = "";
            if (_valCollect["pAgentID"] is string) pAgentID = _valCollect["pAgentID"].ToString();
            if (_valCollect["pAgentCName"] is string) pAgentCName = _valCollect["pAgentCName"].ToString();

            __showReturn = pShowReturn;

            // MultiLang
            string _langCode = pLangCode;

            __langList = __info.GetRptLang(_langCode, "rMarkerReport").ToList();

            List<GetRptMarker_ReportResult> _markerDataLst = __info.GetMarker_Report(pAgentCodeIn, "N", pSearchType, pShowSubLevel, pCompanies, pCages, pRefNo, pSettleDate, pShift, pLineGrp, pShowLevel,
                                                                                 pShowOverDueOnly, pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, pType, pLangCode);

            List<GetRptCompNameByLangResult> __compNameByLang = __info.GetRptCompNameByLang(pLangCode);

            foreach (GetRptMarker_ReportResult _r in _markerDataLst) {
                _r.wAgentCode = System.String.Format("{0} ({1})", _r.wAgentCode_Display, _r.wAgentCName) + _r.wAgentRoll;

                if (_r.wCurDateTime != null) {
                    _r.wCurDateTime = ((DateTime)_r.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)_r.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wCurDateTime)) ? 1 : 0);
                }
                if (__compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).Any()) {
                    if (!string.IsNullOrEmpty(__compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).FirstOrDefault().wLocationName))
                        _r.wLocationCName = __compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).FirstOrDefault().wLocationName;
                }
            }

            //foreach (GetRptMarker_ReportResult _r in _markerDataLst) {
            //    _r.wAgentCode = System.String.Format("{0} ({1})", _r.wAgentCode_Display, _r.wAgentCName) + _r.wAgentRoll;

            //    if (_r.wCurDateTime != null) {
            //        _r.wCurDateTime = ((DateTime)_r.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
            //        ((DateTime)_r.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wCurDateTime)) ? 1 : 0);
            //    }
            //    if (__compNameByLang.Where(q => q.wCompNo == _r.wCompNo).Any()) {
            //        if (!string.IsNullOrEmpty(__compNameByLang.Where(q => q.wCompNo == _r.wCompNo).FirstOrDefault().wLocationName))
            //            _r.wLocationCName = __compNameByLang.Where(q => q.wCompNo == _r.wCompNo).FirstOrDefault().wLocationName;
            //    }
            //}

            //List<getcage>

            if (_markerDataLst.Count() > 0) {
                AtRptSalaryStatement_MarkerSum rptMarkerFinal = new AtRptSalaryStatement_MarkerSum();
                AtRptSalaryStatement_MarkerSum rptMarker = new AtRptSalaryStatement_MarkerSum();

                // Get lang list record
                __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_MarkerSum");

                List<GetRptLangResult> _MarkerSumSubLangList = __info.GetRptLang(__langCode, "SalaryStatementMarkerSum_Sub");

                try {
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                    rptMarker.SetParam(_markerDataLst, __langList, __langCode, _MarkerSumSubLangList);

                    var _sumDataList = _markerDataLst
                                    .GroupBy(g => new { g.wAgentCode, g.wLocationCName, g.wCurrCode })
                                    .Select(cl => new {
                                        wAgentCode = cl.First().wAgentCode,
                                        wLocationCName = cl.First().wLocationCName,
                                        wCurrCode = cl.First().wCurrCode,
                                        wAmount = cl.Sum(c => c.wAmount) ?? 0,
                                        wPenalty = cl.Sum(c => c.wPenalty) ?? 0,
                                        wOutstanding = cl.Sum(c => c.wOutstanding) ?? 0
                                    })
                                    .OrderBy(o => o.wAgentCode).ToList();
                    rptMarker.DataSource = _sumDataList;

                }
                catch (Exception ex) {
                    AcsUtils.WriteEvtLog(ex.Message, ex);
                }

                if (!string.IsNullOrEmpty(pWatermark)) rptMarker.Watermark = __watermark;
                rptMarker.Run(false);
                rptMarkerFinal.Document.Pages.AddRange(rptMarker.Document.Pages);
                if (export) {
                    ExportPDF(rptMarkerFinal.Document);
                }
                else {
                    return rptMarkerFinal.Document;
                }

            }
            else {
                Document _rtn = new Document();
                return _rtn;
            }

            return new Document();
        }

        private Document ExportAtRptMarkerReport(NameValueCollection _valCollect, Boolean export = true) {
            string pAgentCodeIn = "";
            string pIOUType = "";
            string pSearchType = "";
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pAgentSubLevelCName = "";
            string pShowLevel = "";
            string pShowLineGrp = "";
            string pIncludeOthLineGrp = "";
            string pLocation = "";
            string pLocationName = "";
            string pLocationGrp = "";
            int? pOverDueDays = null;

            if (_valCollect["pAgentCodeIn"] is string) pAgentCodeIn = _valCollect["pAgentCodeIn"].ToString();
            if (_valCollect["pCages"] is string) pCages = _valCollect["pCages"].ToString();
            if (_valCollect["pCompanies"] is string) pCompanies = _valCollect["pCompanies"].ToString();
            if (_valCollect["pShowAll"] is string) pShowAll = _valCollect["pShowAll"].ToString();
            if (_valCollect["pShowReturn"] is string) pShowReturn = _valCollect["pShowReturn"].ToString();
            if (_valCollect["pRefNo"] is string) pRefNo = _valCollect["pRefNo"].ToString();
            if (_valCollect["pSettleDate"] is string) DateTime.TryParse(_valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (_valCollect["pLineGrp"] is string) pLineGrp = _valCollect["pLineGrp"].ToString();
            if (_valCollect["pIOUType"] is string) pIOUType = _valCollect["pIOUType"].ToString();
            if (_valCollect["pSearchType"] is string) pSearchType = _valCollect["pSearchType"].ToString();
            if (_valCollect["pShowSubLevel"] is string) pShowSubLevel = _valCollect["pShowSubLevel"].ToString();
            if (_valCollect["pShift"] is string) pShift = _valCollect["pShift"].ToString();
            if (_valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = _valCollect["pShowOverDueOnly"].ToString();
            if (_valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = _valCollect["pAgentSubLevelCName"].ToString();
            if (_valCollect["pShowLevel"] is string) pShowLevel = _valCollect["pShowLevel"].ToString();
            if (_valCollect["pShowLineGrp"] is string) pShowLineGrp = _valCollect["pShowLineGrp"].ToString();
            if (_valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = _valCollect["pIncludeOthLineGrp"].ToString();
            if (_valCollect["pOverDueDays"] is string && _valCollect["pOverDueDays"].ToString() != "") pOverDueDays = Convert.ToInt16(_valCollect["pOverDueDays"].ToString());
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();

            //For display
            string pAgentID = "";
            string pAgentCName = "";
            if (_valCollect["pAgentID"] is string) pAgentID = _valCollect["pAgentID"].ToString();
            if (_valCollect["pAgentCName"] is string) pAgentCName = _valCollect["pAgentCName"].ToString();

            __showReturn = pShowReturn;

            // MultiLang
            string _langCode = pLangCode;

            __langList = __info.GetRptLang(_langCode, "rMarkerReport").ToList();

            List<GetRptMarker_ReportResult> _markerDataLst = __info.GetMarker_Report(pAgentCodeIn, "N", pSearchType, pShowSubLevel, pCompanies, pCages, pRefNo, pSettleDate, pShift, pLineGrp, pShowLevel,
                                                                                 pShowOverDueOnly, pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, pType, pLangCode);


            foreach (GetRptMarker_ReportResult _r in _markerDataLst) {
                _r.wAgentCode = System.String.Format("{0} ({1})", _r.wAgentCode_Display, _r.wAgentCName) + _r.wAgentRoll;

                if (_r.wCurDateTime != null) {
                    _r.wCurDateTime = ((DateTime)_r.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)_r.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wCurDateTime)) ? 1 : 0);
                }
                //if (__compNameByLang.Where(q => q.wCompNo == _r.wCompNo).Any()) {
                //    if (!string.IsNullOrEmpty(__compNameByLang.Where(q => q.wCompNo == _r.wCompNo).FirstOrDefault().wName))
                //        _r.wCompCName = __compNameByLang.Where(q => q.wCompNo == _r.wCompNo).FirstOrDefault().wName;
                //}
                if (__compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).Any()) {
                    if (!string.IsNullOrEmpty(__compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).FirstOrDefault().wCageName))
                        _r.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).FirstOrDefault().wCageName;
                }
                if (__lookupLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == _r.wLocationEName).Any()) {
                    if (!string.IsNullOrEmpty(__lookupLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == _r.wLocationEName).FirstOrDefault().wTitle))
                        _r.wLocationCName = __lookupLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == _r.wLocationEName).FirstOrDefault().wTitle;
                }
            }

            string pShowSubLevelCName = "";
            if (_markerDataLst.Count() > 0) {
                AtRptSalaryStatement_MarkerDtl rptMarkerFinal = new AtRptSalaryStatement_MarkerDtl();
                AtRptSalaryStatement_MarkerDtl rptMarker = new AtRptSalaryStatement_MarkerDtl();

                // Get lang list record
                __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_MarkerDtl");
                List<GetRptLangResult> _MarkerDtlSubLangList = __info.GetRptLang(__langCode, "SalaryStatementMarkerDtl_Sub");

                try {
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode_Display, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                    rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                    rptMarker.SetParam(_markerDataLst, __langList, __langCode, _MarkerDtlSubLangList, (__year + __month));

                }
                catch (Exception ex) {
                    AcsUtils.WriteEvtLog(ex.Message, ex);
                }
                rptMarker.DataSource = _markerDataLst;

                rptMarker.Run(false);
                rptMarkerFinal.Document.Pages.AddRange(rptMarker.Document.Pages);
                if (export) {
                    ExportPDF(rptMarkerFinal.Document);
                }
                else {
                    return rptMarkerFinal.Document;
                }

            }
            else {
                Document _rtn = new Document();
                return _rtn;
            }

            return new Document();
        }

        private Document ExportAtRptRewardsSummaryReport(NameValueCollection _valCollect, Boolean export = true) {
            // MultiLang
            string _langCode = pLangCode;
            string pTryRunMode = "Y";

            if (_valCollect["pTryRunMode"] is string) pTryRunMode = _valCollect["pTryRunMode"].ToString();
            //__langList = __info.GetRptLang(_langCode, "rMarkerReport").ToList();

            List<GetSettleTranRewardsSummary_ReportResult> _expenseSumLst = __info.GetSettleTranRewardsSummary_Report(pYearMth, pAgentCodeIn, pTryRunMode);

            if (_expenseSumLst.Count() > 0) {
                AtRptSalaryStatement_RewardsSummary rptRewardsSum = new AtRptSalaryStatement_RewardsSummary();

                // Get lang list record
                __langList = __info.GetRptLang(__langCode, "AtRptSalaryStatement_Summary");

                try {
                    rptRewardsSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                    rptRewardsSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                    rptRewardsSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                    rptRewardsSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                    rptRewardsSum.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });

                    rptRewardsSum.SetParam(_expenseSumLst, __langList, __langCode);

                }
                catch (Exception ex) {
                    AcsUtils.WriteEvtLog(ex.Message, ex);
                }

                if (!string.IsNullOrEmpty(pWatermark)) rptRewardsSum.Watermark = __watermark;
                rptRewardsSum.Run(false);
                if (export) {
                    ExportPDF(rptRewardsSum.Document);
                }
                else {
                    return rptRewardsSum.Document;
                }
            }
            else {
                Document _rtn = new Document();
                return _rtn;
            }
            return new Document();
        }

        //2019-08-12 佣金單 - 借款概況
        private Document ExportAtRptMarkerSummaryDtl_UE_Report(NameValueCollection _valCollect, Boolean export = true) {
            string pAgentCodeIn = "";
            string pIOUType = "";
            string pSearchType = "";
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pAgentSubLevelCName = "";
            string pShowLevel = "";
            string pShowLineGrp = "";
            string pIncludeOthLineGrp = "";
            string pLocation = "";
            string pLocationName = "";
            string pLocationGrp = "";
            int? pOverDueDays = null;

            if (_valCollect["pAgentCodeIn"] is string) pAgentCodeIn = _valCollect["pAgentCodeIn"].ToString();
            if (_valCollect["pCompanies"] is string) pCompanies = _valCollect["pCompanies"].ToString();
            if (_valCollect["pCages"] is string) pCages = _valCollect["pCages"].ToString();
            if (_valCollect["pShowAll"] is string) pShowAll = _valCollect["pShowAll"].ToString();
            if (_valCollect["pShowReturn"] is string) pShowReturn = _valCollect["pShowReturn"].ToString();
            if (_valCollect["pRefNo"] is string) pRefNo = _valCollect["pRefNo"].ToString();
            if (_valCollect["pSettleDate"] is string) DateTime.TryParse(_valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (_valCollect["pLineGrp"] is string) pLineGrp = _valCollect["pLineGrp"].ToString();
            if (_valCollect["pIOUType"] is string) pIOUType = _valCollect["pIOUType"].ToString();
            if (_valCollect["pSearchType"] is string) pSearchType = _valCollect["pSearchType"].ToString();
            if (_valCollect["pShowSubLevel"] is string) pShowSubLevel = _valCollect["pShowSubLevel"].ToString();
            if (_valCollect["pShift"] is string) pShift = _valCollect["pShift"].ToString();
            if (_valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = _valCollect["pShowOverDueOnly"].ToString();
            if (_valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = _valCollect["pAgentSubLevelCName"].ToString();
            if (_valCollect["pShowLevel"] is string) pShowLevel = _valCollect["pShowLevel"].ToString();
            if (_valCollect["pShowLineGrp"] is string) pShowLineGrp = _valCollect["pShowLineGrp"].ToString();
            if (_valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = _valCollect["pIncludeOthLineGrp"].ToString();
            if (_valCollect["pOverDueDays"] is string && _valCollect["pOverDueDays"].ToString() != "") pOverDueDays = Convert.ToInt16(_valCollect["pOverDueDays"].ToString());
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();

            //For display
            string pAgentID = "";
            string pAgentCName = "";
            if (_valCollect["pAgentID"] is string) pAgentID = _valCollect["pAgentID"].ToString();
            if (_valCollect["pAgentCName"] is string) pAgentCName = _valCollect["pAgentCName"].ToString();

            __showReturn = pShowReturn;

            // MultiLang
            string _langCode = pLangCode;

            __langList = __info.GetRptLang(_langCode, "AtRptSS_UE_MarkerSumDtl").ToList();

            List<GetRptMarker_ReportResult> _markerDataLst = __info.GetMarker_Report(pAgentCodeIn, "N", pSearchType, pShowSubLevel, pCompanies, pCages, pRefNo, pSettleDate, pShift, pLineGrp, pShowLevel,
                                                                                 pShowOverDueOnly, pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, pType, pLangCode);

            List<GetRptCompNameByLangResult> __compNameByLang = __info.GetRptCompNameByLang(pLangCode);

            foreach (GetRptMarker_ReportResult _r in _markerDataLst) {
                _r.wAgentCode = System.String.Format("{0} ({1})", _r.wAgentCode_Display, _r.wAgentCName) + _r.wAgentRoll;

                if (_r.wCurDateTime != null) {
                    _r.wCurDateTime = ((DateTime)_r.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)_r.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wCurDateTime)) ? 1 : 0);
                }
                if (__compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).Any()) {
                    if (!string.IsNullOrEmpty(__compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).FirstOrDefault().wLocationName))
                        _r.wLocationCName = __compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).FirstOrDefault().wLocationName;
                }
            }



            //if (_markerDataLst.Count() > 0) {
            AtRptSalaryStatement_UE_MarkerSumDtl rptMarkerFinal = new AtRptSalaryStatement_UE_MarkerSumDtl();
            AtRptSalaryStatement_UE_MarkerSumDtl rptMarker = new AtRptSalaryStatement_UE_MarkerSumDtl();

            // Get lang list record
            __langList = __info.GetRptLang(__langCode, "AtRptSS_UE_MarkerSumDtl");

            List<GetRptLangResult> _MarkerSumSubLangList = __info.GetRptLang(__langCode, "SS_UEMarkerSum");

            try {
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode, PromptUser = false });
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrintTime", Value = __rptPrintTime, PromptUser = false });

                rptMarker.SetParam(_markerDataLst, __langList, __langCode, _MarkerSumSubLangList);

                var _sumDataList = _markerDataLst
                                .GroupBy(g => new { g.wAgentCode, g.wLocationCName, g.wCurrCode })
                                .Select(cl => new {
                                    wAgentCode = cl.First().wAgentCode,
                                    wLocationCName = cl.First().wLocationCName,
                                    wCurrCode = cl.First().wCurrCode,
                                    wAmount = cl.Sum(c => c.wAmount) ?? 0,
                                    wPenalty = cl.Sum(c => c.wPenalty) ?? 0,
                                    wOutstanding = cl.Sum(c => c.wOutstanding) ?? 0
                                })
                                .OrderBy(o => o.wAgentCode).ToList();
                rptMarker.DataSource = _sumDataList;

            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex.Message, ex);
            }

            if (!string.IsNullOrEmpty(pWatermark)) rptMarker.Watermark = __watermark;
            rptMarker.Run(false);
            rptMarkerFinal.Document.Pages.AddRange(rptMarker.Document.Pages);
            if (export) {
                ExportPDF(rptMarkerFinal.Document);
            }
            else {
                return rptMarkerFinal.Document;
            }

            //} else {
            //    Document _rtn = new Document();
            //    return _rtn;
            //}

            return new Document();
        }
        //2019-08-14 佣金單 - 借款概況(4)
        private Document ExportAtRptMarker_UE_Report(NameValueCollection _valCollect, Boolean export = true) {
            string pAgentCodeIn = "";
            string pIOUType = "";
            string pSearchType = "";
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pAgentSubLevelCName = "";
            string pShowLevel = "";
            string pShowLineGrp = "";
            string pIncludeOthLineGrp = "";
            string pLocation = "";
            string pLocationName = "";
            string pLocationGrp = "";
            int? pOverDueDays = null;

            if (_valCollect["pAgentCodeIn"] is string) pAgentCodeIn = _valCollect["pAgentCodeIn"].ToString();
            if (_valCollect["pCages"] is string) pCages = _valCollect["pCages"].ToString();
            if (_valCollect["pCompanies"] is string) pCompanies = _valCollect["pCompanies"].ToString();
            if (_valCollect["pShowAll"] is string) pShowAll = _valCollect["pShowAll"].ToString();
            if (_valCollect["pShowReturn"] is string) pShowReturn = _valCollect["pShowReturn"].ToString();
            if (_valCollect["pRefNo"] is string) pRefNo = _valCollect["pRefNo"].ToString();
            if (_valCollect["pSettleDate"] is string) DateTime.TryParse(_valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (_valCollect["pLineGrp"] is string) pLineGrp = _valCollect["pLineGrp"].ToString();
            if (_valCollect["pIOUType"] is string) pIOUType = _valCollect["pIOUType"].ToString();
            if (_valCollect["pSearchType"] is string) pSearchType = _valCollect["pSearchType"].ToString();
            if (_valCollect["pShowSubLevel"] is string) pShowSubLevel = _valCollect["pShowSubLevel"].ToString();
            if (_valCollect["pShift"] is string) pShift = _valCollect["pShift"].ToString();
            if (_valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = _valCollect["pShowOverDueOnly"].ToString();
            if (_valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = _valCollect["pAgentSubLevelCName"].ToString();
            if (_valCollect["pShowLevel"] is string) pShowLevel = _valCollect["pShowLevel"].ToString();
            if (_valCollect["pShowLineGrp"] is string) pShowLineGrp = _valCollect["pShowLineGrp"].ToString();
            if (_valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = _valCollect["pIncludeOthLineGrp"].ToString();
            if (_valCollect["pOverDueDays"] is string && _valCollect["pOverDueDays"].ToString() != "") pOverDueDays = Convert.ToInt16(_valCollect["pOverDueDays"].ToString());
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();

            //For display
            string pAgentID = "";
            string pAgentCName = "";
            if (_valCollect["pAgentID"] is string) pAgentID = _valCollect["pAgentID"].ToString();
            if (_valCollect["pAgentCName"] is string) pAgentCName = _valCollect["pAgentCName"].ToString();

            __showReturn = pShowReturn;

            // MultiLang
            string _langCode = pLangCode;

            __langList = __info.GetRptLang(_langCode, "rMarkerReport").ToList();

            List<GetRptMarker_ReportResult> _markerDataLst = __info.GetMarker_Report(pAgentCodeIn, "N", pSearchType, pShowSubLevel, pCompanies, pCages, pRefNo, pSettleDate, pShift, pLineGrp, pShowLevel,
                                                                                 pShowOverDueOnly, pShowLineGrp, pIncludeOthLineGrp, pOverDueDays, pType, pLangCode);


            foreach (GetRptMarker_ReportResult _r in _markerDataLst) {
                _r.wAgentCode = System.String.Format("{0} ({1})", _r.wAgentCode_Display, _r.wAgentCName) + _r.wAgentRoll;

                if (_r.wCurDateTime != null) {
                    _r.wCurDateTime = ((DateTime)_r.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)_r.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wCurDateTime)) ? 1 : 0);
                }
                //if (__compNameByLang.Where(q => q.wCompNo == _r.wCompNo).Any()) {
                //    if (!string.IsNullOrEmpty(__compNameByLang.Where(q => q.wCompNo == _r.wCompNo).FirstOrDefault().wName))
                //        _r.wCompCName = __compNameByLang.Where(q => q.wCompNo == _r.wCompNo).FirstOrDefault().wName;
                //}
                if (__compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).Any()) {
                    if (!string.IsNullOrEmpty(__compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).FirstOrDefault().wCageName))
                        _r.wCompCName = __compNameByLang.Where(q => q.wCageCodeIn == _r.wCageCodeIn).FirstOrDefault().wCageName;
                }
                if (__lookupLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == _r.wLocationEName).Any()) {
                    if (!string.IsNullOrEmpty(__lookupLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == _r.wLocationEName).FirstOrDefault().wTitle))
                        _r.wLocationCName = __lookupLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == _r.wLocationEName).FirstOrDefault().wTitle;
                }
            }


            AtRptSalaryStatement_UE_MarkerDtl rptMarkerFinal = new AtRptSalaryStatement_UE_MarkerDtl();
            AtRptSalaryStatement_UE_MarkerDtl rptMarker = new AtRptSalaryStatement_UE_MarkerDtl();

            // Get lang list record
            __langList = __info.GetRptLang(__langCode, "AtRptSS_UE_MarkerDtl");
            List<GetRptLangResult> _MarkerDtlSubLangList = __info.GetRptLang(__langCode, "SalaryStatementMarkerDtl_Sub");

            try {
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = __rptYear, PromptUser = false });
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = __rptMonth, PromptUser = false });
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = __AgentCode_Display, PromptUser = false });
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = __rptAgentName, PromptUser = false });
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAccountType", Value = __rptAccountTypeName, PromptUser = false });
                rptMarker.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrintTime", Value = __rptPrintTime, PromptUser = false });

                rptMarker.SetParam(_markerDataLst, __langList, __langCode, _MarkerDtlSubLangList, (__year + __month));

            }
            catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex.Message, ex);
            }
            rptMarker.DataSource = _markerDataLst;

            rptMarker.Run(false);
            rptMarkerFinal.Document.Pages.AddRange(rptMarker.Document.Pages);
            if (export) {
                ExportPDF(rptMarkerFinal.Document);
            }
            else {
                return rptMarkerFinal.Document;
            }

            return new Document();
        }

        #region Private function

        private string GetRptTranslatedCode(string pLang, string pFieldName, string pDefaultValue, string pType = "GLOBAL") {
            string _rtn = string.Empty;
            _rtn = pDefaultValue;
            if (__langList.Count() > 0) {
                if (__langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).Any()) {
                    _rtn = __langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).FirstOrDefault().wValue;
                }
                else if (__langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").Any()) {
                    _rtn = __langList.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").FirstOrDefault().wValue;
                }
            }
            // prevent : char in the db, add in coding
            if (!string.IsNullOrEmpty(_rtn)) {
                _rtn = _rtn.TrimEnd(':', ' ', '：');
            }
            return _rtn;
        }

        private string GetAccountTypeLevelName(string pAccountType) {
            string _rtn = "";

            if (pAccountType == "1") {
                _rtn = "Sun";
            }
            else if (pAccountType == "2") {
                _rtn = "Gold";
            }
            else if (pAccountType == "3") {
                _rtn = "Elite";
            }
            else if (pAccountType == "4") {
                _rtn = "Premium";
            }
            else if (pAccountType == "5") {
                _rtn = "Ace";
            }
            else if (pAccountType == "6") {
                _rtn = "Legend";
            }
            else if (pAccountType == "7") {
                _rtn = "Supreme";
            }

            return _rtn;
        }

        public void UploadToDocument(long pAgentCodeIn, string pYearMth, byte[] pFile, string pType, ref int? __errorCode, ref string __errMsg) {
            Base.BaseInfo __baseInfo = new Base.BaseInfo();

            var _agentSalary = new DataContext.BaseContext.GetDocumentResult() {
                RowID = 0,
                wCageCodeIn = "1000000001",
                wCompNo = 10,
                wRefTable = "mAgent",
                wRefRID = pAgentCodeIn,
                wStatus = 'A',
                wType = pType,
                wUpdBy = 1000000000,
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wCategory = FileCategory.AGENT.ToString(),
                wDesc = pYearMth + "糧單",
                wDocExt = "pdf",
                wDocName = pYearMth
            };

            var docList = __baseInfo.SetDocument(new SetDocumentRt() {
                pDocumentModel = new List<DataContext.BaseContext.GetDocumentResult>() { _agentSalary },
                pByteFile = pFile,
                bMainCompNo = 10,
                bActionType = 'I'
            }, ref __errorCode, ref __errMsg);
        }

        #endregion

    }
}
