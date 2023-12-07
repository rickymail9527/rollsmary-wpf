using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using System.Xml.Linq;

namespace RollsMary.Data.Infos.Report.Rolling {

    /// <summary>
    /// 27. 轉碼報表 (rpt link)
    /// Export27AtRptRolling1
    /// </summary>
    public class ExRptRolling1 : BaseExcelReport, IExcelReport {

        public ExRptRolling1(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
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
            string pSheetBySettleCurrency = "N";  //OP#25229,以結算貨幣分sheet顯示
            string pIncludeInactiveAccount = "Y";
            string pIsExcludePropsChipAcctRolling = "";
            string pIncludeProgramRolling = "N";
            string pWithHiddenPlay = "N";//OP#44927,保密玩
            string pIncludeStore = "N";//OP#604,包含內部卡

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
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = __valCollect["pAgentSubLevelCName"].ToString();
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
            if (__valCollect["pSheetBySettleCurrency"] is string) pSheetBySettleCurrency = __valCollect["pSheetBySettleCurrency"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();
            if (__valCollect["pIncludeStore"] is string) pIncludeStore = __valCollect["pIncludeStore"].ToString();

            if (pLocation == null) {
                pLocation = "";
            }

            pRtnCur = pRtnCur == "Y" ? "HKD" : "";

            string _groupByCardCode = ConstantString.CHECKBOXVALUE_N;
            if (__valCollect["pGroupByCardCode"] is string) _groupByCardCode = __valCollect["pGroupByCardCode"].ToString();

            string _groupByMType = ConstantString.CHECKBOXVALUE_N;
            if (__valCollect["pGroupByMType"] is string) _groupByMType = __valCollect["pGroupByMType"].ToString();

            if (__valCollect["pIsExcludePropsChipAcctRolling"] is string) pIsExcludePropsChipAcctRolling = __valCollect["pIsExcludePropsChipAcctRolling"].ToString();

            string _template4Path = __currDirectory + "ExcelTemplate\\AtRptRolling1Temp.xlsx";
            ReportInfo _info = new ReportInfo();
            bool IsTelB = false;
            IsTelB = _info.GetRptSysTable("ON_TELB", "SYS").Where(w => w.wCompNo == 0).FirstOrDefault().wValue == "Y";

            //AddLookUpLangDict
            List<GetLookUpLangResult> _lookUpLangLst = _info.GetLookUpLang("", "", pLangCode);
            lookUplangDict = new Dictionary<string, string>();
            foreach (GetLookUpLangResult _rec in _lookUpLangLst.Where(q => q.wType == "TT_COMPANY")) {
                AddLookUpLangDict("TT_COMPANY_" + _rec.wCode, _rec.wTitle);
            }
            foreach (GetLookUpLangResult _rec in _lookUpLangLst.Where(q => q.wType == "TT_LINEGRP")) {
                AddLookUpLangDict("TT_LINEGRP" + _rec.wCode, _rec.wTitle);
            }
            AddLookUpLangDict("TT_LOCATION", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "TT_LOCATION", pLocation, pLangCode, pLocation));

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
            AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", Lang.mAgent, "rRolling1"));                       //類型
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
            AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.txtAll, "rRolling1"));                             //全部
            AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rRolling1"));    //全選
            AddLangDict("txtNotAbroad", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNotAbroad", Lang.txtNotAbroad, "rRolling1"));           //非海外團
            AddLangDict("txtAbroad", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAbroad", Lang.txtAbroad, "rRolling1"));                   //海外團
            AddLangDict("txtCompAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompAll", Lang.typeCompAll, "rRolling1"));                //集團
            if (!string.IsNullOrEmpty(pWithHiddenPlay) && pWithHiddenPlay == "Y")
                AddLangDict("txtWithHiddenPlay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWithHiddenPlay", Lang.txtWithHiddenPlay, "WithHiddenPlay")); //包含保密玩
            AddLangDict("txtIncludeStore", _info.GetRptTranslatedCode(_langLst, pIncludeStore, "txtIncludeStore", Lang.txtIncludeStore, "IncludeStore")); // 包含內部卡

