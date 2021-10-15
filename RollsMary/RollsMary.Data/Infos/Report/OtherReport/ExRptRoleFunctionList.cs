using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report.Store {

    /// <summary>
    ///  權限管理->報表
    ///  ExportRptRoleFunctionList
    /// </summary>
    public class ExRptRoleFunctionList : BaseExcelReport, IExcelReport {

        public ExRptRoleFunctionList(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pRoleCd = "";
            string pTitle = "";

            if (__valCollect["pRoleCd"] is string) pRoleCd = __valCollect["pRoleCd"].ToString();
            if (__valCollect["pTitle"] is string) pTitle = __valCollect["pTitle"].ToString();
            string _templatePath = __currDirectory + "ExcelTemplate\\RptRoleDtlTemp.xlsx";// Server.MapPath("~/ExcelTemplate/RptCapitalTranTemp.xlsx");
            ReportInfo _info = new ReportInfo();

            try {

                List<GetRptRoleFunctionList_ByRoleCdResult> _lst = _info.GetRptRoleFunctionList_ByRoleCd(pRoleCd, pTitle).ToList();


                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //權限管理表
                _ws.Cells["B2"].Value = pRoleCd;
                _ws.Cells["B3"].Value = pTitle;
                _ws.Cells["H2"].Value = __compMainName;
                _ws.Cells["H3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                if (_lst.Count == 0) {
                    _ws.Cells["A5"].Value = Lang.txtMsgNoRecord;
                }


                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        _ws.Cells["A" + _rowNumStr].Value = (item.wParentCd =="" ) ? (item.wParentCd) : Func.GetFunctionCodeLang(item.wParentCd);
                        _ws.Cells["B" + _rowNumStr].Value = item.wFunctionCd;
                        _ws.Cells["C" + _rowNumStr].Value = (item.wFunctionCd == "") ? (item.wFunctionCd): Func.GetFunctionCodeLang(item.wFunctionCd);
                        _ws.Cells["D" + _rowNumStr].Value = item.VIEW;
                        _ws.Cells["E" + _rowNumStr].Value = item.MENU;
                        _ws.Cells["F" + _rowNumStr].Value = item.SEARCH;
                        _ws.Cells["G" + _rowNumStr].Value = item.INSERT;
                        _ws.Cells["H" + _rowNumStr].Value = item.UPDATE;
                        _ws.Cells["I" + _rowNumStr].Value = item.DELETE;
                        _ws.Cells["J" + _rowNumStr].Value = item.PRINT;
                        _ws.Cells["K" + _rowNumStr].Value = item.EXPORT;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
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
