using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 37. 查數易 -> 會員卡消費 -> 報表
    ///  Export37RptCardExpense
    /// </summary>
    public class ExRptCardExpense : BaseExcelReport, IExcelReport {

        public ExRptCardExpense(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            //string strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&bCageCodeIn={2}&pCardCodeIn={3}&pExpGroup={4}&pIncludeBFExp={5}&pYearMth={6}&pLineGrp={7}",
            //                           "rCardExpense", _data.wAgentCodeIn, "", _data.wCardCodeIn, "UO", "N", yearMth,AcsShared.LoginInfo.wLineGrp);
            string pCardExpType = "";
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pCardCodeIn"] is string) pCardCodeIn = __valCollect["pCardCodeIn"].ToString();
            if (__valCollect["pExpGroup"] is string) pExpGroup = __valCollect["pExpGroup"].ToString();
            //  if (__valCollect["pIncludeBFExp"] is string) pIncludeBFExp = __valCollect["pIncludeBFExp"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pCardExpType"] is string) pCardExpType = __valCollect["pCardExpType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            string _template5Path = __currDirectory + "ExcelTemplate\\RptCardExpense.xlsx"; // Server.MapPath("~/ExcelTemplate/RptCardExpense.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start
                //GetVwExpTranByAgentCage
                List<GetExpTranByAgentCageResult> _lst = _info.GetVwExpTranByAgentCage(pAgentCodeIn, bCageCodeIn, pCardCodeIn, pExpGroup, pCardExpType, pYearMth, pLineGrp).ToList();
                if (!__isMacauTime && _lst.Count() > 0) {
                    foreach (GetExpTranByAgentCageResult _rec in _lst) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }
                    }
                }

                __excel.LoadXlsx(_template5Path, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //卡消費
                _ws.Cells["A1"].Value = __compGroupName + Lang.txtCardExp;
                _ws.Cells["B2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["G2"].Value = __compMainName;
                int startRow = 4;

                if (_lst.Count() > 0) {
                    string _rowId = "";
                    foreach (var item in _lst) {
                        _rowId = startRow.ToString();
                        _ws.Cells["A" + _rowId].Value = item.wCurDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["B" + _rowId].Value = item.wCompCName;
                        _ws.Cells["C" + _rowId].Value = item.wCustName;
                        _ws.Cells["D" + _rowId].Value = item.wShopName;
                        _ws.Cells["E" + _rowId].Value = item.wAmount;
                        _ws.Cells["F" + _rowId].Value = item.wAmountHKD; //2018 - 02 - 24 R#44410,OP#14782 [BTM API]AgentCard加消費貨幣和金額參數 (Branch:TeamB-MemberShip)
                        _ws.Cells["G" + _rowId].Value = item.wRemark;
                        _ws.Cells["H" + _rowId].Value = item.wExpType;
                        startRow++;
                    }
                    var Total = _lst.Sum(p => p.wAmount);
                    var TotalHKD = _lst.Sum(p => p.wAmountHKD);
                    _ws.Cells["D" + startRow.ToString()].Value = Lang.txtTotal;
                    _ws.Cells["E" + startRow.ToString()].Value = Total;
                    _ws.Cells["F" + startRow.ToString()].Value = TotalHKD;//2018-02-24 R#44410,OP#14782 [BTM API]AgentCard加消費貨幣和金額參數 (Branch:TeamB-MemberShip)
                    for (int i = 0; i < 8; i++) {
                        _ws.Cells[startRow - 1, i].Style.FillPattern.SetSolid(Color.LightGray);
                    }
                }
                else {
                    _ws.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                //if (pIsReturnStream)
                return ExportExcelStream(__excel);
                //else
                // ExportExcel(__excel);
                // * end wcf*/
            }
            catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}