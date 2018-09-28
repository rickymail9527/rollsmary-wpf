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
    /// 31. 轉碼細數列表 (rpt link)
    /// Export31RollingListDtlV2
    /// </summary>
    public class ExRptRollingListDtlV2 : BaseExcelReport, IExcelReport {

        public ExRptRollingListDtlV2(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            var _info = new ReportInfo();
            string pShowSubLevel = "";
            string pAgentID = "";
            string pLocation = "";
            string pLocationName = "";
            string pShowTour = "";
            string pRtnCur = "";
            string pCounterChipCode = "";
            string pShowType = "";
            string pCages = ""; //pCages
            DateTime? pShiftDate = null;

            bool pIsOffline = false;

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pShiftDate"] is string) pShiftDate = Utils.StringToDateTime(__valCollect["pShiftDate"].ToString());
            if (__valCollect["pShift"] is string) pShift = __valCollect["pShift"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pShowTour"] is string) pShowTour = __valCollect["pShowTour"].ToString();
            //For display
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();

            string _groupByCardCode = "N";
            if (__valCollect["pGroupByCardCode"] is string) _groupByCardCode = __valCollect["pGroupByCardCode"].ToString();

            if (__valCollect["pRtnCur"] is string) pRtnCur = __valCollect["pRtnCur"].ToString();
            if (__valCollect["pCounterChipCode"] is string) pCounterChipCode = __valCollect["pCounterChipCode"].ToString();
            if (__valCollect["pShowType"] is string) pShowType = __valCollect["pShowType"].ToString();

            if (__valCollect["pIsOffline"] is string) bool.TryParse(__valCollect["pIsOffline"], out pIsOffline);

            pCompaniesStr = _info.GetRptFnCompaniesStr(pLocation, pLocationGrp, pCompanies);

            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rRollingListDtl");
            langDict = new Dictionary<string, string>();
            // 列印日期
            AddLangDict("txtRollDateTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollDateTime", Lang.wRollDateTime));                      // 轉碼時間
            AddLangDict("txtTranDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTranDate", Lang.wDate));                                      // 入數日期
            AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.wComp));                                      // 公司            
            AddLangDict("txtAccountNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccountNo", Lang.wAgentCode));                               // 戶口號碼
            AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.mAgent));                                       // 戶口
            AddLangDict("txtCardNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCardNo", Lang.wCardCode));                                        // 卡號
            AddLangDict("txtRollingAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollingAmt", Lang.wRollingAmt));                            // 轉碼(萬)
            AddLangDict("txtCashAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCashAmt", Lang.wCashAmt));                                     // 現金(萬)
            AddLangDict("txtShowShareCredit", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShowShareCredit", Lang.txtShowShareCredit));           // 股本(萬)
            AddLangDict("txtIOURoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOURoll", Lang.wIOUAmt));                                     // IOU(萬)
            AddLangDict("txtCIOURoll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCIOURoll", Lang.wCIOURoll));                                  // 公司IOU(萬)
            AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.wUpdBy));                                           // 經手人

            //string _templatePath = Server.MapPath("~/ExcelTemplate/RptRollingListDtl.xlsx");
            string _templatePath = __currDirectory + "ExcelTemplate\\RptRollingListDtl.xlsx";
            try {
                //Start GetRollingListDtlV2
                List<GetRollingListDtlV2Result> _lst = new List<GetRollingListDtlV2Result>();

                _lst = _info.GetRollingListDtlV2(pAgentCodeIn, pShowSubLevel, pCompanies, pCages, pShiftDate, pShift, pFDate, pTDate, pIncludeOthLineGrp, pYearMth, pLineGrp, _groupByCardCode, pShowTour, pRtnCur, pLocationGrp, pCounterChipCode, pShowType, pIsOffline: pIsOffline);
                //End GetRollingListDtlV2

                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRollingListDtlV2Result _rec in _lst) {
                        if (_rec.wRollDateTime != null) {
                            _rec.wRollDateTime = ((DateTime)_rec.wRollDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wRollDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wRollDateTime)) ? 1 : 0);
                        }
                    }
                    pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                    pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                }
                char[] _ALChars = "GHIJK".ToCharArray();
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //轉碼細數列表
                _ws.Cells["A1"].Value = __compGroupName + (pShowType == "B" ? Lang.txtBNumber : "") + Lang.typeRROLLINGLISTDTLRPT_Report;
                _ws.Cells["B2"].Value = pLocationName;
                _ws.Cells["B3"].Value = pCounterChipCode;
                _ws.Cells["B4"].Value = Lang.global_txtAll;
                _ws.Cells["B5"].Value = (pAgentID == "") ? Lang.global_txtAll : (pAgentID + "(" + pAgentCName + ")");
                _ws.Cells["B7"].Value = pCompaniesStr;



                if (pYearMth != "")
                    _ws.Cells["B6"].Value = pYearMth.Substring(0, 4) + Lang.wYear + pYearMth.Substring(4, 2) + Lang.wMonth;
                else if (pShiftDate != null)
                    _ws.Cells["B6"].Value = pShiftDate.Value.ToString(ConstantString.STR_DATE) + "(" + pShift + ")";
                else
                    _ws.Cells["B6"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));

                _ws.Cells["C3"].Value = (pIncludeOthLineGrp == "Y") ? "(" + Lang.txtIncludePartner + ")" : "";
                _ws.Cells["K3"].Value = Lang.global_txtAll;
                _ws.Cells["K4"].Value = pShowType == "B" ? Lang.txtBNumber : "";
                _ws.Cells["K6"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["K7"].Value = __compMainName;
                _ws.Cells["E2"].Value = pRtnCur;// __wcf.GetCurrCode(pLocation);                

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
                _ws.Cells["K5"].Value = pShowTourDesc;

                int _startRowNum = 10;
                string _RowNumStr = (_startRowNum - 1).ToString();
                _ws.Cells["A" + _RowNumStr].Value = langDict["txtRollDateTime"];
                _ws.Cells["B" + _RowNumStr].Value = langDict["txtTranDate"];
                _ws.Cells["C" + _RowNumStr].Value = langDict["txtCompany"];
                _ws.Cells["D" + _RowNumStr].Value = langDict["txtAccountNo"];
                _ws.Cells["E" + _RowNumStr].Value = langDict["txtAccount"];
                _ws.Cells["F" + _RowNumStr].Value = langDict["txtCardNo"];
                _ws.Cells["G" + _RowNumStr].Value = langDict["txtRollingAmt"];
                _ws.Cells["H" + _RowNumStr].Value = langDict["txtCashAmt"];
                _ws.Cells["I" + _RowNumStr].Value = langDict["txtShowShareCredit"];
                _ws.Cells["J" + _RowNumStr].Value = langDict["txtIOURoll"];
                _ws.Cells["K" + _RowNumStr].Value = langDict["txtCIOURoll"];
                _ws.Cells["L" + _RowNumStr].Value = langDict["txtUpdBy"];
                _ws.Cells["M" + _RowNumStr].Value = string.Empty;

                if (_lst.Count > 0) {
                    int _rowNum = _startRowNum;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        _ws.Cells["A" + _rowNumStr].Value = ((DateTime)item.wRollDateTime).ToString("yyyy-MM-dd HH:mm ");
                        _ws.Cells["B" + _rowNumStr].Value = (item.wDate == null) ? "" : (((DateTime)item.wDate).ToString("yyyy-MM-dd ") + "(" + item.wShift + ")");
                        _ws.Cells["C" + _rowNumStr].Value = item.wCompName;
                        //_ws.Cells["D" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAgentName;
                        _ws.Cells["F" + _rowNumStr].Value = item.wCardCode;
                        _ws.Cells["G" + _rowNumStr].Value = item.wRolling;
                        _ws.Cells["H" + _rowNumStr].Value = item.wCashAmt;
                        _ws.Cells["I" + _rowNumStr].Value = item.wCapitalAmt;
                        _ws.Cells["J" + _rowNumStr].Value = item.wIOUAmt;
                        _ws.Cells["K" + _rowNumStr].Value = item.wCIOUAmt;
                        _ws.Cells["L" + _rowNumStr].Value = item.wUpdateUser;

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

                        crr["F"].Value = Lang.txtSum + ":";
                        foreach (char _c in _ALChars) {
                            crr[_c.ToString()].Formula = String.Format("=SUM(" + _c + "{0}:" + _c + "{1})", _startRowNum, _rowNum - 1);
                            crr[_c.ToString()].Style.NumberFormat = "#,###;-#,###";
                            crr[_c.ToString()].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                        }
                    }
                } else {
                    _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}