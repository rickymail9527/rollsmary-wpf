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
    /// 30.轉碼細數列表 (rpt link)
    /// Export30RollingListDtl
    /// </summary>
    public class ExRptRollingListDtl : BaseExcelReport, IExcelReport {

        public ExRptRollingListDtl(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowSubLevel = "";
            string pAgentID = "";
            string pLocation = "";
            string pLocationName = "";
            string pShowTour = "";
            string pRtnCur = "";
            string pAgentCodeIn_CompRelate = "";
            DateTime? pShiftDate = null;
            string pChipType = "";
            bool pShowUsrId = true;
            bool _ShowSettleCurrCode = false;
            string pIsExcludePropsChipAcctRolling = "";
            string pIncludeProgramRolling = "";
            string pWithHiddenPlay = "N";//OP#44929,保密玩

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pShiftDate"] is string) pShiftDate = Utils.StringToDateTime(__valCollect["pShiftDate"].ToString());
            if (__valCollect["pSelectShift"] is string) pShift = __valCollect["pSelectShift"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pShowTour"] is string) pShowTour = __valCollect["pShowTour"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();
            //For display
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();


            string _groupByCardCode = "N";
            if (__valCollect["pGroupByCardCode"] is string) _groupByCardCode = __valCollect["pGroupByCardCode"].ToString();
            _groupByCardCode = "Y"; // ROLLEX set true and cleint hide

            if (__valCollect["pRtnCur"] is string) pRtnCur = __valCollect["pRtnCur"].ToString();
            if (pRtnCur == "Y")
                pRtnCur = "HKD";
            if (__valCollect["pChipType"] is string) pChipType = __valCollect["pChipType"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pChipCode"] is string) pChipCode = __valCollect["pChipCode"].ToString();
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pPlayType"] is string) pPlayType = __valCollect["pPlayType"].ToString();
            if (__valCollect["pCustType"] is string) pCustType = __valCollect["pCustType"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pIsExcludePropsChipAcctRolling"] is string) pIsExcludePropsChipAcctRolling = __valCollect["pIsExcludePropsChipAcctRolling"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();

            ReportInfo _info = new ReportInfo();
            //pCompaniesStr = _info.GetRptFnCompaniesStr(pLocation, pLocationGrp, pCompanies);
            pCompaniesStr = _info.GetRptFnCagesStr(pLocation, pLocationGrp, pCages);

            //Check need to show wSettleCurrCode or not
            string _enableSettleCurrCode = StaticSysInfo.mSysTable.Where(x => x.wItemCode == "IS_NOT_ENABLE_RATE_TYPE_LOCATION" && x.wType == "SYS").Select(s => s.wValue).FirstOrDefault() ?? "N";
            string[] _enableSettleCurrCodeList = string.IsNullOrEmpty(_enableSettleCurrCode) ? new string[] { } : _enableSettleCurrCode.Split(',');
            if (!_enableSettleCurrCodeList.Any(x => x == pLocation) || pLocation == "")
                _ShowSettleCurrCode = true;

            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rRollingListDtl");
            langDict = new Dictionary<string, string>();
            AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRROLLINGLISTDTLRPT_Report, "rRollingListDtl"));  // 轉碼細數列表
            AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));                                // 沒有記錄
            AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea));                                    // 地區
            AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.global_txtCurrCode));                                // 貨幣
            AddLangDict("txtChip", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChip", Lang.global_txtChip));                                              // 籌碼
            AddLangDict("txtBettingMethod", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBettingMethod", Lang.txtBettingMethod));                 // 投注方法
            AddLangDict("txtNonDoubleIdentity", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNonDoubleIdentity", Lang.txtNonDoubleIdentity));     // 雙重身份
            AddLangDict("txtChipType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChipType", Lang.txtChipType));                                // 數類
            AddLangDict("txtMember", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMember", Lang.txtMember));                                      // 會員
            AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate));                                               // 日期
            AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.txtCompany));                                   // 公司
            AddLangDict("txtTypeGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTypeGrp", Lang.txtTypeGrp, "rRollingListDtl"));                        // 類別(團)
            AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation));              // 列印地點
            AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate));                                // 列印日期
            AddLangDict("txtRollDateTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollDateTime", Lang.wRollDateTime));                      // 轉碼時間
            AddLangDict("txtTranDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTranDate", Lang.wDate));                                      // 入數日期
            AddLangDict("txtAccountNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccountNo", Lang.wAgentCode));                               // 戶口號碼
            AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.mAgent));                                       // 戶口
            AddLangDict("txtCardNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCardNo", Lang.wCardCode));                                        // 卡號
            AddLangDict("txtRollingAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollingAmt", Lang.wRollingAmt));                            // 轉碼(萬)
            AddLangDict("txtCashAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCashAmt", Lang.wCashAmt));                                     // 現金(萬)
            AddLangDict("txtShowShareCredit", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowShareCredit", Lang.txtShowShareCredit));           // 股本(萬)
            AddLangDict("txtIOURoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOURoll", Lang.wIOUAmt));                                     // IOU(萬)
            AddLangDict("txtCIOURoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCIOURoll", Lang.wCIOURoll));                                  // 公司IOU(萬)
            AddLangDict("txtMIOURoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMIOURoll", Lang.wMthInterestAmt));                           // 月息(萬)
            AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.wUpdBy));                                           // 經手人
            AddLangDict("txtSum", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSum", Lang.txtSum));                                               // 總和
            AddLangDict("txtFrom", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFrom", Lang.txtFr));                                              // 由
            AddLangDict("txtPreliminary", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPreliminary", Lang.txtPreliminary));                       // 最初
            AddLangDict("txtTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.txtTo));                                                  // 至
            AddLangDict("txtLatest", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLatest", Lang.txtLatest));                                      // 最新
            AddLangDict("txtIncludePartner", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIncludePartner", Lang.txtIncludePartner));              // 包括外柜數
            AddLangDict("txtYear", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtYear", Lang.year));                                               // 年
            AddLangDict("txtRptMonth", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRptMonth", Lang.month));                                      // 月
            AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All));
            AddLangDict("txtBRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBRefNo", ""));                                                  // 所有
            AddLangDict("txtProgramRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtProgramRefNo", ""));
            AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.global_txtRemark));                               // 備註
            AddLangDict("txtSettleCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSettleCurrCode", Lang.txtSettleCurrCode));              // 結算貨幣
            if (!string.IsNullOrEmpty(pWithHiddenPlay) && pWithHiddenPlay == "Y")
                AddLangDict("txtWithHiddenPlay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtWithHiddenPlay", Lang.txtWithHiddenPlay, "WithHiddenPlay")); //包含保密玩

            string _templatePath = __currDirectory + "ExcelTemplate\\RptRollingListDtl.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptRollingListDtl.xlsx");

            try {
                List<GetRptRollingLstDtlResult> _allLst = _info.GetRollingListDtl(pAgentCodeIn, pShowSubLevel, pCompanies, pCages, pShiftDate, pShift, pFDate, pTDate, pIncludeOthLineGrp, pYearMth,
                    pLineGrp, _groupByCardCode, pShowTour, pRtnCur, pLocationGrp, pChipType, pChipCode, pCurrCode, pPlayType, pCustType, pAgentCodeIn_CompRelate, pLangCode, pIncludeInactiveAccount,
                    pIsExcludePropsChipAcctRolling, pIncludeProgramRolling, pWithHiddenPlay).ToList<GetRptRollingLstDtlResult>();
                /*@pChipCode            AS varchar(10) = '',
                  @pCurrCode            AS varchar(3) = '',
                  @pPlayType      AS    VARCHAR(10) = '',
                  @pCustType*/
                Dictionary<string, List<GetRptRollingLstDtlResult>> _dict = new Dictionary<string, List<GetRptRollingLstDtlResult>>();
                if (_allLst.Count() > 0) {
                    string _curCode = "";
                    foreach (GetRptRollingLstDtlResult _rec in _allLst) {
                        if (!__isMacauTime && _rec.wRollDateTime != null) {
                            _rec.wRollDateTime = ((DateTime)_rec.wRollDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wRollDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wRollDateTime)) ? 1 : 0);
                        }
                        _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                        if (_dict.ContainsKey(_curCode)) {
                            _dict[_curCode].Add(_rec);
                        }
                        else {
                            _dict.Add(_curCode, new List<GetRptRollingLstDtlResult>() { _rec });
                        }
                    }
                    if (!__isMacauTime) {
                        // 2023-06-13 Osborn fix pFDate and pTDate 是 NULL 值時不用轉換
                        if (pFDate != null) {
                            pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                        }
                        if (pTDate != null) {
                            pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                        }
                    }
                }
                char[] _ALChars = "IJKLMN".ToCharArray();
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                //轉碼細數列表

                _tempWS.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _tempWS.Cells["A3"].Value = langDict["txtChip"] + ":";
                _tempWS.Cells["A4"].Value = langDict["txtBettingMethod"] + ":";
                _tempWS.Cells["A5"].Value = langDict["txtMember"] + ":";
                _tempWS.Cells["A6"].Value = langDict["txtDate"] + ":";
                _tempWS.Cells["A7"].Value = langDict["txtCompany"] + ":";

                _tempWS.Cells["D2"].Value = langDict["txtCurrCode"] + ":";

                _tempWS.Cells["K3"].Value = langDict["txtNonDoubleIdentity"] + ":";
                _tempWS.Cells["K4"].Value = langDict["txtChipType"] + ":";
                _tempWS.Cells["K5"].Value = langDict["txtTypeGrp"] + ":";
                _tempWS.Cells["K6"].Value = langDict["txtPrintDate"] + ":";
                _tempWS.Cells["K7"].Value = langDict["txtPrintLocation"] + ":";

                _tempWS.Cells["A1"].Value = __compGroupName + langDict["txtTitle"];
                _tempWS.Cells["B5"].Value = (pAgentID == "") ? langDict["txtAll"] : (pAgentID + "(" + pAgentCName + ")");
                if (pYearMth != "")
                    _tempWS.Cells["B6"].Value = pYearMth.Substring(0, 4) + langDict["txtYear"] + pYearMth.Substring(4, 2) + langDict["txtRptMonth"];
                else if (pShiftDate != null)
                    _tempWS.Cells["B6"].Value = pShiftDate.Value.ToString(ConstantString.STR_DATE) + "(" + pShift + ")";
                else
                    _tempWS.Cells["B6"].Value = langDict["txtFrom"] + " " + ((pFDate == null) ? langDict["txtPreliminary"] : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + langDict["txtTo"] + " " + ((pTDate == null) ? langDict["txtLatest"] : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                _tempWS.Cells["B7"].Value = pCompaniesStr;
                _tempWS.Cells["C5"].Value = (pIncludeOthLineGrp == "Y") ? "(" + langDict["txtIncludePartner"] + ")" : "";
                _tempWS.Cells["K6"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _tempWS.Cells["K7"].Value = __compMainName;
                _tempWS.Cells["E2"].Value = pCurrCode;// __wcf.GetCurrCode(pLocation); //這裡用英文，因為現在的報表裡面的貨幣都是用英文
                _tempWS.Cells["B2"].Value = pLocationName;

                _tempWS.Cells["B3"].Value = string.IsNullOrEmpty(pChipCode) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pChipCode;
                _tempWS.Cells["B4"].Value = string.IsNullOrEmpty(pPlayType) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pPlayType;
                _tempWS.Cells["K3"].Value = string.IsNullOrEmpty(pCustType) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pCustType;
                _tempWS.Cells["K4"].Value = string.IsNullOrEmpty(pChipType) ? _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.All) : pChipCode;

                string pShowTourDesc = "";
                switch (pShowTour) {
                    case "":
                        pShowTourDesc = langDict["txtAll"];
                        break;

                    case "N":
                        pShowTourDesc = Lang.txtNotAbroad;
                        break;

                    case "T":
                        pShowTourDesc = Lang.txtAbroad;
                        break;
                }

                //2019-07-19 SCM時不顯示類別
                if (__IsTelB) {
                    _tempWS.Cells["K5"].Value = "";
                    _tempWS.Cells["J3"].Value = "";
                }
                else {
                    _tempWS.Cells["J3"].Value = pShowTourDesc;
                }


                int _tempStartRowNum = 10;
                string _RowNumStr = (_tempStartRowNum - 1).ToString();
                _tempWS.Cells["A" + _RowNumStr].Value = langDict["txtRollDateTime"];
                _tempWS.Cells["B" + _RowNumStr].Value = langDict["txtTranDate"];
                _tempWS.Cells["C" + _RowNumStr].Value = langDict["txtCompany"];
                _tempWS.Cells["D" + _RowNumStr].Value = langDict["txtAccountNo"];
                _tempWS.Cells["E" + _RowNumStr].Value = langDict["txtAccount"];
                _tempWS.Cells["F" + _RowNumStr].Value = langDict["txtCardNo"];
                _tempWS.Cells["G" + _RowNumStr].Value = langDict["txtChipType"];

                if (_ShowSettleCurrCode) {
                    _tempWS.Cells["H" + _RowNumStr].Value = langDict["txtSettleCurrCode"];
                }
                else {
                    _tempWS.Cells["H" + _RowNumStr].Value = string.Empty;
                    _tempWS.Columns["H"].Width = 0;
                }

                // 2019-05-01 A數都照出B數單號碼, 因為偷食當A數, 要出埋俾佢地睇
                //if (pChipType == "A") {
                //    _tempWS.Cells["I" + _RowNumStr].Value = langDict["txtRollingAmt"];
                //    _tempWS.Cells["J" + _RowNumStr].Value = langDict["txtCashAmt"];
                //    _tempWS.Cells["K" + _RowNumStr].Value = langDict["txtShowShareCredit"];
                //    _tempWS.Cells["L" + _RowNumStr].Value = langDict["txtIOURoll"];
                //    _tempWS.Cells["M" + _RowNumStr].Value = langDict["txtCIOURoll"];
                //    _tempWS.Cells["N" + _RowNumStr].Value = langDict["txtMIOURoll"];
                //    _tempWS.Cells["O" + _RowNumStr].Value = langDict["txtUpdBy"];
                //    _tempWS.Cells["P" + _RowNumStr].Value = langDict["txtRemark"];
                //    _tempWS.Cells["Q" + _RowNumStr].Value = string.Empty;
                //} else {
                _ALChars = "JKLMNO".ToCharArray();

                _tempWS.Cells["I" + _RowNumStr].Value = langDict["txtBRefNo"];
                _tempWS.Cells["J" + _RowNumStr].Value = langDict["txtProgramRefNo"];
                _tempWS.Cells["K" + _RowNumStr].Value = langDict["txtRollingAmt"];
                _tempWS.Cells["L" + _RowNumStr].Value = langDict["txtCashAmt"];
                _tempWS.Cells["M" + _RowNumStr].Value = langDict["txtShowShareCredit"];
                _tempWS.Cells["N" + _RowNumStr].Value = langDict["txtIOURoll"];
                _tempWS.Cells["O" + _RowNumStr].Value = langDict["txtCIOURoll"];
                _tempWS.Cells["P" + _RowNumStr].Value = langDict["txtMIOURoll"];
                _tempWS.Cells["Q" + _RowNumStr].Value = langDict["txtUpdBy"];
                _tempWS.Cells["R" + _RowNumStr].Value = langDict["txtRemark"];
                //}

                foreach (KeyValuePair<string, List<GetRptRollingLstDtlResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    _ws.Cells["E2"].Value = _itemLst.Key;
                    List<GetRptRollingLstDtlResult> _lst = _itemLst.Value;

                    int _startRowNum = _tempStartRowNum;
                    int _rowNum = _startRowNum;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        //_ws.Cells["A" + _rowNumStr].Value = item.wRollDateTime.ToString("yyyy-MM-dd HH:mm ");
                        _ws.Cells["A" + _rowNumStr].Value = (item.wRollDateTime == null) ? "" : (((DateTime)item.wRollDateTime).ToString("yyyy-MM-dd HH:mm "));
                        _ws.Cells["B" + _rowNumStr].Value = (item.wDate == null) ? "" : (((DateTime)item.wDate).ToString("yyyy-MM-dd ") + "(" + item.wShift + ")");
                        //_ws.Cells["C" + _rowNumStr].Value = item.wCompName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wCageCName;
                        //_ws.Cells["D" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAgentName;
                        _ws.Cells["F" + _rowNumStr].Value = item.wCardCode;
                        _ws.Cells["G" + _rowNumStr].Value = item.wShowType;
                        if (_ShowSettleCurrCode) {
                            _ws.Cells["H" + _rowNumStr].Value = item.wSettleCurrCode;
                        }
                        // 2019-05-01 A數都照出B數單號碼, 因為偷食當A數, 要出埋俾佢地睇
                        //if (pChipType == "A") {
                        //    _ws.Cells["I" + _rowNumStr].Value = item.wRolling;
                        //    _ws.Cells["J" + _rowNumStr].Value = item.wCashAmt;
                        //    _ws.Cells["K" + _rowNumStr].Value = item.wCapitalAmt;
                        //    _ws.Cells["L" + _rowNumStr].Value = item.wIOUAmt;
                        //    _ws.Cells["M" + _rowNumStr].Value = item.wCIOUAmt;
                        //    _ws.Cells["N" + _rowNumStr].Value = item.wMIOUAmt;
                        //    _ws.Cells["O" + _rowNumStr].Value = pShowUsrId ? item.wUsrId : item.wUpdateUser;
                        //    _ws.Cells["P" + _rowNumStr].Value = item.wRemark;
                        //} else {
                        _ws.Cells["I" + _rowNumStr].Value = item.wRefNoBPlay;
                        _ws.Cells["J" + _rowNumStr].Value = item.wProgramRefNo;
                        _ws.Cells["K" + _rowNumStr].Value = item.wRolling;
                        _ws.Cells["L" + _rowNumStr].Value = item.wCashAmt;
                        _ws.Cells["M" + _rowNumStr].Value = item.wCapitalAmt;
                        _ws.Cells["N" + _rowNumStr].Value = item.wIOUAmt;
                        _ws.Cells["O" + _rowNumStr].Value = item.wCIOUAmt;
                        _ws.Cells["P" + _rowNumStr].Value = item.wMIOUAmt;
                        _ws.Cells["Q" + _rowNumStr].Value = pShowUsrId ? item.wUsrId : item.wUpdateUser;
                        _ws.Cells["R" + _rowNumStr].Value = item.wRemark;
                        //}


                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,###;-#,###";
                        }

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    int _endRow = _rowNum;
                    if (_endRow > 0) {
                        CellRange crr = _ws.Rows[_endRow - 1].Cells;
                        // 2019-05-01 A數都照出B數單號碼, 因為偷食當A數, 要出埋俾佢地睇
                        //if (pChipType == "A") {
                        //    crr["H"].Value = langDict["txtSum"] + ":";
                        //} else {
                        crr["I"].Value = langDict["txtSum"] + ":";
                        //}
                        foreach (char _c in _ALChars) {
                            crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _rowNum - 1);
                            crr[_c.ToString()].Style.NumberFormat = "#,###;-#,###";
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        }
                    }
                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + _tempStartRowNum.ToString()].Value = langDict["txtNoRecord"];
                }
                else {
                    __excel.Worksheets[0].Delete();
                }
                return ExportExcelStream(__excel);
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
