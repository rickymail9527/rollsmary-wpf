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

namespace RollsMary.Data.Infos.Report.Rolling {

    /// <summary>
    /// 28. 轉碼日報表 (rpt link)
    /// Export28AtRptRollingDaily
    /// </summary>
    public class ExRptRollingDaily : BaseExcelReport, IExcelReport {

        public ExRptRollingDaily(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            DateTime? pDate = null;
            string pLocation = "";
            string pLocationName = "";
            string pShowTour = "";
            string pRtnCur = "";
            string pChipType = "";
            string pIsCompAcc = "";
            string pAgentCodeIn_CompRelate = "";
            string pChipCode = string.Empty;
            string pCurrCode = string.Empty;
            string pPlayType = string.Empty;
            string pCustType = string.Empty;
            string pIsIncludeSecLine = "";
            string pIsExcludePropsChipAcctRolling = "";
            string pIncludeProgramRolling = "N";
            string pWithHiddenPlay = "N";//OP#44929,保密玩

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pCompanies"] is string) pSelectedCompany = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pDate"] is string) pDate = Utils.StringToDateTime(__valCollect["pDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentLevel"] is string) int.TryParse(__valCollect["pAgentLevel"].ToString(), out pAgentLevel);
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pAgentSubLevelCName"] is string) pAgentSubLevelCName = __valCollect["pAgentSubLevelCName"].ToString();
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pShowTour"] is string) pShowTour = __valCollect["pShowTour"].ToString();
            if (__valCollect["pRtnCur"] is string) pRtnCur = __valCollect["pRtnCur"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pChipType"] is string) pChipType = __valCollect["pChipType"].ToString();
            if (__valCollect["pChipCode"] is string) pChipCode = __valCollect["pChipCode"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pPlayType"] is string) pPlayType = __valCollect["pPlayType"].ToString();
            if (__valCollect["pCustType"] is string) pCustType = __valCollect["pCustType"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pIsCompAcc"] is string) pIsCompAcc = __valCollect["pIsCompAcc"].ToString();
            if (__valCollect["pIsIncludeSecLine"] is string) pIsIncludeSecLine = __valCollect["pIsIncludeSecLine"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();

            string _groupByCardCode = "N";
            if (__valCollect["pGroupByCardCode"] is string) _groupByCardCode = __valCollect["pGroupByCardCode"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pIsExcludePropsChipAcctRolling"] is string) pIsExcludePropsChipAcctRolling = __valCollect["pIsExcludePropsChipAcctRolling"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();

            string _template4Path = __currDirectory + "ExcelTemplate\\RptRollingDaily.xlsx";
            ReportInfo _info = new ReportInfo();
            string _langType = "rRollingDaily";
            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, _langType);
            langDict = new Dictionary<string, string>();
            AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRROLLINGDAILYRPT_Report, _langType));                     // 轉碼日報表
            AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea));                                                // 地區
            AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.global_txtCurrCode));                                   // 貨幣
            AddLangDict("txtChip", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChip", Lang.global_txtChip));                                               // 籌碼
            AddLangDict("txtBettingMethod", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBettingMethod", Lang.txtBettingMethod));                             // 投注方法
            AddLangDict("txtNonDoubleIdentity", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNonDoubleIdentity", Lang.txtNonDoubleIdentity));                 // 雙重身份
            AddLangDict("txtChipType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChipType", Lang.txtChipType));                                            // 數類
            AddLangDict("txtLevel", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLevel", Lang.global_txtLevel));                                            // 層
            AddLangDict("txtLineGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLineGrp", Lang.txtLineGrp));                                               // 組別
            AddLangDict("txtTypeGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTypeGrp", Lang.txtTypeGrp, _langType));                                    // 類別(團)
            AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation));                          // 列印地點
            AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate));                                                           // 日期
            AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate));                                            // 列印日期
            AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.txtCompany));                                               // 公司
            AddLangDict("txtDailyRolling_10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDailyRolling_10k", Lang.txtDailyRolling_10k, _langType));         // 日轉碼(萬)
            AddLangDict("txtMonthlyRolling_10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMonthlyRolling_10k", Lang.txtMonthlyRolling_10k, _langType));   // 月轉碼(萬)
            AddLangDict("txtAccountNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccountNo", Lang.wAgentCode));                                           // 戶口號碼
            AddLangDict("txtCardNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCardNo", Lang.wCardCode));                                                    // 卡號
            AddLangDict("txtChinsesName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChinsesName", Lang.txtChinsesName, _langType));                        // 中文名稱
            AddLangDict("txtCashBal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCashBal", Lang.wCashBal));                                                 // 現金
            AddLangDict("txtIOUTranType_S", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_S", Lang.global_txtIOUTran_SO));                             // 股本
            AddLangDict("txtIOUTranType_I", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_I", Lang.global_txtRollTypeCodeIOU));                             // IOU
            AddLangDict("txtIOUTranType_CI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_CI", Lang.txtComIOU));                          // 公司IOU
            AddLangDict("txtIOUTranType_MI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_MI", Lang.wMthInterest));                                  //月息
            AddLangDict("totalRolling", _info.GetRptTranslatedCode(_langLst, pLangCode, "totalRolling", Lang.txtTotalRolling));                                         // 總轉碼
            AddLangDict("txtGrandTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrandTotal", Lang.txtTotal));                                           // 總計
            AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));                                            // 沒有記錄
            AddLangDict("txtIncludePartner", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIncludePartner", Lang.txtIncludePartner));                          // 包括外柜數
            if (!string.IsNullOrEmpty(pWithHiddenPlay) && pWithHiddenPlay == "Y")
                AddLangDict("txtWithHiddenPlay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWithHiddenPlay", Lang.txtWithHiddenPlay, "WithHiddenPlay")); //包含保密玩

            try {
                //CellRange _cr;
                //IEnumerable<string> companyList = null;
                //List<int> _aryComp = pSelectedCompany.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries).ToList().ConvertAll<int>(s => Convert.ToInt32(s));
                //if (__wcf.GetMCompany().Where(q => (_aryComp.Contains(q.wCompNo) || pSelectedCompany == "0") && ((q.wLocation == pLocation) || (pLocation == ""))).Any()) {
                //    companyList = __wcf.GetMCompany().OrderBy(q => q.wSortSeq).Where(q => (_aryComp.Contains(q.wCompNo) || pSelectedCompany == "0") && ((q.wLocation == pLocation) || (pLocation == ""))).Select(q => q.wCName).ToArray<string>();
                //    pCompaniesStr = string.Join(",", companyList);
                //} else {
                //    pCompaniesStr = _info.GetRptFnCompaniesStr(pLocation, String.Empty, pSelectedCompany);
                //    companyList = _info.GetArrayCompanys(pLocation, String.Empty, pSelectedCompany);
                //    pLocationName = _info.GetRptFnLocationName(pSelectedCompany);
                //}

                CellRange _cr;
                IEnumerable<string> companyList = null;
                if (pCages == "") {
                    pCompaniesStr = _info.GetRptFnCagesStr(pLocation, String.Empty, "", StatusType.ALL);
                    companyList = _info.GetArrayCage(pLocation, String.Empty, "", StatusType.ALL);
                    pLocationName = Lang.All;
                } else {
                    pCompaniesStr = _info.GetRptFnCagesStr(pLocation, String.Empty, pCages);
                    companyList = _info.GetArrayCage(pLocation, String.Empty, pCages);
                    pLocationName = Lang.All;
                    //pLocationName = _info.GetRptFnLocationName(pCages);
                }




                //*wcf start
                List<GetRptRollingSumDailyResult> _allLst = _info.GetRollingSumDaily(pAgentLevel, pAgentCodeIn, pCages, pShowLineGrp, pShowSubLevel, pSelectedCompany, pDate,
                                                                                 pIncludeOthLineGrp, pLineGrp, _groupByCardCode, pShowTour, pRtnCur, pLocationGrp, pChipType,
                                                                                 pChipCode, pCurrCode, pPlayType, pCustType, pIsCompAcc, pAgentCodeIn_CompRelate, pLangCode,
                                                                                 pIsIncludeSecLine, pIncludeInactiveAccount, pIsExcludePropsChipAcctRolling, pIncludeProgramRolling, pWithHiddenPlay).ToList();
                Dictionary<string, List<GetRptRollingSumDailyResult>> _dict = new Dictionary<string, List<GetRptRollingSumDailyResult>>();

                if (pSelectedCompany != "0") {
                    List<GetRptCompNameByLangResult> _complst = _info.GetRptCompNameByLang();
                    foreach (GetRptRollingSumDailyResult _rec in _allLst) {
                        if (_complst.Where(q => q.wCompNo == _rec.wCompNo).Any())
                            _rec.wCompName = _complst.Where(q => q.wCompNo == _rec.wCompNo).FirstOrDefault().wName;
                    }
                }

                //Sort By Company
                string _curCode = "";
                foreach (var _rec in _allLst) {
                    _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                    if (_dict.ContainsKey(_curCode)) {
                        _dict[_curCode].Add(_rec);
                    } else {
                        _dict.Add(_curCode, new List<GetRptRollingSumDailyResult>() { _rec });
                    }
                }

                __excel.LoadXlsx(_template4Path, XlsxOptions.None);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                string pShowSubLevelCName = "";
                switch (pShowSubLevel) {
                    case "N":
                        pShowSubLevelCName = Lang.global_txtStanda;
                        break;

                    case "Y":
                        pShowSubLevelCName = Lang.global_txtNameShow;
                        break;

                    case "G":
                        pShowSubLevelCName = Lang.global_txtNameHidden;
                        break;
                }

                string pShowTourDesc = "";
                switch (pShowTour) {
                    case "":
                        pShowTourDesc = Lang.global_txtAll;
                        break;

                    case "N":
                        pShowTourDesc = Lang.txtNotAbroad;
                        break;

                    case "T":
                        pShowTourDesc = Lang.txtAbroad;
                        break;
                }

                _tempWS.Cells["L6"].Value = pShowTourDesc;

                //轉碼日報表
                _tempWS.Cells["A1"].Value = __compGroupName + langDict["txtTitle"];
                _tempWS.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _tempWS.Cells["A3"].Value = langDict["txtChip"] + ":";
                _tempWS.Cells["A4"].Value = langDict["txtBettingMethod"] + ":";
                _tempWS.Cells["A5"].Value = langDict["txtLevel"] + ":";
                _tempWS.Cells["A6"].Value = langDict["txtAccountNo"] + ":";
                _tempWS.Cells["A7"].Value = langDict["txtDate"] + ":";
                _tempWS.Cells["A8"].Value = langDict["txtCompany"] + ":";

                _tempWS.Cells["D2"].Value = langDict["txtCurrCode"] + ":";

                _tempWS.Cells["L3"].Value = langDict["txtNonDoubleIdentity"] + ":";
                _tempWS.Cells["L4"].Value = langDict["txtChipType"] + ":";
                _tempWS.Cells["L5"].Value = langDict["txtLineGrp"] + ":";
                //2019-07-19 SCM時不顯示類別
                if (__IsTelB) {
                    _tempWS.Cells["L6"].Value = "";
                } else {
                    _tempWS.Cells["L6"].Value = langDict["txtTypeGrp"] + ":";
                }
                _tempWS.Cells["L7"].Value = langDict["txtPrintLocation"] + ":";
                _tempWS.Cells["L8"].Value = langDict["txtPrintDate"] + ":";

                _tempWS.Cells["G9"].Value = langDict["txtDailyRolling_10k"];
                _tempWS.Cells["M9"].Value = langDict["txtMonthlyRolling_10k"];

                _tempWS.Cells["E2"].Value = pCurrCode; //__wcf.GetCurrCode(pLocation); //這裡用英文，因為現在的報表裡面的貨幣都是用英文
                _tempWS.Cells["B2"].Value = pLocationName;
                _tempWS.Cells["B5"].Value = pAgentSubLevelCName + '/' + pShowSubLevelCName;
                if (!String.IsNullOrEmpty(pAgentCName) && !String.IsNullOrEmpty(pAgentCode))
                    _tempWS.Cells["B6"].Value = String.Format("{0}({1})", pAgentCName, pAgentCode);

                _tempWS.Cells["B7"].Value = (pDate == null) ? "" : pDate.Value.ToString(ConstantString.STR_DATE);

                _tempWS.Cells["A6"].Value = (pAgentCodeIn == "") ? "" : _tempWS.Cells["A3"].Value;

                _tempWS.Cells["B8"].Value = pCompaniesStr;
                if (pAmt > 0)
                    _tempWS.Cells["G7"].Value = pAmt;
                else
                    _tempWS.Cells["F7"].Value = "";

                //
                if (pShowLineGrp != "")
                    _tempWS.Cells["J3"].Value = pShowLineGrp;
                else
                    _tempWS.Cells["K3"].Value = "";

                _tempWS.Cells["M5"].Value = (pIncludeOthLineGrp == "Y") ? "(" + langDict["txtIncludePartner"] + ")" : "";
                _tempWS.Cells["M7"].Value = __compMainName;
                _tempWS.Cells["M8"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                _tempWS.Cells["B3"].Value = string.IsNullOrEmpty(pChipCode) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pChipCode;
                _tempWS.Cells["B4"].Value = string.IsNullOrEmpty(pPlayType) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pPlayType;
                _tempWS.Cells["M3"].Value = string.IsNullOrEmpty(pCustType) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pCustType;
                _tempWS.Cells["M4"].Value = string.IsNullOrEmpty(pChipType) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pChipCode;

                int _tempStartRow = 11;

                string _startRowStr = (_tempStartRow - 1).ToString();
                _tempWS.Cells["A" + _startRowStr].Value = langDict["txtCompany"];
                _tempWS.Cells["B" + _startRowStr].Value = langDict["txtAccountNo"];
                _tempWS.Cells["C" + _startRowStr].Value = langDict["txtCardNo"];
                _tempWS.Cells["D" + _startRowStr].Value = langDict["txtChinsesName"];
                _tempWS.Cells["E" + _startRowStr].Value = langDict["txtCashBal"];
                _tempWS.Cells["F" + _startRowStr].Value = langDict["txtIOUTranType_S"];
                _tempWS.Cells["G" + _startRowStr].Value = langDict["txtIOUTranType_I"];
                _tempWS.Cells["H" + _startRowStr].Value = langDict["txtIOUTranType_CI"];
                _tempWS.Cells["I" + _startRowStr].Value = langDict["txtIOUTranType_MI"];

                _tempWS.Cells["J" + _startRowStr].Value = langDict["totalRolling"];
                _tempWS.Cells["K" + _startRowStr].Value = langDict["txtCashBal"];
                _tempWS.Cells["L" + _startRowStr].Value = langDict["txtIOUTranType_S"];
                _tempWS.Cells["M" + _startRowStr].Value = langDict["txtIOUTranType_I"];
                _tempWS.Cells["N" + _startRowStr].Value = langDict["txtIOUTranType_CI"];
                _tempWS.Cells["O" + _startRowStr].Value = langDict["txtIOUTranType_MI"];
                _tempWS.Cells["P" + _startRowStr].Value = langDict["totalRolling"];

                foreach (KeyValuePair<string, List<GetRptRollingSumDailyResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    _ws.Cells["E2"].Value = _itemLst.Key;
                    int _startRow = _tempStartRow;
                    List<GetRptRollingSumDailyResult> _lst = _itemLst.Value;

                    var companyTotal = from record in _lst
                                           //group record by record.wCompName into g
                                       group record by record.wCageCName into g
                                       select new {
                                           wCompName = g.Key,
                                           wDayCashRollC = g.Sum(q => q.wDayCashRollC),
                                           wMthCashRollC = g.Sum(q => q.wMthCashRollC),
                                           wDayCashRollS = g.Sum(q => q.wDayCashRollS),
                                           wMthCashRollS = g.Sum(q => q.wMthCashRollS),
                                           wDayIOURoll = g.Sum(q => q.wDayIOURoll),
                                           wMthIOURoll = g.Sum(q => q.wMthIOURoll),
                                           wDayCIOURoll = g.Sum(q => q.wDayCIOURoll),
                                           wMthCIOURoll = g.Sum(q => q.wMthCIOURoll),
                                           wDayMIOURoll = g.Sum(q => q.wDayMIOURoll),
                                           wMthMIOURoll = g.Sum(q => q.wMthMIOURoll),
                                           wDayTotRollAmt = g.Sum(q => q.wDayTotRollAmt),
                                           wMthTotRollAmt = g.Sum(q => q.wMthTotRollAmt)
                                       };

                    string _rowId = _startRow.ToString();

                    List<string> _strLst = companyList.ToList<string>();
                    _strLst.Add(Lang.typeCompAll);

                    foreach (var company in _strLst) {
                        //var _companyItem = _lst.Where(q => q.wCompName == company).ToList();
                        var _companyItem = _lst.Where(q => q.wCageCName_TT == company).ToList();
                        if (_companyItem.Any()) {
                            _ws.Cells["A" + _startRow.ToString()].Value = company;
                            _ws.Cells["A" + _startRow.ToString()].Style.Font.Weight = ExcelFont.BoldWeight;

                            //Add each Item
                            foreach (var item in _companyItem) {
                                _rowId = _startRow.ToString();
                                _ws.Cells["B" + _rowId].Value = item.wAgentCode_Display;
                                //_ws.Cells["B" + _rowId].Value = item.wAgentCode;
                                _ws.Cells["C" + _rowId].Value = item.wCardCode;
                                _ws.Cells["D" + _rowId].Value = item.wAgentCName;
                                _ws.Cells["E" + _rowId].Value = item.wDayCashRollC / 10000;
                                _ws.Cells["F" + _rowId].Value = item.wDayCashRollS / 10000;
                                _ws.Cells["G" + _rowId].Value = item.wDayIOURoll / 10000;
                                _ws.Cells["H" + _rowId].Value = item.wDayCIOURoll / 10000;
                                _ws.Cells["I" + _rowId].Value = item.wDayMIOURoll / 10000;
                                _ws.Cells["J" + _rowId].Value = item.wDayTotRollAmt / 10000;
                                _ws.Cells["K" + _rowId].Value = item.wMthCashRollC / 10000;
                                _ws.Cells["L" + _rowId].Value = item.wMthCashRollS / 10000;
                                _ws.Cells["M" + _rowId].Value = item.wMthIOURoll / 10000;
                                _ws.Cells["N" + _rowId].Value = item.wMthCIOURoll / 10000;
                                _ws.Cells["O" + _rowId].Value = item.wMthMIOURoll / 10000;
                                _ws.Cells["P" + _rowId].Value = item.wMthTotRollAmt / 10000;
                                _startRow++;
                            }

                            //List out Company Total
                            var _companyTotalQuery = companyTotal.Where(q => q.wCompName == company);
                            if (_companyTotalQuery.Any()) {
                                var query = _companyTotalQuery.FirstOrDefault();
                                _rowId = _startRow.ToString();

                                //Merge Cell
                                _cr = _ws.Cells.GetSubrange("B" + _rowId, "C" + _rowId);
                                _cr.Merged = true;
                                _cr.Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;

                                //Set Border
                                _cr = _ws.Cells.GetSubrange("D" + _rowId, "P" + _rowId);
                                _cr.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thick);

                                //Insert Value
                                _ws.Cells["B" + _startRow.ToString()].Value = "[" + company + "]" + langDict["txtGrandTotal"] + " :";

                                _ws.Cells["E" + _rowId].Value = query.wDayCashRollC / 10000;
                                _ws.Cells["F" + _rowId].Value = query.wDayCashRollS / 10000;
                                _ws.Cells["G" + _rowId].Value = query.wDayIOURoll / 10000;
                                _ws.Cells["H" + _rowId].Value = query.wDayCIOURoll / 10000;
                                _ws.Cells["I" + _rowId].Value = query.wDayMIOURoll / 10000;
                                _ws.Cells["J" + _rowId].Value = query.wDayTotRollAmt / 10000;
                                _ws.Cells["K" + _rowId].Value = query.wMthCashRollC / 10000;
                                _ws.Cells["L" + _rowId].Value = query.wMthCashRollS / 10000;
                                _ws.Cells["M" + _rowId].Value = query.wMthIOURoll / 10000;
                                _ws.Cells["N" + _rowId].Value = query.wMthCIOURoll / 10000;
                                _ws.Cells["O" + _rowId].Value = query.wMthMIOURoll / 10000;
                                _ws.Cells["P" + _rowId].Value = query.wMthTotRollAmt / 10000;
                                _startRow++;
                            }
                            //Left a row for clear view
                            _startRow++;
                        }
                    }
                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + _tempStartRow.ToString()].Value = langDict["txtNoRecord"];
                } else {
                    __excel.Worksheets[0].Delete();
                }
                return ExportExcelStream(__excel);
                // end wcf*/
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
