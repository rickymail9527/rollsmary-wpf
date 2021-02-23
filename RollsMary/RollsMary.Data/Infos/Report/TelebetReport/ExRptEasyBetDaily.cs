using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Data.Infos.Report {
    public class ExRptEasyBetDaily : BaseExcelReport, IExcelReport {

        public ExRptEasyBetDaily(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            if (__valCollect["pDate"] is string) pDate = (DateTime)Utils.StringToDateTime(__valCollect["pDate"].ToString());

            string _templatePath = __currDirectory + "ExcelTemplate\\RptReTelebtDailyRpt.xlsx";

            //try {
            //    ReportInfo _info = new ReportInfo();

            //    __excel = ExcelFile.Load(_templatePath);
            //    ExcelFile __excel2 = ExcelFile.Load(_templatePath);
            //    ExcelFile __excel3 = ExcelFile.Load(_templatePath);

            //    var _Task_Date = Task.Run(() => _info.GetRptEasyBetDailyInfo(pDate, 'N', 'N').ToList());
            //    var _Task_Month = Task.Run(() => _info.GetRptEasyBetDailyInfo(pDate, 'Y', 'N').ToList());
            //    var _Task_All = Task.Run(() => _info.GetRptEasyBetDailyInfo(pDate, 'N', 'Y').ToList());

            //    Task.WaitAll(_Task_Date, _Task_Month, _Task_All);

            //    List<GetRptEasyBetDailyInfoResult> LstDateInfo = _Task_Date.Result;
            //    List<GetRptEasyBetDailyInfoResult> LstMonthInfo = _Task_Month.Result;
            //    List<GetRptEasyBetDailyInfoResult> LstAllInfo = _Task_All.Result;

            //    string _printCompStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, __compMainNo, StatusType.ALL);

            //    var _Task_Sheet1 = Task.Run(() => GenData(LstDateInfo, __excel.Worksheets[0], _printCompStr));
            //    var _Task_Sheet2 = Task.Run(() => GenData(LstMonthInfo, __excel.Worksheets[1], _printCompStr));
            //    var _Task_Sheet3 = Task.Run(() => GenData(LstAllInfo, __excel.Worksheets[2], _printCompStr));

            //    __excel.Worksheets[0].Name = pDate.ToString(ConstantString.STR_DATE);
            //    __excel.Worksheets[1].Name = Lang.txtCurrentMonth + Lang.txtCutoff + pDate.ToString(ConstantString.STR_DATE);
            //    __excel.Worksheets[2].Name = Lang.txtAccumulate;

            //    Task.WaitAll(_Task_Sheet1, _Task_Sheet2, _Task_Sheet3);

            //    return ExportExcelStream(__excel);
            //} catch (Exception ex) {
            //    AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            //}
            return __streamArr;
        }

        private void GenData(List<GetRptEasyBetDailyInfoResult> _dataLst, ExcelWorksheet _ws, string _printCompStr) {

            _ws.Cells["C2"].Value = pDate.ToString(ConstantString.STR_DATE);
            _ws.Cells["J2"].Value = _printCompStr;
            _ws.Cells["J3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

            int _startRow = 5;

            if (_dataLst.Count > 0 && _dataLst != null) {
                foreach (GetRptEasyBetDailyInfoResult _data in _dataLst) {
                    _ws.Cells["A" + _startRow].Value = _data.wSessionID;
                    _ws.Cells["B" + _startRow].Value = _data.wTelbCustomerID;
                    _ws.Cells["C" + _startRow].Value = _data.wCurrCode;
                    _ws.Cells["D" + _startRow].Value = _data.wAllBetCnt;
                    _ws.Cells["E" + _startRow].Value = FormatAmount(_data.wCapitalSum);
                    _ws.Cells["F" + _startRow].Value = FormatAmount(_data.wRollingSum);
                    _ws.Cells["G" + _startRow].Value = FormatAmount(_data.wWinLossSum);
                    _ws.Cells["H" + _startRow].Value = FormatAmount(_data.wWithdrawal_CapitalSum);
                    _ws.Cells["I" + _startRow].Value = FormatAmount(_data.wWithdrawal_WinSum);
                    _ws.Cells["J" + _startRow].Value = FormatAmount(_data.wTableCheckOutAmt);
                    _ws.Cells["K" + _startRow].Value = _data.wBPlayRatio;
                    _ws.Cells["L" + _startRow].Value = _data.wBplayRatioHold;
                    _ws.Cells["M" + _startRow].Value = _data.wIsExit == "Y" ? Lang.wStatusOperateExit : Lang.txtNotExit;

                    _startRow++;
                }
            } else {
                _ws.Cells["A" + _startRow].Value = Lang.global_msgNoRecord;
            }
        }

        private decimal FormatAmount(decimal? pValue) {

            decimal _rtn = 0;
            if (pValue != null)
                _rtn = pValue.Value / 10000;
            return _rtn;
        }
    }
}
