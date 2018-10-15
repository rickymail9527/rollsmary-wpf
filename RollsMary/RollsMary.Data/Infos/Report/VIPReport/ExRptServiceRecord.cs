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
    ///  服務記錄報表 (rpt link)
    ///  
    /// </summary>
    public class ExRptServiceRecord : BaseExcelReport, IExcelReport {

        public ExRptServiceRecord(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {


            if (__valCollect["pFromDate"] is string) pFDate = Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pFromDate"]).ToString(ConstantString.STR_DATE));
            if (__valCollect["pToDate"] is string) pTDate = Utils.StringToDateTime(Convert.ToDateTime(__valCollect["pToDate"]).ToString(ConstantString.STR_DATE));
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pUsrId"] is string) int.TryParse(__valCollect["pUsrId"].ToString(), out pUsrRid);
            if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();



            string _templatePath = __currDirectory + "ExcelTemplate\\RptServiceRecord.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start
                List<GetRptVIPServiceRecordListResult> _lst = new List<GetRptVIPServiceRecordListResult>();

                _lst = _info.GetRptVIPServiceRecordList(pFDate, pTDate, pAgentCodeIn, pUsrRid, pStatus).ToList<GetRptVIPServiceRecordListResult>();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["C2"].Value = pFDate.GetValueOrDefault().ToString("yyyy-MM-dd") + " - " + pTDate.GetValueOrDefault().ToString("yyyy-MM-dd");
                _ws.Cells["F2"].Value = __compMainName;
                _ws.Cells["J2"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm");

                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    int _i = 0;
                    foreach (var item in _lst.GroupBy(a => a.RowID).Select(g => g.OrderByDescending(c => c.dtl_wUpdDt).FirstOrDefault()).ToList()) {
                        _i++;

                        _ws.Cells["A" + _rowNumStr].Value = item.RowID.ToString();
                        _ws.Cells["B" + _rowNumStr].Value = item.wCurDateTime.Value.ToString("yyyy-MM-dd"); ;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["E" + _rowNumStr].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(s => s.Key == item.wAgentIdentity).Select(s => s.Title).FirstOrDefault() ?? "";
                        _ws.Cells["F" + _rowNumStr].Value = item.wAgentLabel;
                        _ws.Cells["G" + _rowNumStr].Value = item.wTouchTypeTitle;
                        _ws.Cells["H" + _rowNumStr].Value = item.wSerCatTitle;
                        _ws.Cells["I" + _rowNumStr].Value = item.wSerSubCatTitle;
                        _ws.Cells["J" + _rowNumStr].Value = item.wCompName;
                        _ws.Cells["K" + _rowNumStr].Value = item.wIsCrossBorder == 'Y' ? "是" : "否";
                        _ws.Cells["L" + _rowNumStr].Value = item.wRemark;
                        _ws.Cells["M" + _rowNumStr].Value = item.wUsrName;
                        _ws.Cells["N" + _rowNumStr].Value = item.wServStatusTitle;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    _ws = __excel.Worksheets[1];

                    _i = 0;
                    _startRow = 2;
                    _rowNum = _startRow;
                    _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst) {
                        _i++;
                        _ws.Cells["A" + _rowNumStr].Value = item.dtl_wVIPServiceRid.ToString();
                        _ws.Cells["B" + _rowNumStr].Value = item.dtl_wUpdDt.Value.ToString("yyyy-MM-dd");
                        _ws.Cells["C" + _rowNumStr].Value = item.dtl_wUpdDt.Value.ToString("HH:mm:ss");
                        _ws.Cells["D" + _rowNumStr].Value = item.dtl_wAuditLog.ToString();
                        _ws.Cells["E" + _rowNumStr].Value = item.dtl_wUpdBy.ToString();

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}