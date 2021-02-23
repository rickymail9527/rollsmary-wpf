using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// OP#20213 Feature  [好e投] 結餘點報表
    /// </summary>
    public class ExRtpTelebWalletTranRemainAmount : BaseExcelReport, IExcelReport {
        public ExRtpTelebWalletTranRemainAmount(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }
        public byte[] ExportExcelReport() {

            /*戶口: pAgentCodeIn={0}&pAgentCode={1}
                貨幣: pCurrCode={0}
               佔成: pRatio={0}              
               
                */
            decimal? _pRatio = null;
            string _pRatioStr = string.Empty;
            pAgentCodeIn = __valCollect["pAgentCodeIn"];
            pAgentCode = __valCollect["pAgentCode"];
            if (__valCollect["pCurrCode"] is string) pCurrCode = __valCollect["pCurrCode"].ToString();
            if (__valCollect["pRatio"] is string) _pRatioStr = __valCollect["pRatio"].ToString();
            //try {
            //    if (!string.IsNullOrEmpty(_pRatioStr)) {
            //        _pRatio = decimal.Parse(_pRatioStr);
            //    }
            //    string _templatePath = __currDirectory + "ExcelTemplate\\RptTelebetAgentWalletRemainAmount.xlsx";

            //    ReportInfo _rptInfo = new ReportInfo();

            //    List<GetRptTelebetAgentWalletRemainAmountResult> _lst = _rptInfo.GetRptTelebetAgentWalletRemainAmount(pAgentCodeIn, pCurrCode, _pRatio, __compLineGrp);

            //    __excel = ExcelFile.Load(_templatePath);
            //    ExcelWorksheet _ws = __excel.Worksheets[0];

            //    _ws.Cells["A1"].Value = Lang.typeRTELEBWALLETTRAN_REMAINAMOUNT_RPT_Report;
            //    _ws.Cells["B2"].Value = string.IsNullOrEmpty(pAgentCodeIn) ? Lang.txtAll : pAgentCode;
            //    _ws.Cells["B3"].Value = string.IsNullOrEmpty(pCurrCode) ? Lang.txtAll : pCurrCode;
            //    _ws.Cells["B4"].Value = (_pRatio == null || _pRatio == -1) ? Lang.txtAll : _pRatio.ToString();
            //    _ws.Cells["F3"].Value = __compMainName;
            //    _ws.Cells["F4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            //    if (_lst != null && _lst.Count > 0) {
            //        int _StartRow = 7;
            //        foreach (GetRptTelebetAgentWalletRemainAmountResult _item in _lst) {

            //            _ws.Cells["A" + _StartRow].Value = _item.wAgentCode_Display;
            //            _ws.Cells["B" + _StartRow].Value = _item.wAgentCName;
            //            _ws.Cells["C" + _StartRow].Value = _item.wCurrCode;
            //            _ws.Cells["D" + _StartRow].Value = _item.wRatio.ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);
            //            _ws.Cells["E" + _StartRow].Value = _item.wRemainAmount.ToString(ConstantString.STR_AMT_FORMAT);
            //            _ws.Cells["E" + _StartRow].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            //            _StartRow++;
            //        }
            //    } else {
            //        _ws.Cells["B8"].Value = Lang.global_msgNoRecord;
            //    }
            //    return ExportExcelStream(__excel);


            //} catch (System.Exception _ex) {
            //    AcsUtils.ExcelRptLogAndThrowException(_ex.Message, _ex);
            //}
            return __streamArr;

        }
    }
}
