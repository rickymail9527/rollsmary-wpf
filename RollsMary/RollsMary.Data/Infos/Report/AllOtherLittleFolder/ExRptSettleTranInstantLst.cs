using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 85. 即出報表
    /// Export85RptSettleTranInstantLst
    /// </summary>

    public class ExRptSettleTranInstantLst : BaseExcelReport, IExcelReport {

        public ExRptSettleTranInstantLst(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentID = "";
            string pInstantCardCode = "";
            string pInstantCardCName = "";
            DateTime? pShiftDate = null;
            string pSettleType = "";
            string pEliteMember = "All";
            string pWithHiddenPlay = "N";//OP#44929,保密玩

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pShiftDate"] is string) pShiftDate = Utils.StringToDateTime(__valCollect["pShiftDate"].ToString());
            if (__valCollect["pSelectShift"] is string) pShift = __valCollect["pSelectShift"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pInstantCardCodeIn"] is string) pInstantCardCodeIn = __valCollect["pInstantCardCodeIn"].ToString();
            if (__valCollect["pInstantCardCode"] is string) pInstantCardCode = __valCollect["pInstantCardCode"].ToString();
            if (__valCollect["pInstantCardCName"] is string) pInstantCardCName = __valCollect["pInstantCardCName"].ToString();
            if (__valCollect["pSettleType"] is string) pSettleType = __valCollect["pSettleType"].ToString();
            if (__valCollect["pEliteMember"] is string) pEliteMember = __valCollect["pEliteMember"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pWithHiddenPlay"] is string) pWithHiddenPlay = __valCollect["pWithHiddenPlay"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\RptSettleTranInstantLst.xlsx";// Server.MapPath("~/ExcelTemplate/RptSettleTranInstantLst.xlsx");

            #region OP#44929,保密玩handle
            if (pWithHiddenPlay == "Y" && pSettleType != "") {
                switch (pSettleType) {
                    case "I": pSettleType = "HI"; break; //保密玩即出
                    case "MI": pSettleType = "HM"; break;//保密玩月結即出
                        //RI -- 現金客即出 沒保密玩，不處理
                }
            }
            #endregion

            try {
                ReportInfo rpt = new ReportInfo();
                List<GetRptSettleInstantLstResult> _lst = new List<GetRptSettleInstantLstResult>();
                _lst = rpt.GetRptSettleInstantLst(pCompNo, pCompanies, pAgentCodeIn, pLineGrp, pYearMth, pShiftDate, pShift, pFDate, pTDate, pInstantCardCodeIn,
                    pSettleType, pEliteMember, pIncludeInactiveAccount);
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptSettleInstantLstResult _rec in _lst) {
                        if (_rec.rCurDateTime != null) {
                            _rec.rCurDateTime = ((DateTime)_rec.rCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.rCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.rCurDateTime)) ? 1 : 0);
                        }
                    }
                    if (pFDate != null) {
                        pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                    }
                    if (pTDate != null) {
                        pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                    }
                }

                pCompaniesStr = rpt.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompanies, StatusType.ALL);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                //即出報表
                _ws.Cells["C2"].Value = pCompaniesStr;
                _ws.Cells["C3"].Value = (pAgentID == "") ? Lang.global_txtAll : (pAgentID + "(" + pAgentCName + ")");

                if (pYearMth != "") {
                    _ws.Cells["B4"].Value = Lang.wYearMth + ":";
                    _ws.Cells["C4"].Value = pYearMth.Substring(0, 4) + Lang.wYear + pYearMth.Substring(4, 2) + Lang.wMonth;
                } else if (pShiftDate != null) {
                    _ws.Cells["B4"].Value = DbLang.wShift + ":";
                    _ws.Cells["C4"].Value = pShiftDate.Value.ToString(ConstantString.STR_DATE) + "(" + pShift + ")";
                } else {
                    _ws.Cells["B4"].Value = Lang.txtDateTimePeriodOption + ":";
                    _ws.Cells["C4"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                }
                _ws.Cells["B5"].Value = Lang.txtInstantCommCard + ":";
                _ws.Cells["C5"].Value = (pInstantCardCode == "") ? Lang.global_txtAll : (pInstantCardCode + "(" + pInstantCardCName + ")");

                _ws.Cells["AK2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["AK4"].Value = __compMainName;

                int _startRowNum = 10;

                if (_lst.Count > 0) {
                    int _rowNum = _startRowNum;
                    string _rowNumStr = _rowNum.ToString();
                    int _SettleRowNum = _startRowNum;
                    string _shiftStr;
                    char[] _ALChars = "IJKLMNOPQRSTUWXYZ".ToCharArray();

                    foreach (var item in _lst) {
                        // Settle
                        // if (item.rSettleRID != null) {
                        // Settle Header

                        //A
                        //B
                        _ws.Cells["A" + _rowNumStr].Value = item.rUpLvlAgentCode_Display;
                        _ws.Cells["B" + _rowNumStr].Value = item.rUpLvlAgentCName;
                        _ws.Cells["C" + _rowNumStr].Value = item.rAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = item.rSettleType == "MI" ? DbLang.wSettleTypeMI : (item.rSettleType == "I" ? DbLang.wSettleTypeI : "");
                        _ws.Cells["E" + _rowNumStr].Value = item.rEliteMemberName;
                        _ws.Cells["F" + _rowNumStr].Value = item.rAgentCName;
                        _ws.Cells["G" + _rowNumStr].Value = item.rCompCName;
                        _ws.Cells["H" + _rowNumStr].Value = (item.rDate == null) ? "" : (((DateTime)item.rDate).ToString(ConstantString.STR_DATE));

                        _shiftStr = "";
                        if (item.rShift == "1")
                            _shiftStr = Lang.type_Shift1;
                        else if (item.rShift == "2")
                            _shiftStr = Lang.type_Shift2;
                        else if (item.rShift == "3")
                            _shiftStr = Lang.type_Shift3;


                        _ws.Cells["I" + _rowNumStr].Value = _shiftStr;
                        _ws.Cells["J" + _rowNumStr].Value = (item.rCurDateTime == null) ? "" : (((DateTime)item.rCurDateTime).ToString(ConstantString.STR_DATEMINUTE));

                        _ws.Cells["K" + _rowNumStr].Value = item.rPointExpCurrCode;
                        _ws.Cells["L" + _rowNumStr].Value = item.rBFDrinkShare ?? 0;
                        _ws.Cells["M" + _rowNumStr].Value = item.rBFDrinkNonShare ?? 0;
                        _ws.Cells["N" + _rowNumStr].Value = item.rBFExpShare ?? 0;
                        _ws.Cells["O" + _rowNumStr].Value = item.rBFExpNonShare ?? 0;
                        _ws.Cells["P" + _rowNumStr].Value = item.rCurTotDrinkShare ?? 0;
                        _ws.Cells["Q" + _rowNumStr].Value = item.rCurTotDrinkNonShare ?? 0;
                        _ws.Cells["R" + _rowNumStr].Value = item.rCurTotExpShare ?? 0;
                        _ws.Cells["S" + _rowNumStr].Value = item.rCurTotExpNonShare ?? 0;
                        _ws.Cells["T" + _rowNumStr].Value = item.rCurTotExpCardShare ?? 0;
                        _ws.Cells["U" + _rowNumStr].Value = item.rCurTotExpCardNonShare ?? 0;
                        _ws.Cells["V" + _rowNumStr].Value = item.rExpRemain ?? 0;
                        // 轉碼By CurrCode                            
                        _ws.Cells["W" + _rowNumStr].Value = item.rCurrCode_SubHdr;          //貨幣
                        _ws.Cells["X" + _rowNumStr].Value = item.rRolling_SubHdr;           //轉碼(萬)
                        _ws.Cells["Y" + _rowNumStr].Value = item.rCommission_SubHdr;        //佣金
                        _ws.Cells["Z" + _rowNumStr].Value = item.rDiffCardAmt_SubHdr;       //即差
                        _ws.Cells["AA" + _rowNumStr].Value = item.rCommissionCutoff_SubHdr;  //實出佣金
                                                                                             // 轉碼明細(廳)
                        _ws.Cells["AB" + _rowNumStr].Value = item.rRollCageCName_Dtl;    //廳名
                        _ws.Cells["AC" + _rowNumStr].Value = item.rCurrCode_Dtl;         //貨幣
                        _ws.Cells["AD" + _rowNumStr].Value = item.rRollTypeName_Dtl;    //轉碼類
                        _ws.Cells["AE" + _rowNumStr].Value = item.rRollAmt_Dtl;          //轉碼(萬)
                        _ws.Cells["AF" + _rowNumStr].Value = item.rCommission_Dtl;       //佣金
                                                                                         //津貼 / 消費明細(廳)
                        _ws.Cells["AG" + _rowNumStr].Value = item.rCompCName_ExpDtl;    //廳名
                        _ws.Cells["AH" + _rowNumStr].Value = item.rCurrCode_ExpDtl;     //貨幣
                        _ws.Cells["AI" + _rowNumStr].Value = item.rTypeDesc_ExpDtl;     //類別
                        _ws.Cells["AJ" + _rowNumStr].Value = item.rAmount_ExpDtl;       //金額
                                                                                        //相關戶口類別
                        _ws.Cells["AK" + _rowNumStr].Value = item.rCardType_Dtl;
                        _ws.Cells["AL" + _rowNumStr].Value = item.rCardCode_Display_Dtl;
                        _ws.Cells["AM" + _rowNumStr].Value = item.rCurrCode;
                        _ws.Cells["AN" + _rowNumStr].Value = item.rCardAmt_Dtl;
                        //即出咭轉帳交易
                        _ws.Cells["AO" + _rowNumStr].Value = item.rTxFrCompCName_Dtl;
                        _ws.Cells["AP" + _rowNumStr].Value = item.rTxAmt_Dtl;
                        //}

                        /*
                        // Details
                        if (item.rSettleRID_Dtl != null) {
                            _ws.Cells["X" + _rowNumStr].Value = item.rRollCompCName_Dtl;
                            _ws.Cells["Y" + _rowNumStr].Value = item.rRollAmt_Dtl;
                            _ws.Cells["Z" + _rowNumStr].Value = item.rCommission_Dtl;
                            _ws.Cells["AA" + _rowNumStr].Value = item.rBFDrink_Dtl;
                            _ws.Cells["AB" + _rowNumStr].Value = item.rBFExp_Dtl;
                            _ws.Cells["AC" + _rowNumStr].Value = item.rDrink_Dtl;
                            _ws.Cells["AD" + _rowNumStr].Value = item.rExp_Dtl;
                            _ws.Cells["AE" + _rowNumStr].Value = item.rExpCard_Dtl;
                            _ws.Cells["AF" + _rowNumStr].Value = item.rExpRemain_Dtl;
                        }
                        */
                        /*
                        // Settle Card Details
                        if (item.rCardType_Dtl != null) {
                            _ws.Cells["AG" + _rowNumStr].Value = item.rCardType_Dtl;
                            _ws.Cells["AH" + _rowNumStr].Value = item.rCardCode_Display_Dtl;
                            _ws.Cells["AI" + _rowNumStr].Value = item.rCurrCode;
                            _ws.Cells["AJ" + _rowNumStr].Value = item.rCardAmt_Dtl;
                        }
                        */
                        /*
                        // Instant Card Tranfer Details
                        if (item.rTxFrCompNo_Dtl != null) {
                            _ws.Cells["AK" + _rowNumStr].Value = item.rTxFrCompCName_Dtl;
                            _ws.Cells["AL" + _rowNumStr].Value = item.rTxAmt_Dtl;
                        }
                        */

                        //Style
                        _ws.Cells["J" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;

                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        }

                        //Others columns that > Z
                        _ws.Cells["AE" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["AE" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["AF" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["AF" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        _ws.Cells["AI" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["AI" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        _ws.Cells["AJ" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["AJ" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        _ws.Cells["AK" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["AK" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["AN" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["AN" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        _ws.Cells["AO" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Center;
                        _ws.Cells["AP" + _rowNumStr].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                        _ws.Cells["AP" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        _rowNum++;

                        // 比多一行分開每個交易
                        if (item.rKey == item.rMaxKey)
                            _rowNum++;

                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRowNum.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
