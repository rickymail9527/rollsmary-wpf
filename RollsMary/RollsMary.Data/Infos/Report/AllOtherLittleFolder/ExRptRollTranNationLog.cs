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
    /// 報表-->User Enquiry Record Log (enquiry which agent)
    /// ExRptRollTranNationLog
    /// </summary>
    public class ExRptRollTranNationLog : BaseExcelReport, IExcelReport {

        public ExRptRollTranNationLog(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            //string pDatePeroid = "";
            try {
                string _templatePath = __currDirectory + "ExcelTemplate\\RptRollingNationLog.xlsx"; // Server.MapPath("~/ExcelTemplate/RptUserEnquiryLog.xlsx");
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];


                string _pUsrID = "";
                DateTime _pFDateTime = __localDateTimeNow;
                DateTime _pTDateTime = __localDateTimeNow;

                if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
                if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
                if (__valCollect["pFDate"] is string) DateTime.TryParse(__valCollect["pFDate"].ToString(), out _pFDateTime);
                if (__valCollect["pTDate"] is string) DateTime.TryParse(__valCollect["pTDate"].ToString(), out _pTDateTime);
                if (__valCollect["pUsrID"] is string) _pUsrID = __valCollect["pUsrID"].ToString();


                var _info = new ReportInfo();
                var _rt = new RequestModels.Report.GetCageNameList_ByCageNoListRt();
                _rt.pCageCodeIn = pCageCodeIn;
                _rt.pLang = pLangCode;

                pCompaniesStr = _info.GetCageNameList_ByCageNoList(_rt).FirstOrDefault().CageName;

                //*start wcf

                List<GetRptRollingNationLogResult> _nationLog = _info.GetRptRollingNationLog(pCompanies, pCageCodeIn, _pFDateTime, _pTDateTime, _pUsrID);


                int _rowNum = 6;
                string _rowNumStr = _rowNum.ToString();
                if (_nationLog.Count() > 0) {
                    _ws.Cells["H3"].Value = __compGroupName;
                    _ws.Cells["B4"].Value = pCompaniesStr;
                    _ws.Cells["H4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    // _pTDateTime.ToString(ConstantString.STR_DATEMINUTE)

                    foreach (var item in _nationLog) {

                        _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["B" + _rowNumStr].Value = item.wCName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wCompCName;
                        _ws.Cells["D" + _rowNumStr].Value = item.wRollDateTime.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["E" + _rowNumStr].Value = item.wOperationDesc;
                        _ws.Cells["F" + _rowNumStr].Value = item.wLogDesc;
                        _ws.Cells["G" + _rowNumStr].Value = item.wUpdByCName;
                        _ws.Cells["H" + _rowNumStr].Value = item.wAuthByCName;
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A6"].Value = Lang.txtMsgNoRecord;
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