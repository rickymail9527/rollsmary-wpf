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
    /// 42.戶口SMS類型表
    ///   Export42SMSType
    /// </summary>
    public class ExRptSMSType : BaseExcelReport, IExcelReport {

        public ExRptSMSType(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string _pTel = "";
            if (__valCollect["pTel"] is string) _pTel = __valCollect["pTel"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            try {
                ReportInfo _info = new ReportInfo();
                List<GetRptSMSTypeResult> _RptSMSTypet = _info.GetRptSMSType(_pTel, pLineGrp, pIncludeInactiveAccount);
                string _templatePath = __currDirectory + "ExcelTemplate\\RptSMSType.xlsx"; // Server.MapPath("~/ExcelTemplate/RptSMSType.xlsx");
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                int _startRow = 5;
                _ws.Cells["M2"].Value += " " + __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _ws.Cells["L2"].Value = __compMainName;
                //*wcf start
                if (_RptSMSTypet.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    string _tmpTel = "";

                    foreach (var _i in _RptSMSTypet) {
                        if (_i.wTel != _tmpTel) {
                            _ws.Cells["A" + _rowNumStr].Value = _i.wTel;
                            _tmpTel = _i.wTel;
                        }
                        _ws.Cells["B" + _rowNumStr].Value = _i.wAgentCode_Display;
                        //_ws.Cells["B" + _rowNumStr].Value = _i.wAgentCode;
                        _ws.Cells["C" + _rowNumStr].Value = _i.wTelSMS_IOU;
                        _ws.Cells["D" + _rowNumStr].Value = _i.wTelSMS_IOU;
                        _ws.Cells["E" + _rowNumStr].Value = _i.wTelSMS_Roll;
                        _ws.Cells["F" + _rowNumStr].Value = _i.wTelSMS;
                        _ws.Cells["G" + _rowNumStr].Value = _i.wTelSMS;
                        _ws.Cells["H" + _rowNumStr].Value = _i.wTelSMS;
                        _ws.Cells["I" + _rowNumStr].Value = _i.wTelSMS;
                        _ws.Cells["J" + _rowNumStr].Value = _i.wTelSMS_Exp;
                        _ws.Cells["K" + _rowNumStr].Value = _i.wTelSMS;
                        _ws.Cells["L" + _rowNumStr].Value = _i.wTelSMS;
                        _ws.Cells["N" + _rowNumStr].Value = _i.wTelSMS_OpIntroducer;

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }
    }
}
