using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 72. 存碼報表     //報表-->存碼報表
    ///Export72AtRptChipTran(pIsReturnStream);

    /// </summary>
    public class ExRptChipTran : BaseExcelReport, IExcelReport {

        public ExRptChipTran(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            //if (__valCollect["pFDate"] is string) DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            //if (__valCollect["pTDate"] is string) DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptChipTranTem.xlsx"; //Server.MapPath("~/ExcelTemplate/RptChipTranTemp.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                    // if (__wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Any())
                    //{
                    //    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Select(q => q.wCName).ToArray<string>());
                    //}
                }

                List<GetRptChipTranResult> _lst = _info.GetRptChipTran(pLineGrp, pCompNo, pAgentCodeIns, pType, pFDate, pTDate).ToList();
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //存單報表
                _ws.Cells["A1"].Value = __compGroupName + Lang.typeCAPITALTRANTMP_Report;
                _ws.Cells["B2"].Value = pCompaniesStr;
                int _startColumn = 0;
                int _startRow = 4;

                if (_lst.Count > 0) {
                    int _endRow = _startRow;

                    CellStyle __sumStyle = new CellStyle();
                    __sumStyle.Borders.SetBorders(MultipleBorders.Top, Color.Black, LineStyle.Thick);
                    __sumStyle.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    __sumStyle.FillPattern.SetSolid(Color.LightGray);
                    CellStyle __totalStyle = new CellStyle();
                    __totalStyle.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                    __totalStyle.FillPattern.SetSolid(Color.LightGray);
                    var query = (from t in _lst
                                 group t by new { t.wAgentCode, t.wCompanyCName }
                                     into grp
                                     select new {
                                         grp.Key.wAgentCode,
                                         grp.Key.wCompanyCName,
                                         wTotalAmount = grp.Sum(t => t.wPrintCashChip),
                                         wTotaldue = grp.Sum(t => t.wTotSetAmt_Cash),
                                         rowcount = grp.Count()
                                     });
                    foreach (var agent in _lst.OrderBy(x => x.wAgentCode).Select(x => new { x.wAgentCode, x.wAgentCName }).Distinct()) {
                        _ws.Cells[_startRow++, _startColumn].Value = String.Format(Lang.typeAGENT_Core + ":{0} ({1})", agent.wAgentCode, agent.wAgentCName);
                        DataTable dt = new DataTable();
                        dt.Columns.Add(Lang.wDate, typeof(DateTime));
                        dt.Columns.Add(Lang.txtCompName, typeof(string));
                        dt.Columns.Add(DbLang.wRefNo, typeof(string));
                        dt.Columns.Add(DbLang.wAmount + "(" + Lang.global_txtTenk + ")", typeof(decimal));
                        dt.Columns.Add(Lang.txtBalAmount + "(" + Lang.global_txtTenk + ")", typeof(decimal));
                        dt.Columns.Add(Lang.wAuOtherRemark, typeof(string));
                        var _listByAgent = _lst.Where(x => x.wAgentCode == agent.wAgentCode).OrderBy(x => x.wCompanyCName).ThenBy(x => x.wCurDateTime);

                        foreach (var item in _listByAgent) {
                            dt.Rows.Add(item.wCurDateTime, item.wCompanyCName, item.wRefNo, item.wPrintCashChip, item.wTotSetAmt_Cash / 10000, item.wRemark);
                        }
                        _ws.InsertDataTable(dt, _startRow, _startColumn, false);
                        List<int> sumRows = new List<int>();
                        foreach (var item in query.Where(x => x.wAgentCode == agent.wAgentCode).OrderBy(x => x.wCompanyCName)) {
                            _ws.Rows[_startRow + item.rowcount].InsertEmpty(1);
                            ExcelRow _empty = _ws.Rows[_startRow + item.rowcount];
                            _empty.Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
                            _empty.Cells["C"].Value = Lang.txtCompTotalAmt;
                            _endRow = _startRow + item.rowcount;
                            _empty.Cells["D"].Formula = String.Format("=SUM(D{0}:D{1})", _startRow + 1, _endRow);
                            _empty.Cells["E"].Formula = String.Format("=SUM(E{0}:E{1})", _startRow + 1, _endRow);
                            sumRows.Add(_endRow);
                            _empty.Cells["C"].Style = _empty.Cells["D"].Style = _empty.Cells["E"].Style = __sumStyle;
                            _startRow += item.rowcount + 1;
                        }
                        ExcelRow __total = _ws.Rows[_startRow];
                        __total.Cells["C"].Value = Lang.txtCompTotalAmt;
                        __total.Cells["D"].Formula = String.Format("=SUM({0})", String.Join(",", sumRows.Select(x => String.Format("D{0}", x + 1)).ToArray()));
                        __total.Cells["E"].Formula = String.Format("=SUM({0})", String.Join(",", sumRows.Select(x => String.Format("E{0}", x + 1)).ToArray()));
                        __total.Cells["C"].Style = __total.Cells["D"].Style = __total.Cells["E"].Style = __totalStyle;
                        _startRow++;
                    }
                }
                else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
            }
            catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);// SysUtil.WriteEvtLog("error", "ExcelExport-ExportAtRptChipTran excel", ex);
            }

            return __streamArr;
        }
    }
}