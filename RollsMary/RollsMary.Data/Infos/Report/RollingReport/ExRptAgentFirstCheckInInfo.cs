using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report.Rolling {

    /// <summary>
    /// 33.AgentFirstCheckInInfo
    /// Export33AgentFirstCheckInInfo
    /// </summary>
    public class ExRptAgentFirstCheckInInfo : BaseExcelReport, IExcelReport {

        public ExRptAgentFirstCheckInInfo(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            int _sBase = 10000;
            string _prevAgentCodeIn = "";
            string pShareGrp = "";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAmt"] is string) decimal.TryParse(__valCollect["pAmt"].ToString(), out pAmt);
            if (__valCollect["pShareGrp"] is string) pShareGrp = __valCollect["pShareGrp"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (pAmt > 0) pAmt = pAmt * _sBase;
            string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentFirstCheckInLst.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                List<GetRptAgentFirstCheckInInfoResult> _lst = new List<GetRptAgentFirstCheckInInfoResult>();

                _lst = _info.GetAgentFirstCheckInInfo(pAmt, pShareGrp, pAgentCodeIn, pFDate, pTDate, "A",pLineGrp).ToList<GetRptAgentFirstCheckInInfoResult>();
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetRptAgentFirstCheckInInfoResult _rec in _lst)
                    {
                        if (_rec.wInDateTime != null) {
                            _rec.wInDateTime = ((DateTime)_rec.wInDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wInDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wInDateTime)) ? 1 : 0);
                        }
                    }
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                _ws.PrintOptions.Portrait = false;
                //戶口開場資料查詢

                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGFIRCHECKININRPT_Report;
                _ws.Cells["B2"].Value = (pAmt / _sBase).ToString("#,##0.0###;-#,##0.0###") + Lang.global_txtTenk;
                _ws.Cells["B3"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["K3"].Value = __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["K2"].Value = __compMainName;
                int _startRow = 6;
                char[] _ALChars = "BCGHIJKL".ToCharArray();
                char[] _BGChars = "ABCDEFGHIJKL".ToCharArray();

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    int _i = 0;
                    foreach (var item in _lst) {
                        if (_prevAgentCodeIn != item.wAgentCodeIn) {
                            _i++;
                            foreach (char _c in _BGChars)
                                _ws.Cells[_c + _rowNumStr].Style.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thin);
                            if (item.wRecType == "H") {
                                _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode_Display;
                                _ws.Cells["B" + _rowNumStr].Value = item.wAgentCName;
                                _ws.Cells["C" + _rowNumStr].Value = item.wWinLoss / _sBase;
                                _ws.Cells["D" + _rowNumStr].Value = item.wCreditAmt / _sBase;
                                _ws.Cells["E" + _rowNumStr].Value = item.wMthOpenCnt ?? 0;
                                _ws.Cells["F" + _rowNumStr].Value = item.wTotOpenCnt ?? 0;
                                foreach (char _c in _BGChars)
                                    _ws.Cells[_c + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGray);
                            }
                            _prevAgentCodeIn = item.wAgentCodeIn;
                        }
                        //if (_i % 2 == 1)
                        //    foreach (char _c in _BGChars)
                        //        _ws.Cells[_c + _rowNumStr].Style.FillPattern.SetSolid(Color.LightGray);
                        if (item.wRecType == "H") {
                            //_ws.Cells["D" + _rowNumStr].Value = (item.wInDateTime == null) ? "" : ((DateTime)item.wInDateTime).ToString(ConstantString.STR_DATEMINUTE);
                            //_ws.Cells["E" + _rowNumStr].Value = item.wCapitalAmt / _sBase ?? 0;
                        }
                        else if (item.wRecType == "D") {
                            _ws.Cells["G" + _rowNumStr].Value = (item.wInDateTime == null) ? "" : ((DateTime)item.wInDateTime).ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["H" + _rowNumStr].Value = item.wCapitalAmt / _sBase ?? 0;
                            _ws.Cells["I" + _rowNumStr].Value = item.wRollRatio_I / _sBase ?? 0;
                            _ws.Cells["J" + _rowNumStr].Value = item.wRollRatio_CI / _sBase ?? 0;
                            _ws.Cells["K" + _rowNumStr].Value = item.wRollRatio_S / _sBase ?? 0;
                            _ws.Cells["L" + _rowNumStr].Value = item.wRollRatio_C / _sBase ?? 0;
                        }
                        foreach (char _c in _ALChars) {
                            _ws.Cells[_c + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        }
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }
                else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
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