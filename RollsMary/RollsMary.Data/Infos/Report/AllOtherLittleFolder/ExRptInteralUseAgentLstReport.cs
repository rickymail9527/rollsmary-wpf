using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 73.報表--> 內部使用報表
    /// Export73UserEnquiryLog
    /// </summary>
    public class ExRptInteralUseAgentLstReport : BaseExcelReport, IExcelReport {

        public ExRptInteralUseAgentLstReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            //string pDatePeroid = "";
            try {
                //var counts = _spqGetRptCommissionResult.GroupBy(x => x.wDnAgentCodeIn)
                //.Select(g => g.Count());
                //counts = counts.OrderByDescending;

                string _templatePath = __currDirectory + "ExcelTemplate\\RptInternalUseAgentLst.xlsx"; // Server.MapPath("~/ExcelTemplate/RptInternalUseAgentLst.xlsx");
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                //*start wcf
                var rpt = new ReportInfo();
                List<GetRptInternalUseAgentLstResult> _vwEnqLog = rpt.GetRptInternalUseAgentLst();


                int _rowNum = 5;
                string _rowNumStr = _rowNum.ToString();
                _ws.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                if (_vwEnqLog.Count() > 0) {
                    foreach (var item in _vwEnqLog) {
                        //string _DateTime = item.wDateTime.ToString(ConstantString.STR_DATEMINUTE);
                        //_ws.Cells["A" + _rowNumStr].Value = item.wDateTime.ToString(ConstantString.STR_DATEMINUTE);
                        //if (item.wAgentCodeIn == "") {
                        //    //_ws.Cells["A" + _rowNumStr].Value = Lang.txtAll;
                        //    _ws.Cells["B" + _rowNumStr].Value = Lang.txtAll;
                        //}
                        //else {
                        _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["B" + _rowNumStr].Value = item.wCName;
                        //}

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A5"].Value = Lang.txtMsgNoRecord;
                }
                return ExportExcelStream(__excel);
                // * end wcf*/
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}