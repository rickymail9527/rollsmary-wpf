using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 存碼總數表   --ok
    /// 查詢-->存碼狀況查詢-->tab存碼細/總數表->總數表
    /// ExportAtRptChipStore2
    /// </summary>
    public class AtRptChipStore2Report : BaseActiveReport, IActiveReport {

        public AtRptChipStore2Report(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            string pAgentCode = "";
            string _pIsInternal = "N";// 已經無用
            string _pSubAgentChecked = "N";
            string _pHaveInterestAcctOnly = "N";
            string _pDayIssueInterest = "";
            string pLocation = "";
            string pLocationGrp = "";
            int pCustomerRid = 0;
            string pIsShowComp_F = "N";
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString()); //DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            // if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["_pDayIssueInterest"] is string) _pDayIssueInterest = __valCollect["_pDayIssueInterest"].ToString();
            if (__valCollect["pCompanies"] is string) pCompaniesStr = __valCollect["pCompanies"].ToString();
            if (__valCollect["pIsInternal"] is string) _pIsInternal = __valCollect["pIsInternal"].ToString();
            if (__valCollect["pSubAgentChecked"] is string) _pSubAgentChecked = __valCollect["pSubAgentChecked"].ToString();
            if (__valCollect["pHaveInterestAcctOnly"] is string) _pHaveInterestAcctOnly = __valCollect["pHaveInterestAcctOnly"].ToString();
            if (__valCollect["pCustomerRid"] is string) int.TryParse(__valCollect["pCustomerRid"].ToString(), out pCustomerRid);
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pIsShowComp_F"] is string) pIsShowComp_F = __valCollect["pIsShowComp_F"].ToString();
            pIsShowComp_F = pIsShowComp_F == "Y" ? "N" : "Y";

            var _info = new ReportInfo();
            AtRptChipTran3 rpt_cs2 = new AtRptChipTran3();
            List<GetRptChipTranSumResult> _TranDataLst2 = _info.GetRptChipTranSum(pCompNo, pCageCodeIn, pAgentCodeIn, pTDate, pSearchType, pLineGrp, _pDayIssueInterest, _pIsInternal, _pSubAgentChecked, _pHaveInterestAcctOnly, pCustomerRid, pLocation, pLocationGrp, Convert.ToChar(pIsShowComp_F)).ToList();
            foreach (GetRptChipTranSumResult _r in _TranDataLst2) {
                //_r.wType = _r.wType == "I" ? Lang.global_txtChipTranTypeI : Lang.txtChipTranTypeB;
                _r.wType = _r.wType == "I" ? Lang.global_txtChipTranTypeI :
                            (_r.wType == "B" ? Lang.txtChipTranTypeB :
                            (_r.wType == "M" ? Lang.txtMSOrder :
                            (_r.wType == "Y" ? Lang.txtCapitalTranTypeY :
                            (_r.wType == "S" ? Lang.txtHSCard : Lang.txtFMSCard))));
            }

            //rpt_cs2.SetParam(_TranDataLst2);
            if (_TranDataLst2.Count() > 0) {
                //foreach (var item in _TranDataLst2) {
                //    //item.wCashChip = item.wCashChip / 10000;
                //}
                rpt_cs2.SetParam(_TranDataLst2);
                rpt_cs2.DataSource = _TranDataLst2;

                if (pTDate != null)
                    rpt_cs2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.txtBefore, PromptUser = false });
                rpt_cs2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = DateTime.UtcNow.AddHours(8).Date.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rpt_cs2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                rpt_cs2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                rpt_cs2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSearchType", Value = pSearchType == "B" ? Lang.txtChipTranTypeB : Lang.global_txtChipTranTypeI, PromptUser = false });
                rpt_cs2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                rpt_cs2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                rpt_cs2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rpt_cs2.Run(false);

                return ExportPDF(rpt_cs2.Document);
            } else {
                return PrintNotRecord();
            }
        }
    }
}