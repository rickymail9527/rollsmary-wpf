using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {    /// <summary>
                                           /// 106.AgentLock
                                           ///  Export106RptAgentLock
                                           /// </summary>
                                           ///

    public class ExRptAgentLock : BaseExcelReport, IExcelReport {

        public ExRptAgentLock(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pActionCode = "";
            bool pShowUsrId = true;
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pActionCode"] is string) pActionCode = __valCollect["pActionCode"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentLock.xlsx"; //Server.MapPath("~/ExcelTemplate/RptAgentLock.xlsx");

            try {
                //wcf start
                var rpt = new ReportInfo();
                List<GetRptAgentLockResult> Lst = new List<GetRptAgentLockResult>();

                Lst = rpt.GetRptAgentLockList(pCompNo, pFDate, pTDate, pActionCode, pLineGrp);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A2"].Value = _ws.Cells["A2"].Value.ToString()
                    .Replace("XXXX", pFDate.Value.Year.ToString())
                    .Replace("YY", pFDate.Value.Month.ToString())
                    .Replace("ZZ", pFDate.Value.Day.ToString())
                    .Replace("AAAA", pTDate.Value.Year.ToString())
                    .Replace("BB", pTDate.Value.Month.ToString())
                    .Replace("DD", pTDate.Value.Day.ToString())
                    .ToString();

                int _startRow = 4;

                if (Lst.Count > 0) {
                    foreach (var item in Lst.OrderBy(q => q.wUpdDt)) {
                        _ws.Cells["A" + _startRow].Value = (item.wUpdDt == null) ? "" : ((DateTime)item.wUpdDt).ToString(ConstantString.STR_DATETIME);
                        _ws.Cells["B" + _startRow].Value = item.wCompCName;
                        _ws.Cells["C" + _startRow].Value = item.wTitle;
                        _ws.Cells["D" + _startRow].Value = item.wAgentCode;
                        _ws.Cells["E" + _startRow].Value = item.wCName;
                        _ws.Cells["F" + _startRow].Value = pShowUsrId ? item.wUpdUsrId : item.wUpdByCName;
                        _ws.Cells["G" + _startRow].Value = pShowUsrId ? item.wAuthUsrId : item.wAuthCName;
                        _ws.Cells["H" + _startRow].Value = pShowUsrId ? item.wSkipAuthUsrId : item.wSkipAuthCName;
                        _ws.Cells["I" + _startRow].Value = item.wRemark;

                        _startRow++;
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);

                //*  end wcf*/
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}