using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 73.報表-->User Enquiry Record Log (enquiry which agent)
    /// Export73UserEnquiryLog
    /// </summary>
    public class ExRptUserEnquiryLog : BaseExcelReport, IExcelReport {

        public ExRptUserEnquiryLog(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            //string pDatePeroid = "";
            try {
                //var counts = _spqGetRptCommissionResult.GroupBy(x => x.wDnAgentCodeIn)
                //.Select(g => g.Count());
                //counts = counts.OrderByDescending;

                string _templatePath = __currDirectory + "ExcelTemplate\\RptUserEnquiryLog.xlsx"; // Server.MapPath("~/ExcelTemplate/RptUserEnquiryLog.xlsx");
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                string _AgentCodeIn = "";
                string _pUsrID = "";
                string _pUsrName = "";
                DateTime _pFDateTime = __localDateTimeNow;
                DateTime _pTDateTime = __localDateTimeNow;

                if (__valCollect["pAgentCodeIn"] is string) _AgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
                if (__valCollect["pFDate"] is string) DateTime.TryParse(__valCollect["pFDate"].ToString(), out _pFDateTime);
                if (__valCollect["pTDate"] is string) DateTime.TryParse(__valCollect["pTDate"].ToString(), out _pTDateTime);
                if (__valCollect["pUsrID"] is string) _pUsrID = __valCollect["pUsrID"].ToString();
                if (__valCollect["pUsrName"] is string) _pUsrName = __valCollect["pUsrName"].ToString();
                if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
                if (!__isMacauTime) {
                    pFDate = ((DateTime)pFDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pFDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pFDate)) ? 1 : 0);
                    pTDate = ((DateTime)pTDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)pTDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)pTDate)) ? 1 : 0);
                }
                //*start wcf
                var rpt = new ReportInfo();
                List<GetRptUserEnquiryLogResult> _vwEnqLog = rpt.GetUserEnquiryLog(_AgentCodeIn, _pFDateTime, _pTDateTime, _pUsrID, _pUsrName, pLineGrp);
                if (!__isMacauTime && _vwEnqLog.Count() > 0) {
                    foreach (var _rec in _vwEnqLog) {
                        if (_rec.wDateTime != null) {
                            _rec.wDateTime = ((DateTime)_rec.wDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wDateTime)) ? 1 : 0);
                        }
                    }
                }

                int _rowNum = 5;
                string _rowNumStr = _rowNum.ToString();
                if (_vwEnqLog.Count() > 0) {
                    _ws.Cells["K2"].Value = _pFDateTime.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["K3"].Value = _pTDateTime.ToString(ConstantString.STR_DATEMINUTE);

                    foreach (var item in _vwEnqLog) {
                        //string _DateTime = item.wDateTime.ToString(ConstantString.STR_DATEMINUTE);
                        //_ws.Cells["A" + _rowNumStr].Value = item.wDateTime.ToString(ConstantString.STR_DATEMINUTE);
                        //if (item.wAgentCodeIn == "") {
                        //    //_ws.Cells["A" + _rowNumStr].Value = Lang.txtAll;
                        //    _ws.Cells["B" + _rowNumStr].Value = Lang.txtAll;
                        //}
                        //else {
                        _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentName;
                        //}
                        _ws.Cells["C" + _rowNumStr].Value = item.wPageName;
                        if (item.wComputerName != "0") {
                            _ws.Cells["D" + _rowNumStr].Value = item.wComputerName;
                        }
                        _ws.Cells["E" + _rowNumStr].Value = item.wMacAddress;
                        _ws.Cells["F" + _rowNumStr].Value = item.wAction;
                        _ws.Cells["G" + _rowNumStr].Value = item.wImgType;
                        //_ws.Cells["G" + _rowNumStr].Value = item.wDateTime.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["H" + _rowNumStr].Value = item.wDateTime;
                        _ws.Cells["I" + _rowNumStr].Value = item.wCompName;
                        _ws.Cells["J" + _rowNumStr].Value = item.wUsrId;
                        _ws.Cells["K" + _rowNumStr].Value = item.wUsrName;
                        _ws.Cells["L" + _rowNumStr].Value = item.wDeptName;
                        _ws.Cells["M" + _rowNumStr].Value = item.wLineGrp;
                        _ws.Cells["N" + _rowNumStr].Value = item.wActionDesc;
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