            try {
                CellRange _cr;
                // string[] companyList = _info.GetArrayCompanys(pLocation, String.Empty, pCompanies, StatusType.ALL, pLangCode);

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

                //if (pLangCode == "en-US" ) {
                //    if (pShowLineGrp == "")   // Select All
                //        pLocationName = langDict["txtSelectAll"];
                //    else
                //        pLocationName = _info.GetRptLookUpList(pShowLineGrp, "COUNTRY", pLocation, "Y").FirstOrDefault().wDescr ?? pLocationName;
                //}

                pLocationName = lookUplangDict["TT_LOCATION"];

                // if (companyList.Length > 0)
                //     pCompaniesStr = string.Join(",", companyList);
                
                List<GetRptRollingSumResult> _allLst = _info.GetRollingSum(pAgentLevel, pAgentCodeIn, pShowLineGrp, pShowSubLevel, pCompanies, pCages, pFDate, pTDate, pYearMth,
                                                                       (pAmt * 10000), pIncludeOthLineGrp, pLineGrp, _groupByCardCode, _groupByMType, pShowTour, pRtnCur, pLocationGrp, pChipType,
                                                                       pChipCode, pCurrCode, pPlayType, pCustType, pIsCompAcc, pIsSCMTelB, "", pIsSpecialCashAcc, pIsSpecialMAcc, pIsSpecAppMAcc,
                                                                       pIsEasyBet, pLangCode, pIsIncludeSecLine, pIncludeInactiveAccount,
                                                                       pIsExcludePropsChipAcctRolling, pIncludeProgramRolling, pWithHiddenPlay, pIncludeStore).ToList();
                Dictionary<string, List<GetRptRollingSumResult>> _dict = new Dictionary<string, List<GetRptRollingSumResult>>();
                //Dictionary<string, List<GetRptRollingSumResult>> _dictSettle = new Dictionary<string, List<GetRptRollingSumResult>>();
                //Sort By Company
                string _settleCurrCodeStr = "";
                if (_allLst.Count() > 0) {
                    foreach (GetRptRollingSumResult _rec in _allLst.OrderBy(o => o.wCurrCode).ThenBy(o => o.wCompNo).ThenBy(o => o.wSort1).ThenBy(o => o.wSort2).ThenBy(o => o.wSort3)) {
                        if (_dict.ContainsKey(_rec.wCurrCode)) {
                            _dict[_rec.wCurrCode].Add(_rec);
                        } else {
                            _dict.Add(_rec.wCurrCode, new List<GetRptRollingSumResult>() { _rec });
                        }

                        if (pSheetBySettleCurrency == "Y") {
                            _settleCurrCodeStr = _rec.wCurrCode + "-" + _rec.wSettleCurrCode;
                            if (_dict.ContainsKey(_settleCurrCodeStr)) {
                                _dict[_settleCurrCodeStr].Add(_rec);
                            } else {
                                _dict.Add(_settleCurrCodeStr, new List<GetRptRollingSumResult>() { _rec });
                            }
                        }
                    }
                }

                __excel.LoadXlsx(_template4Path, XlsxOptions.None);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _tempWS.Cells["A3"].Value = langDict["txtChip"] + ":";
                _tempWS.Cells["A4"].Value = langDict["txtBettingMethod"] + ":";
                _tempWS.Cells["A5"].Value = langDict["txtLevel"] + ":";
                _tempWS.Cells["A6"].Value = langDict["txtAccount"] + ":";
                _tempWS.Cells["A7"].Value = langDict["txtCompany"] + ":";
                _tempWS.Cells["A8"].Value = langDict["txtCompany"] + ":";
                _tempWS.Cells["E2"].Value = langDict["txtCurrCode"] + ":";
                _tempWS.Cells["E3"].Value = langDict["txtBettingMethod"] + ":";
                _tempWS.Cells["H3"].Value = langDict["txtNonDoubleIdentity"] + ":";

                /* the problem of version
                _tempWS.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _tempWS.Cells["A3"].Value = langDict["txtChip"] + ":";
                _tempWS.Cells["A4"].Value = langDict["txtLevel"] + ":";
                _tempWS.Cells["A5"].Value = langDict["txtAccount"] + ":";
                _tempWS.Cells["A6"].Value = langDict["txtCompany"] + ":";
                _tempWS.Cells["D2"].Value = langDict["txtCurrCode"] + ":";
                _tempWS.Cells["D3"].Value = langDict["txtBettingMethod"] + ":";
                _tempWS.Cells["G3"].Value = langDict["txtNonDoubleIdentity"] + ":";
                _tempWS.Cells["L3"].Value = langDict["txtChipType"] + ":";
                _tempWS.Cells["L4"].Value = langDict["txtLineGrp"] + ":";
                _tempWS.Cells["L5"].Value = langDict["txtTypeGrp"] + ":";
                _tempWS.Cells["L6"].Value = langDict["txtRollOver"] + ":";
                _tempWS.Cells["L7"].Value = langDict["txtPrintDate"] + ":";
                 */
                //_tempWS.Cells["L3"].Value = langDict["txtNonDoubleIdentity"] + ":";
                _tempWS.Cells["M3"].Value = langDict["txtChipType"] + ":";
                _tempWS.Cells["M4"].Value = langDict["txtLineGrp"] + ":";
                _tempWS.Cells["M5"].Value = langDict["txtTypeGrp"] + ":";
                _tempWS.Cells["M6"].Value = langDict["txtRollOver"] + ":";
                _tempWS.Cells["M2"].Value = langDict["txtPrintDate"] + ":";
                //if (!string.IsNullOrEmpty(pWithHiddenPlay) && pWithHiddenPlay == "Y") {
                //    _tempWS.Cells.GetSubrange("G2", "H2").Merged = true;
                //    _tempWS.Cells["G2"].Value = langDict["txtWithHiddenPlay"] + ":";//OP#44927,保密玩
                //}


                switch (pAgentSubLevelCName) {
                    case "全選":
                        pAgentSubLevelCName = langDict["txtSelectAll"];
                        break;
                }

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
                //_tempWS.Cells["A1"].Value = (pLangCode =="en-US" ? __compGroupEName: __compGroupName ) +" "+ langDict["txtTitle"];
                _tempWS.Cells["A1"].Value = lookUplangDict["TT_LINEGRP" + __compLineGrp.ToString()] + " " + langDict["txtTitle"];

                _tempWS.Cells["F2"].Value = pCurrCode;//__wcf.GetCurrCode(pLocation); //這裡用英文，現在的報表都是用英文的
                _tempWS.Cells["B2"].Value = lookUplangDict["TT_LOCATION"];  //pLocationName;

                //2019-07-19 SCM時不顯示類別
                if (__IsTelB) {
                    _tempWS.Cells["M5"].Value = "";
                    _tempWS.Cells["N5"].Value = "";
                } else {
                    _tempWS.Cells["N5"].Value = pShowTourDesc;
                }

                if (pKioskType == "N")
                    _tempWS.Cells["B4"].Value = pAgentSubLevelCName + '/' + pShowSubLevelCName;
                else
                    _tempWS.Cells["B4"].Value = pShowSubLevelCName;

                if (!String.IsNullOrEmpty(pAgentCName) && !String.IsNullOrEmpty(pAgentCode))
                    _tempWS.Cells["B5"].Value = String.Format("{0}({1})", pAgentCName, pAgentCode);

                if (pFDate == null || pTDate == null) {
                    _tempWS.Cells["E4"].Value = langDict["txtYearMth"] + "：";
                    _tempWS.Cells["F4"].Value = pYearMth != "" ? pYearMth.Substring(0, 4) + "-" + pYearMth.Substring(4, 2) : "";
                } else {
                    _tempWS.Cells["E4"].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtYearMth", Lang.wDate) + ":";
                    _tempWS.Cells["F4"].Value = pFDate.Value.ToString(ConstantString.STR_DATE) + " " + _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.global_txtTo) + " " + pTDate.Value.ToString(ConstantString.STR_DATE);
                }

