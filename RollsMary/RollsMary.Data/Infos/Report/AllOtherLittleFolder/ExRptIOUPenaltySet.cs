using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 103.罰息設定報表
    /// RptIOUPenaltySet
    /// </summary>
    public class ExRptIOUPenaltySet : BaseExcelReport, IExcelReport {

        public ExRptIOUPenaltySet(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            //pLineGrp = LoginInfo.wLineGrp,
            //        pShareGroup = _spvm.wText1,
            //        pAgentCodeIn_Share = _spvm.UcAgentCodeVM.wAgentCodeIn ?? "",
            //        pAgentCodeIn = _spvm.UcAgentCodeVM2.wAgentCodeIn ?? "",
            //        pCompLocationGrp = _pCompLocationGrp
            string pShareGroup = string.Empty,
                   pAgentCodeIn_Share = string.Empty,
                   pCompLocationGrp = string.Empty;

            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShareGroup"] is string) pShareGroup = __valCollect["pShareGroup"].ToString();
            if (__valCollect["pAgentCodeIn_Share"] is string) pAgentCodeIn_Share = __valCollect["pAgentCodeIn_Share"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompLocationGrp"] is string) pCompLocationGrp = __valCollect["pCompLocationGrp"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptIOUPenaltySet.xlsx";// Server.MapPath("~/ExcelTemplate/RptRemittance.xlsx");

            try {
                //*wcf start
                var rpt = new ReportInfo();
                List<GetRptIOUPenaltySetResult> _lst = new List<GetRptIOUPenaltySetResult>();

                _lst = rpt.GetRptIOUPenaltySet(pLineGrp, pShareGroup, pAgentCodeIn_Share, pAgentCodeIn, pCompLocationGrp);
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (var _rec in _lst) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                    }
                }
                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                //else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
                else {
                    string _pCompaniesStr = rpt.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_pCompaniesStr != null) {
                        pCompaniesStr = _pCompaniesStr;
                    }
                }

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRIOUPENALTYSET_Report; //罰息設定報表
                _ws.Cells["B3"].Value = pCompaniesStr;
                _ws.Cells["B2"].Value = Lang.txtFr + " " + ((pFDate == null || pFDate.Equals(new DateTime(1900, 1, 1))) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null || pTDate.Equals(new DateTime(1900, 1, 1))) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["L3"].Value = Lang.txtPrintDate + ": " + __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["L2"].Value = Lang.txtPrintLocation + ": " + __compMainName;
                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _sBase = 10000;
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        string _wUpdDtStr = item.wUpdDt != null ? Convert.ToDateTime(item.wUpdDt).ToString(ConstantString.STR_DATETIME) : string.Empty;

                        _ws.Cells["A" + _rowNumStr].Value = item.wShareGroup;
                        _ws.Cells["A" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        //_ws.Cells["B" + _rowNumStr].Value = item.wCurDateTime.ToString("yyyy-MM-dd HH:mm ");
                        _ws.Cells["B" + _rowNumStr].Value = item.wShare;
                        _ws.Cells["B" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _ws.Cells["C" + _rowNumStr].Value = item.wShareCName;
                        _ws.Cells["C" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _ws.Cells["D" + _rowNumStr].Value = item.wCreditDay_Share;
                        _ws.Cells["D" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;

                        _ws.Cells["E" + _rowNumStr].Value = Convert.ToDouble(item.wPenaltyRate_Share).ToString(ConstantString.STR_DAY_FORMAT);
                        _ws.Cells["E" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _ws.Cells["F" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["F" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;

                        _ws.Cells["G" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["G" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _ws.Cells["H" + _rowNumStr].Value = item.wCreditDay;
                        _ws.Cells["H" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _ws.Cells["I" + _rowNumStr].Value = Convert.ToDouble(item.wPenaltyRate).ToString(ConstantString.STR_DAY_FORMAT);
                        _ws.Cells["I" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        //_ws.Cells["G" + _rowNumStr].Style.NumberFormat = "#,##0.####";
                        _ws.Cells["J" + _rowNumStr].Value = item.wRemark;
                        _ws.Cells["J" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        //_ws.Cells["H" + _rowNumStr].Style.NumberFormat = "#,##0.####";
                        _ws.Cells["K" + _rowNumStr].Value = _wUpdDtStr;
                        _ws.Cells["K" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;
                        _ws.Cells["L" + _rowNumStr].Value = item.wUserCName;
                        _ws.Cells["L" + _rowNumStr].Style.VerticalAlignment = VerticalAlignmentStyle.Center;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                    _ws.Columns[5].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
                    _ws.Columns[9].AutoFit(1, _ws.Rows[1], _ws.Rows[_ws.Rows.Count - 1]);
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
                //end wcf*/
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
