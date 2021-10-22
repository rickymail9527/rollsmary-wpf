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
    /// 轉碼細報表    --ok
    /// 查詢-->轉碼查詢-->tab轉碼查詢->列印轉碼細數表
    /// </summary>
    public class AtRptRollingDetailsReport : BaseActiveReport, IActiveReport {

        public AtRptRollingDetailsReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            var _info = new ReportInfo();
            string pShowTour = "";
            string pChipType = "";
            string pCurrCode = "";
            string pChipCode = "";
            string pPlayType = "";
            string pCustType = "";
            string pAgentCodeIn_CompRelate = "";
            decimal? pAmtCanNull = null;
            bool pShowUsrId = true;
            string pIsShowInterCompanyInfo = "";
            string txtInterCompany = "";
            string pIncludeProgramRolling = "";
            string pIncludeInactiveAccount = "";
            string pWithHiddenPlay = "N";//OP#44927,保密玩

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pSelectedCompany = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();

            if (__valCollect["pAmt"] is string) {
                if (Decimal.TryParse(__valCollect["pAmt"].ToString(), out pAmt)) {
                    pAmtCanNull = pAmt;
                }
            }
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pShowTour"] is string) pShowTour = __valCollect["pShowTour"].ToString();
            if (__valCollect["pChipType"] is string) pChipType = __valCollect["pChipType"].ToString();

            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pChipCode"] is string) pChipCode = __valCollect["pChipCode"].ToString();
            if (__valCollect["pPlayType"] is string) pPlayType = __valCollect["pPlayType"].ToString();
            if (__valCollect["pCustType"] is string) pCustType = __valCollect["pCustType"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIsShowInterCompanyInfo"] is string) pIsShowInterCompanyInfo = __valCollect["pIsShowInterCompanyInfo"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();

            //2019-08-23 OP#32994,抬頭加入博彩中介人公司名稱及編號
            if (pIsShowInterCompanyInfo == "Y" && pSelectedCompany != "" && pSelectedCompany != "0") {
                var _lookupRp = _info.GetLookUpByTypeByActive("INTER_COMPANY", pSelectedCompany);
                if (_lookupRp.Count > 0) {
                    txtInterCompany = _lookupRp[0].wTitle;
                }
            }

            //langDict
            string _langType = "rRolling2";
            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, _langType);
            langDict = new Dictionary<string, string>();
            langDict["txtTitle"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeROLLING2RPT_Report, _langType);
            langDict["txtDate"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate);
            langDict["txtAgent"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgent", Lang.wAgent) + ":";
            langDict["txtChip"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChip", Lang.global_txtChip) + ":";
            langDict["txtCurrCode"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.global_txtCurrCode) + ":";
            langDict["txtCompany"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.txtCompany) + ":";
            langDict["txtTypeGrp"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTypeGrp", Lang.txtTypeGrp, _langType) + ":";
            langDict["txtChipType"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChipType", Lang.wRollShowType) + ":";
            langDict["txtBettingMethod"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBettingMethod", Lang.global_txtBettingMethod) + ":";
            langDict["txtPrintDate"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate) + ":";
            langDict["txtPrintLocation"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation) + ":";
            langDict["txtPage"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPage", Lang.wPrtPage) + ":";

            langDict["txtCardType"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCardType", Lang.wCardType, _langType);
            langDict["txtCashAmt"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCashAmt", Lang.wCashAmt);
            langDict["txtShowShareCredit"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowShareCredit", Lang.wCashRollS_10k);
            langDict["txtIOURoll"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOURoll", Lang.wIOUAmt);
            langDict["txtCIOURoll"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCIOURoll", Lang.wCIOUAmt);
            langDict["txtMIOURoll"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMIOURoll", Lang.wMthInterestAmt);
            langDict["txtTotal10k"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotal10k", Lang.wTotalAmt10k);
            langDict["txtUpdBy"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.wUpdBy);
            langDict["txtRemark"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.wRemark);
            langDict["txtGrandTotal"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrandTotal", Lang.wTotal) + ":";
            langDict["txtSubTotal_Agent"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSubTotal_Agent", Lang.txtSubTotal_Agent, _langType) + ":";
            langDict["txtSubTotal_Card"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSubTotal_Card", Lang.txtSubTotal_Card, _langType) + ":";
            langDict["txtSubTotal_Day"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSubTotal_Day", Lang.txtSubTotal_Day, _langType) + ":";
            langDict["txtMainCard"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMainCard", Lang.txtMainCard, _langType);
            langDict["txtAddCapital"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAddCapital", Lang.txtAddCapital, _langType);
            langDict["txtShowType"] = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChipType", Lang.wRollShowType, _langType);

            AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.txtAll, "rRolling1"));                             //全部
            AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rRolling1"));    //全選
            AddLangDict("txtNotAbroad", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNotAbroad", Lang.txtNotAbroad, "rRolling1"));           //非海外團
            AddLangDict("txtAbroad", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAbroad", Lang.txtAbroad, "rRolling1"));                   //海外團
            if (!string.IsNullOrEmpty(pWithHiddenPlay) && pWithHiddenPlay == "Y")
                AddLangDict("txtWithHiddenPlay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWithHiddenPlay", Lang.txtWithHiddenPlay));     //包含保密玩


            List<GetLookUpLangResult> _lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" ||
                                                                                                          q.wType == "TT_COMPANY_GRP"
                                                                                                           ).ToList();

            string _groupByCardCode = "N";
            if (__valCollect["pGroupByCardCode"] is string) _groupByCardCode = __valCollect["pGroupByCardCode"].ToString();

            //int[] _compNoAry3 = StringArrayToIntArray(pSelectedCompany.Split(','));

            try {
                //if (_wcf.GetMCompany().Where(q => _compNoAry3.Contains(q.wCompNo)).Any()) {
                //    pCompaniesStr = string.Join(",", _wcf.GetMCompany().Where(q => _compNoAry3.Contains(q.wCompNo)).Select(q => q.wCName).ToArray<string>());
                //}
                //pCompaniesStr = _info.GetRptFnCompaniesStr(String.Empty, pLocationGrp, pSelectedCompany, StatusType.ALL, pLangCode);
                pCompaniesStr = _info.GetRptFnCagesStrResult(String.Empty, pLocationGrp, pCageCodeIn, StatusType.ALL, pLangCode);

            } catch (Exception) {
            }
            List<GetRptRollRatioEnqResult> _rollRatioEnqList = _info.GetRptRollRatioEnq(pAgentCodeIn, pSelectedCompany, pCageCodeIn, pFDate, pTDate, pYearMth, "Y", pLineGrp, _groupByCardCode, pShowTour, pChipType, pChipCode, pCurrCode, pPlayType, pCustType, pAmtCanNull, pAgentCodeIn_CompRelate, pIncludeInactiveAccount, pIncludeProgramRolling, pWithHiddenPlay).ToList();//2015-05-05 暂时没看到界面上用到，所以pIncludeOthLineGrp直接传"Y"

            foreach (GetRptRollRatioEnqResult _r in _rollRatioEnqList) {
                _r.wSetType = (_r.wSetType == "KEY") ? Lang.txtAddCapital : "";
                _r.wCardCode = (_r.wCardCode == "") ? Lang.txtMainCard : _r.wCardCode;
                if (_rollRatioEnqList.Count() > 0) {
                    if (!__isMacauTime) {
                        if (_r.wDateRatio != null) {
                            _r.wDateRatio = ((DateTime)_r.wDateRatio).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_r.wDateRatio).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wDateRatio)) ? 1 : 0);
                        }
                    }
                }
            }
            string pShowTourDesc = "";
            switch (pShowTour) {
                case "":
                    pShowTourDesc = langDict["txtAll"]; // Lang.global_txtAll;
                    break;

                case "N":
                    pShowTourDesc = langDict["txtNotAbroad"]; // Lang.txtNotAbroad;
                    break;

                case "T":
                    pShowTourDesc = langDict["txtAbroad"]; // Lang.txtAbroad;
                    break;
            }

            if (_rollRatioEnqList.Count() > 0) {
                string _selectDateRange = "";
                if (pLangCode != "zh-TW")
                    if (pFDate == null && (pTDate == null || (pTDate.Value.ToString("yyyy") == "1900")))
                        _selectDateRange = langDict["txtAll"];
                    else
                        _selectDateRange = pFDate == null ? "--" : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " To " + pTDate == null ? "--" : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                else
                    _selectDateRange = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));

                AtRptRolling2 rptRolling2 = new AtRptRolling2();
                rptRolling2.SetParam(_rollRatioEnqList, langDict, pShowUsrId);
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgent", Value = _rollRatioEnqList.Select(s => s.wAgentCode_Display).FirstOrDefault() + "(" + _rollRatioEnqList.Select(s => s.wCName).FirstOrDefault() + ")", PromptUser = false });
                //rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pChipCode", Value = pChipType });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = _selectDateRange, PromptUser = false });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = (_lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").FirstOrDefault().wTitle ?? __compGroupName), PromptUser = false });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pInterCompany", Value = txtInterCompany, PromptUser = false });

                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = (_lookupLangList.Where(q => q.wType == "TT_COMPANY" && q.wCode == pCompMainNo.ToString()).FirstOrDefault().wTitle ?? __compMainShortName), PromptUser = false });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowTourDesc", Value = pShowTourDesc, PromptUser = false });

                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pChipCode", Value = string.IsNullOrEmpty(pChipCode) ? langDict["txtAll"] : pChipCode, PromptUser = false });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPlayType", Value = string.IsNullOrEmpty(pPlayType) ? langDict["txtAll"] : pPlayType, PromptUser = false });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCustType", Value = string.IsNullOrEmpty(pCustType) ? langDict["txtAll"] : pCustType, PromptUser = false });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = string.IsNullOrEmpty(pCurrCode) ? langDict["txtAll"] : pCurrCode, PromptUser = false });
                rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pChipType", Value = string.IsNullOrEmpty(pChipType) ? langDict["txtAll"] : pChipType, PromptUser = false });
                if (!string.IsNullOrEmpty(pWithHiddenPlay) && pWithHiddenPlay == "Y")
                    rptRolling2.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pWithHiddenPlay", Value = string.IsNullOrEmpty(pWithHiddenPlay) ? "N" : pWithHiddenPlay, PromptUser = false });


                List<GetRptRollRatioEnqResult> _list3 = _rollRatioEnqList.ToList();
                rptRolling2.DataSource = _list3;

                rptRolling2.Run(false);

                return ExportPDF(rptRolling2.Document);
            } else {
                if (pKioskType == "Y")
                    return PrintKioskNotRecord();
                else
                    return PrintNotRecord();
            }
        }
    }
}