                _tempWS.Cells["A6"].Value = (pAgentCodeIn == "") ? "" : _tempWS.Cells["A3"].Value;
                _tempWS.Cells["A6"].Value = (pAgentCodeIn == "") ? "" : _tempWS.Cells["A3"].Value;

                _tempWS.Cells["B7"].Value = pCompaniesStr;
                //    _tempWS.Cells["P7"].Value = pCompaniesStr;

                //
                if (pShowLineGrp != "")
                    _tempWS.Cells["K5"].Value = pShowLineGrp;
                else
                    _tempWS.Cells["K5"].Value = "";

                _tempWS.Cells["K5"].Value = (pIncludeOthLineGrp == "Y") ? "(" + _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIncludePartner", Lang.txtIncludePartner) + ")" : "";
                //
                if (pAmt > 0)
                    _tempWS.Cells["N6"].Value = pAmt;
                else
                    _tempWS.Cells["N6"].Value = "";
                //
                _tempWS.Cells["N7"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE) + " (" +
                        lookUplangDict["TT_COMPANY_" + __compMainNo.ToString()]
                    //(pLangCode=="en-US" ? __compMainEName: __compMainName) 
                    + ")";
                //if (!string.IsNullOrEmpty(pWithHiddenPlay) && pWithHiddenPlay == "Y")
                //    _tempWS.Cells["I2"].Value = pWithHiddenPlay; //OP#44927,保密玩

                _tempWS.Cells["B3"].Value = string.IsNullOrEmpty(pChipCode) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pChipCode;
                _tempWS.Cells["F3"].Value = string.IsNullOrEmpty(pPlayType) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pPlayType;
                _tempWS.Cells["I3"].Value = string.IsNullOrEmpty(pCustType) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pCustType;
                _tempWS.Cells["N4"].Value = string.IsNullOrEmpty(pChipType) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pChipCode;

                int _tempStartRow = 9;
                string _headerRowStr = (_tempStartRow - 1).ToString();
                _tempWS.Cells["A" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", _tempWS.Cells["A" + _headerRowStr].Value.ToString());
                _tempWS.Cells["B" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccountNo", _tempWS.Cells["B" + _headerRowStr].Value.ToString());
                _tempWS.Cells["C" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", _tempWS.Cells["C" + _headerRowStr].Value.ToString());
                _tempWS.Cells["D" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCardNo", _tempWS.Cells["D" + _headerRowStr].Value.ToString());
                _tempWS.Cells["E" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMCash", _tempWS.Cells["E" + _headerRowStr].Value.ToString(), "rRolling1");
                //_tempWS.Cells["F" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtForeignCashRolling", _tempWS.Cells["F" + _headerRowStr].Value.ToString(), "rRolling1");
                /* the problem of version
                //_tempWS.Cells["F" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNonDoubleIdentity", _tempWS.Cells["F" + _headerRowStr].Value.ToString());
                //_tempWS.Cells["G" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBettingMethod", _tempWS.Cells["G" + _headerRowStr].Value.ToString());
                //_tempWS.Cells["H" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChipType", _tempWS.Cells["H" + _headerRowStr].Value.ToString());
                //_tempWS.Cells["I" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCName", _tempWS.Cells["I" + _headerRowStr].Value.ToString());
                //_tempWS.Cells["J" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCashAmt", _tempWS.Cells["J" + _headerRowStr].Value.ToString());
                //_tempWS.Cells["K" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowShareCredit", _tempWS.Cells["K" + _headerRowStr].Value.ToString());
                //_tempWS.Cells["L" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOURoll", _tempWS.Cells["L" + _headerRowStr].Value.ToString());
                //_tempWS.Cells["M" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCIOURoll", _tempWS.Cells["M" + _headerRowStr].Value.ToString());
                //_tempWS.Cells["N" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "totalRolling", _tempWS.Cells["N" + _headerRowStr].Value.ToString()) +
                                                           _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSuffix10K", ""); _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSuffix10K", "")
                 */
                _tempWS.Cells["F" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNonDoubleIdentity", _tempWS.Cells["F" + _headerRowStr].Value.ToString());
                //_tempWS.Cells["H" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBettingMethod", _tempWS.Cells["H" + _headerRowStr].Value.ToString());
                _tempWS.Cells["G" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChipType", _tempWS.Cells["G" + _headerRowStr].Value.ToString());
                _tempWS.Cells["H" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCName", _tempWS.Cells["H" + _headerRowStr].Value.ToString());
                _tempWS.Cells["I" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCashAmt", _tempWS.Cells["I" + _headerRowStr].Value.ToString());
                _tempWS.Cells["J" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowShareCredit", _tempWS.Cells["J" + _headerRowStr].Value.ToString());
                _tempWS.Cells["K" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOURoll", _tempWS.Cells["K" + _headerRowStr].Value.ToString());
                _tempWS.Cells["L" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCIOURoll", _tempWS.Cells["L" + _headerRowStr].Value.ToString());
                _tempWS.Cells["M" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMIOURoll", _tempWS.Cells["M" + _headerRowStr].Value.ToString());
                _tempWS.Cells["N" + _headerRowStr].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "totalRolling", _tempWS.Cells["N" + _headerRowStr].Value.ToString()) +
                                                            _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSuffix10K", ""); //_info.GetRptTranslatedCode(_langLst, pLangCode, "txtSuffix10K", "");

                foreach (KeyValuePair<string, List<GetRptRollingSumResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_itemLst.Key, _tempWS);
                    _ws.Cells["F2"].Value = _itemLst.Key;
                    List<GetRptRollingSumResult> _lst = _itemLst.Value;
                    char y = 'A';
                    int _startRow = _tempStartRow;
                    string _rowId = _startRow.ToString();

                    List<string> _strLst = new List<string>();
                    if (companyList != null) {
                        _strLst = companyList.ToList<string>();
                    }
                    _strLst.Add(Lang.typeCompAll);

                    var companyTotal = from record in _lst
                                           //group record by record.wCompName_LANG into g
                                       group record by record.wCageCName_TT into g
                                       select new {
                                           wCompName_LANG = g.Key,
                                           wCashRollC = g.Sum(q => q.wCashRollC),
                                           wCashRollS = g.Sum(q => q.wCashRollS),
                                           wIOURoll = g.Sum(q => q.wIOURoll),
                                           wCIOURoll = g.Sum(q => q.wCIOURoll),
                                           wMIOURoll = g.Sum(q => q.wMIOURoll),
                                           wTotRollAmt = g.Sum(q => q.wTotRollAmt)
                                       };

                    foreach (var company in _strLst) {
                        //var _companyItem = _lst.Where(q => q.wCompName_LANG == company).ToList();
                        var _companyItem = _lst.Where(q => q.wCageCName_TT == company).ToList();
                        if (_companyItem.Any()) {
                            //_ws.Cells[y + _startRow.ToString()].Value = company;
                            string _compName = "";
                            //if (_companyItem.FirstOrDefault().wCompNo.ToString() != "0") {
                            if (_companyItem.FirstOrDefault().wCageCodeIn.ToString() != "") {
                                //_compName = lookUplangDict["TT_COMPANY_" + _companyItem.FirstOrDefault().wCompNo.ToString()];
                                _compName = company;
                                _ws.Cells[y + _startRow.ToString()].Value = _compName;
                            } else {
                                _compName = langDict["txtCompAll"];
                                _ws.Cells[y + _startRow.ToString()].Value = _compName;
                            }

                            _ws.Cells[y + _startRow.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;

                            //Add each Item
                            foreach (var item in _companyItem) {
                                _rowId = _startRow.ToString();
                                _ws.Cells["B" + _rowId].Value = item.wAgentCode_Display;
                                _ws.Cells["C" + _rowId].Value = item.wAgentType;
                                //_ws.Cells["B" + _rowId].Value = item.wAgentCode;
                                _ws.Cells["D" + _rowId].Value = item.wCardCode;
                                _ws.Cells["E" + _rowId].Value = item.wIsMthInterestRoll;
                                //  _ws.Cells["F" + _rowId].Value = item.wIsLocalCapital;
                                _ws.Cells["F" + _rowId].Value = item.wCustType;
                                //  _ws.Cells["H" + _rowId].Value = item.wPlayType;
                                _ws.Cells["G" + _rowId].Value = item.wShowType;
                                _ws.Cells["H" + _rowId].Value = item.wAgentCName;
                                _ws.Cells["I" + _rowId].Value = item.wCashRollC / 10000;
                                _ws.Cells["J" + _rowId].Value = item.wCashRollS / 10000;
                                _ws.Cells["K" + _rowId].Value = item.wIOURoll / 10000;
                                _ws.Cells["L" + _rowId].Value = item.wCIOURoll / 10000;
                                _ws.Cells["M" + _rowId].Value = item.wMIOURoll / 10000;
                                _ws.Cells["N" + _rowId].Value = item.wTotRollAmt / 10000;
                                _startRow++;
                            }

                            //List out Company Total                            
                            var _companyTotalQuery = companyTotal.Where(q => q.wCompName_LANG == company);
                            if (_companyTotalQuery.Any()) {
                                var query = _companyTotalQuery.FirstOrDefault();
                                _rowId = _startRow.ToString();

                                //Merge Cell
                                _cr = _ws.Cells.GetSubrange("B" + _rowId, "D" + _rowId);
                                _cr.Merged = true;
                                _cr.Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;

                                //Set Border
                                _cr = _ws.Cells.GetSubrange("B" + _rowId, "J" + _rowId);
                                _cr.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thick);

                                //Insert Value                               
                                _ws.Cells["B" + _startRow.ToString()].Value = "[" + _compName + "]" + _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrandTotal", Lang.txtTotal) + " :";

                                _ws.Cells["I" + _rowId].Value = (decimal)query.wCashRollC / 10000;
                                _ws.Cells["J" + _rowId].Value = (decimal)query.wCashRollS / 10000;
                                _ws.Cells["K" + _rowId].Value = (decimal)query.wIOURoll / 10000;
                                _ws.Cells["L" + _rowId].Value = (decimal)query.wCIOURoll / 10000;
                                _ws.Cells["M" + _rowId].Value = (decimal)query.wMIOURoll / 10000;
                                _ws.Cells["N" + _rowId].Value = (decimal)query.wTotRollAmt / 10000;

                                _ws.Cells["I" + _rowId].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                                _ws.Cells["J" + _rowId].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                                _ws.Cells["K" + _rowId].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                                _ws.Cells["L" + _rowId].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                                _ws.Cells["M" + _rowId].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                                _ws.Cells["N" + _rowId].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                                _startRow++;
                            }
                            //Left a row for clear view
                            _startRow++;
                        }
                    }
                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord);
                } else {
                    __excel.Worksheets[0].Delete();
                }

                if (pKioskType == "Y") {
                    /*
                    if (_allLst.Count > 0) {
                        return ExportPDF(__excel);
                    }
                    else {
                        PrintKioskNotRecord();
                    }
                    */
                    if (_allLst.Count > 0 || pIsFromAPI == "Y") {
                        return ExportPDF(__excel);
                    } else {
                        XElement __responseXml = new XElement("Empty");
                        __responseXml = new XElement("result",
                                        new XElement("Msg", "Success"),
                                        new XElement("Datetime", __localDateTimeNow.ToString(ConstantString.STR_DATETIME)),
                                        new XElement("Count", 0));

                        var _ex = new Exception(__responseXml.ToString());
                        AcsUtils.WriteEvtLog(_ex.Message, _ex);
                        throw _ex;
                    }
                } else {
                    return ExportExcelStream(__excel);
                }
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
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
