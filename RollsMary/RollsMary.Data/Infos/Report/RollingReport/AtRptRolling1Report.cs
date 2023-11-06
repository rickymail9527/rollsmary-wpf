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
    /// 27. 轉碼報表 (rpt link)
    /// Export27AtRptRolling1
    /// </summary>
    public class AtRptRolling1Report : BaseActiveReport, IActiveReport {

        public AtRptRolling1Report(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            bool export = true;

            Dictionary<string, string> lookUplangDict;
            string pLocation = "";
            string pLocationName = "";
            string pShowTour = "";
            string pRtnCur = "";
            string pChipType = "";
            string pPlayType = "";

            string pChipCode = "";
            string pCurrCode = "";
            string pCustType = "";

            string pIsCompAcc = "";
            string pIsSCMTelB = "";

            string pIsSpecialCashAcc = "";
            string pIsSpecialMAcc = "";

            string pIsSpecAppMAcc = "";
            string pIsEasyBet = "";

            string pIsFromAPI = "N";

            string pIsIncludeSecLine = "";

            int pAgentLevel = 0;
            string pShowLineGrp = "";
            string pIncludeOthLineGrp = "";
            string pIsExcludePropsChipAcctRolling = "";
            string pIsShowInterCompanyInfo = "";
            string txtInterCompany = "";
            string pIncludeProgramRolling = "";
            string pIncludeInactiveAccount = "";
            string pWithHiddenPlay = "N";//OP#44927,保密玩

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAmt"] is string) decimal.TryParse(__valCollect["pAmt"].ToString(), out pAmt);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentLevel"] is string) int.TryParse(__valCollect["pAgentLevel"].ToString(), out pAgentLevel);
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            //if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            //if (__valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = __valCollect["pAgentSubLevelCName"].ToString();
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pShowTour"] is string) pShowTour = __valCollect["pShowTour"].ToString();
            if (__valCollect["pRtnCur"] is string) pRtnCur = __valCollect["pRtnCur"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pChipType"] is string) pChipType = __valCollect["pChipType"].ToString();
            if (__valCollect["pPlayType"] is string) pPlayType = __valCollect["pPlayType"].ToString();

            if (__valCollect["pChipCode"] is string) pChipCode = __valCollect["pChipCode"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pCustType"] is string) pCustType = __valCollect["pCustType"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pIsFromAPI"] is string) pIsFromAPI = __valCollect["pIsFromAPI"].ToString();

            if (__valCollect["pIsCompAcc"] is string) pIsCompAcc = __valCollect["pIsCompAcc"].ToString();
            if (__valCollect["pIsSCMTelB"] is string) pIsSCMTelB = __valCollect["pIsSCMTelB"].ToString();

            if (__valCollect["pIsSpecialCashAcc"] is string) pIsSpecialCashAcc = __valCollect["pIsSpecialCashAcc"].ToString();
            if (__valCollect["pIsSpecialMAcc"] is string) pIsSpecialMAcc = __valCollect["pIsSpecialMAcc"].ToString();

            if (__valCollect["pIsSpecAppMAcc"] is string) pIsSpecAppMAcc = __valCollect["pIsSpecAppMAcc"].ToString();
            if (__valCollect["pIsEasyBet"] is string) pIsEasyBet = __valCollect["pIsEasyBet"].ToString();
            if (__valCollect["pIsIncludeSecLine"] is string) pIsIncludeSecLine = __valCollect["pIsIncludeSecLine"].ToString();
            if (__valCollect["pIsShowInterCompanyInfo"] is string) pIsShowInterCompanyInfo = __valCollect["pIsShowInterCompanyInfo"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();

            if (string.IsNullOrEmpty(pLocation)) {
                pLocation = "macau";
            }

            pRtnCur = pRtnCur == "Y" ? "HKD" : "";

            string _groupByCardCode = ConstantString.CHECKBOXVALUE_N;
            if (__valCollect["pGroupByCardCode"] is string) _groupByCardCode = __valCollect["pGroupByCardCode"].ToString();

            string _groupByMType = ConstantString.CHECKBOXVALUE_N;
            if (__valCollect["pGroupByMType"] is string) _groupByMType = __valCollect["pGroupByMType"].ToString();

            if (__valCollect["pIsExcludePropsChipAcctRolling"] is string) pIsExcludePropsChipAcctRolling = __valCollect["pIsExcludePropsChipAcctRolling"].ToString();

            //string _template4Path = __currDirectory + "ExcelTemplate\\AtRptRolling1Temp.xlsx";
            ReportInfo _info = new ReportInfo();

            //AddLookUpLangDict
            //List<GetLookUpLangResult> _lookUpLangLst = _info.GetLookUpLang("", "", pLangCode);
            //lookUplangDict = new Dictionary<string, string>();
            //foreach (GetLookUpLangResult _rec in _lookUpLangLst.Where(q => q.wType == "TT_COMPANY")) {
            //    AddLookUpLangDict("TT_COMPANY_" + _rec.wCode, _rec.wTitle);
            //}
            //foreach (GetLookUpLangResult _rec in _lookUpLangLst.Where(q => q.wType == "TT_LINEGRP")) {
            //    AddLookUpLangDict("TT_LINEGRP" + _rec.wCode, _rec.wTitle);
            //}
            //AddLookUpLangDict("TT_LOCATION", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "TT_LOCATION", pLocation, pLangCode, pLocation));

            //2019-08-23 OP#32994,抬頭加入博彩中介人公司名稱及編號
            if (pIsShowInterCompanyInfo == "Y" && pCompanies != "" && pCompanies.Split(',').Length == 1) {
                var _lookupRp = _info.GetLookUpByTypeByActive("INTER_COMPANY", pCompanies);
                if (_lookupRp.Count > 0) {
                    txtInterCompany = _lookupRp[0].wTitle;
                }
            }

            langDict = new Dictionary<string, string>();
            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rRolling1");
            AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeROLLING1RPT_Report, "rRolling1"));        //轉碼總數表          
            AddLangDict("txtShowOne", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowOne", Lang.global_txtStanda, "rRolling1"));          //單一
            AddLangDict("txtUnderAgentNameShow", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnderAgentNameShow", Lang.global_txtNameShow, "rRolling1"));//包括下線(顯示下線名)
            AddLangDict("txtUnderAgentNameHidden", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnderAgentNameHidden", Lang.global_txtNameHidden, "rRolling1"));//包括下線(不顯示下線名)
            AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea, "rRolling1"));                 //地區
            AddLangDict("txtChip", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChip", Lang.global_txtChip, "rRolling1"));                  //籌碼
            AddLangDict("txtLevel", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLevel", Lang.global_txtLevel, "rRolling1"));               //層
            AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.mAgent, "rRolling1"));                    //戶口
            AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.txtCompany, "rRolling1"));                //公司
            AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.wCurrCode, "rRolling1"));               //貨幣
            AddLangDict("txtBettingMethod", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBettingMethod", Lang.global_txtBettingMethod, "rRolling1"));//投注方法
            AddLangDict("txtNonDoubleIdentity", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNonDoubleIdentity", Lang.txtNonDoubleIdentity, "rRolling1"));//雙重身份
            AddLangDict("txtChipType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChipType", Lang.wRollShowType, "rRolling1"));           //數類
            AddLangDict("txtLineGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLineGrp", Lang.global_txtLineGrp, "rRolling1"));         //組別
            AddLangDict("txtTypeGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTypeGrp", Lang.txtTypeGrp, "rRolling1"));                //類別(團)
            AddLangDict("txtRollOver", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollOver", Lang.txtRollingMoney, "rRolling1"));         //轉碼超過(萬)
            AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate, "rRolling1"));          //列印日期
            AddLangDict("txtYearMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtYearMth", Lang.wYearMth, "rRolling1"));                  //週期 
            AddLangDict("txtMIOURoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMIOURoll", Lang.wMthInterestAmt, "rRolling1"));          //月息(萬)
            AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.global_txtAll, "rRolling1"));                             //所有
            AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rRolling1"));    //全選
            AddLangDict("txtNotAbroad", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNotAbroad", Lang.txtNotAbroad, "rRolling1"));           //非海外團
            AddLangDict("txtAbroad", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAbroad", Lang.txtAbroad, "rRolling1"));                   //海外團
            AddLangDict("txtCompAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompAll", Lang.typeCompAll, "rRolling1"));                //集團
            AddLangDict("txtSuffix10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSuffix10K", string.Concat("(", Lang.global_txt10k, ")"), "rRolling1"));
            AddLangDict("txtAccountNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccountNo", Lang.mAgentCode, "rRolling1"));
            AddLangDict("txtCardNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCardNo", Lang.wCardNo, "rRolling1"));
            AddLangDict("txtMCash", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMCash", Lang.global_txtRollTypeCodeCashChip, "rRolling1"));
            AddLangDict("txtForeignCashRolling", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtForeignCashRolling", Lang.global_txtRollTypeCodeCashChip, "rRolling1"));
            AddLangDict("txtCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCName", Lang.txtChinsesName, "rRolling1"));
            AddLangDict("txtCashAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCashAmt", Lang.wCashAmt, "rRolling1"));
            AddLangDict("txtShowShareCredit", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowShareCredit", Lang.txtShowShareCredit, "rRolling1"));
            AddLangDict("txtIOURoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOURoll", Lang.wIOUAmt, "rRolling1"));                    //IOU(萬)
            AddLangDict("txtCIOURoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCIOURoll", Lang.wCIOUAmt, "rRolling1"));                 //公司IOU(萬)
            AddLangDict("totalRolling", _info.GetRptTranslatedCode(_langLst, pLangCode, "totalRolling", Lang.wTotRollAmt_10k, "rRolling1"));        //總轉碼(萬)
            AddLangDict("txtTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotal", Lang.txtTotal));                                    //總計
            AddLangDict("txtMacau", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMacau", Lang.txtMacau));
            AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", Lang.global_txtTypeCode));                            //類型
            AddLangDict("txtInterCompany", txtInterCompany);                                                                                        //博彩中介人公司名稱及編號
            if (!string.IsNullOrEmpty(pWithHiddenPlay) && pWithHiddenPlay == "Y")
                AddLangDict("txtWithHiddenPlay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWithHiddenPlay", Lang.txtWithHiddenPlay));     //包含保密玩
            List<GetLookUpLangResult> _lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" ||
                                                                                                q.wType == "TT_COMPANY_GRP").ToList();
            //if (pCompanies == "")
            //    pCompaniesStr = langDict["txtAll"];
            //else {
            //    var _rt = new RequestModels.Report.GetCompNameList_ByCompNoListRt();
            //    _rt.pCompNo = pCompanies;
            //    _rt.pLang = pLangCode;
            //    string _companiesStr = _info.GetCompNameList_ByCompNoList(_rt).FirstOrDefault().CompName;
            //    if (_companiesStr != null) {
            //        pCompaniesStr = _companiesStr;
            //    }
            //}

            string[] companyList = _info.GetArrayCage(pLocation, String.Empty, pCages, StatusType.ALL, pLangCode);

            if (pCages == "")
                pCompaniesStr = langDict["txtAll"];
            else {
                var _rt = new RequestModels.Report.GetCageNameList_ByCageNoListRt();
                _rt.pCageCodeIn = pCages;
                _rt.pLang = pLangCode;
                string _companiesStr = _info.GetCageNameList_ByCageNoList(_rt).FirstOrDefault().CageName;
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                }
            }

            //if (pLangCode == "en-US") {
            //    if (pShowLineGrp == "")   // Select All
            //        pLocationName = langDict["txtSelectAll"];
            //    else
            //        pLocationName = _info.GetRptLookUpList(pShowLineGrp, "COUNTRY", pLocation, "Y").FirstOrDefault().wDescr ?? pLocationName;
            //}

            //pLocationName = lookUplangDict["TT_LOCATION"];

            //if (companyList.Length > 0)
            //    pCompaniesStr = string.Join(",", companyList);

            //2018-10-19 補全參數，跟匯出ExRptRolling1
            List<GetRptRollingSumResult> _allLst = _info.GetRollingSum(pAgentLevel, pAgentCodeIn, pShowLineGrp, pShowSubLevel, pCompanies, pCages, pFDate, pTDate, pYearMth,
                                                                       (pAmt * 10000), pIncludeOthLineGrp, pLineGrp, _groupByCardCode, _groupByMType, pShowTour, pRtnCur, pLocationGrp, pChipType,
                                                                       pChipCode, pCurrCode, pPlayType, pCustType, pIsCompAcc, pIsSCMTelB, "", pIsSpecialCashAcc, pIsSpecialMAcc, pIsSpecAppMAcc,
                                                                       pIsEasyBet, pLangCode, pIsIncludeSecLine, pIncludeInactiveAccount, pIsExcludePropsChipAcctRolling, pIncludeProgramRolling, pWithHiddenPlay).ToList();
            //List<GetRptRollingSumResult> _allLst = _info.GetRollingSum(pAgentLevel, pAgentCodeIn, pShowLineGrp, pShowSubLevel, pCompanies, pCages, pFDate, pTDate, pYearMth,
            //                                                           (pAmt * 10000), pIncludeOthLineGrp, pLineGrp, _groupByCardCode, _groupByMType, pShowTour, pRtnCur, pLocationGrp, pChipType,
            //                                                           pChipCode, pCurrCode, pPlayType, pCustType, pIsCompAcc, pIsSCMTelB, pLangCode).ToList();
            //List<GetRptRollingSumResult> _allLst = _info.GetRollingSum(0, pAgentCodeIn, "", pShowSubLevel, pCompanies, pFDate, pTDate, pYearMth,
            //                                                       (pAmt * 10000), "Y", pLineGrp, _groupByCardCode, _groupByMType,"","","mac01","","","","","","N","N",pLangCode).ToList();
            Dictionary<string, List<GetRptRollingSumResult>> _dict = new Dictionary<string, List<GetRptRollingSumResult>>();
            //Sort By Company
            if (_allLst.Count() > 0) {
                foreach (GetRptRollingSumResult _rec in _allLst) {
                    if (_dict.ContainsKey(_rec.wCurrCode)) {
                        _dict[_rec.wCurrCode].Add(_rec);
                    } else {
                        _dict.Add(_rec.wCurrCode, new List<GetRptRollingSumResult>() { _rec });
                    }
                }
            }

            //switch (pAgentSubLevelCName) {
            //    case "全選":
            //        pAgentSubLevelCName = langDict["txtSelectAll"];
            //        break;
            //}

            //_ws.Cells["B2"].Value = pLineGrp;
            //N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
            string pShowSubLevelCName = "";
            switch (pShowSubLevel) {
                case "N":
                    pShowSubLevelCName = langDict["txtShowOne"];
                    break;

                case "Y":
                    pShowSubLevelCName = langDict["txtUnderAgentNameShow"];
                    break;

                case "G":
                    pShowSubLevelCName = langDict["txtUnderAgentNameHidden"];
                    break;
            }

            string pShowTourDesc = "";
            switch (pShowTour) {
                case "":
                    pShowTourDesc = langDict["txtAll"];     // Lang.txtAll;
                    break;

                case "N":
                    pShowTourDesc = langDict["txtNotAbroad"]; // Lang.txtNotAbroad;
                    break;

                case "T":
                    pShowTourDesc = langDict["txtAbroad"];   //Lang.txtAbroad;
                    break;
            }

            //轉碼總數表
            if (_allLst.Any()) {

                var _Currlst = from q in _allLst
                               group q.wCurrCode
                               by new { q.wCurrCode };

                AtRptRollingSum rptRolling1Final = new AtRptRollingSum();
                foreach (var _Curr in _Currlst) {
                    string _currCode = _Curr.Key.wCurrCode;
                    List<GetRptRollingSumResult> _list = _allLst.Where(x => x.wCurrCode.Equals(_currCode)).ToList();
                    AtRptRollingSum rptRolling1 = new AtRptRollingSum();
                    try {
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtLocation", Value = langDict["txtLocation"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtChip", Value = langDict["txtChip"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtLevel", Value = langDict["txtLevel"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtAgentCode", Value = langDict["txtAccount"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtCompany", Value = langDict["txtCompany"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtCurrCode", Value = langDict["txtCurrCode"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtPlayType", Value = langDict["txtBettingMethod"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtYearMth", Value = langDict["txtYearMth"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtCustType", Value = langDict["txtNonDoubleIdentity"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtChipType", Value = langDict["txtChipType"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtLineGrp", Value = langDict["txtLineGrp"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtTypeGrp", Value = langDict["txtTypeGrp"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtRollOver", Value = langDict["txtRollOver"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtPrintDate", Value = langDict["txtPrintDate"] + ":", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtInterCompany", Value = langDict["txtInterCompany"], PromptUser = false });

                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pCompGroupName", Value = (_lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").FirstOrDefault().wTitle ?? __compGroupName) + " " + langDict["txtTitle"], PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pLocation", Value = langDict["txtMacau"], PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pChip", Value = string.IsNullOrEmpty(pChipCode) ? langDict["txtAll"] : pChipCode, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pLevel", Value = pShowSubLevelCName, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pAgentCode", Value = (!string.IsNullOrEmpty(pAgentCodeIn)) ? string.Concat(_list.FirstOrDefault().wAgentCName, "(", _list.FirstOrDefault().wAgentCode_Display, ")") : string.Empty, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pCurrCode", Value = _info.GetLookUpLang("TT_CURRENCY", _Curr.Key.wCurrCode, pLangCode).FirstOrDefault().wTitle, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pPlayType", Value = string.IsNullOrEmpty(pPlayType) ? langDict["txtAll"] : pPlayType, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pYearMth", Value = pYearMth, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pCustType", Value = string.IsNullOrEmpty(pCustType) ? langDict["txtAll"] : pCustType, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pChipType", Value = pChipType, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pLineGrp", Value = string.IsNullOrEmpty(pLineGrp) ? langDict["txtAll"] : pLineGrp, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pTypeGrp", Value = pShowTourDesc, PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pRollOver", Value = pAmt.Equals(0) ? string.Empty : pAmt.ToString(), PromptUser = false });
                        if (!string.IsNullOrEmpty(pWithHiddenPlay) && pWithHiddenPlay == "Y")
                            rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pWithHiddenPlay", Value = string.IsNullOrEmpty(pWithHiddenPlay) ? "N" : pWithHiddenPlay.ToString(), PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter {
                            Key = "pPrintDate",
                            Value = string.Concat(__localDateTimeNow.ToString(ConstantString.STR_DATETIME),
                            "(", _info.GetLookUpLang("TT_COMPANY", pCompMainNo.ToString(), pLangCode).FirstOrDefault().wTitle, ")"),
                            PromptUser = false
                        });

                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wCompany", Value = langDict["txtCompany"], PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wAccountNo", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wCardNo", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wMCash", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wCardNo", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wForeignCashRolling", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wNonDoubleIdentity", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wBettingMethod", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wChipType", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wCName", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wCashAmt", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wShowShareCredit", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wIOURoll", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wCIOURoll", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wMIOURoll", Value = "", PromptUser = false });
                        rptRolling1.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "wtotalRolling", Value = "", PromptUser = false });
                    } catch (Exception ex) {
                        AcsUtils.WriteEvtLog(ex.Message, ex);
                    }
                    rptRolling1.SetParam(_list, langDict, pLangCode);
                    //rptRolling1.DataSource = _list.GroupBy(x => new { x.RecType, x.wCompName_LANG, x.wCompName, x.wAgentCode_Display })     //.Where(x=>x.RecType.Equals("D"))
                    rptRolling1.DataSource = _list.GroupBy(x => new { x.RecType, x.wCageCName_TT, x.wCageCName, x.wAgentCode_Display })     //.Where(x=>x.RecType.Equals("D"))
                        .Select(x => new {
                            //wCompName_LANG = x.First().wCompName_LANG,
                            wCompName_LANG = x.First().wCageCName_TT,
                            wAgentCode_Display = x.First().wAgentCode_Display,
                            wAgentType = x.First().wAgentType,
                            wAgentCName = x.First().wAgentCName,
                            wCashRollC = x.Sum(y => y.wCashRollC / 10000),
                            wCashRollS = x.Sum(y => y.wCashRollS / 10000),
                            wIOURoll = x.Sum(y => y.wIOURoll / 10000),
                            wCIOURoll = x.Sum(y => y.wCIOURoll / 10000),
                            wMIOURoll = x.Sum(y => y.wMIOURoll / 10000),
                            wTotRollAmt = x.Sum(y => y.wTotRollAmt / 10000),
                        }).ToList();
                    rptRolling1.Run(false);
                    rptRolling1Final.Document.Pages.AddRange(rptRolling1.Document.Pages);
                }


                return ExportPDF(rptRolling1Final.Document);
            } else {
                if (export) {
                    if (pKioskType == "Y")
                        return PrintKioskNotRecord();
                    else
                        PrintNotRecord();
                }
            }

            return EmptyPDFDocument;


            /*
            private void ExportPDF(ExcelFile __excel) {
                /// <summary>
                /// 未實現
                /// </summary>
                throw new NotImplementedException();
            }

            private void PrintKioskNotRecord() {
                /// <summary>
                /// 未實現
                /// </summary>
                throw new NotImplementedException();
            }
            */
        }
    }
}
