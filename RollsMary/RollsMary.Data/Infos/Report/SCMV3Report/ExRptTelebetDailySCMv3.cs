using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Data.Infos.Report {
    public class ExRptTelebetDailySCMv3 : BaseExcelReport, IExcelReport {

        public ExRptTelebetDailySCMv3(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            int pTelbTranVer = 0;
            string sTelbTranVerName = Lang.txtAll;

            //if (__valCollect["pDate"] is string) pDate = (DateTime)Utils.StringToDateTime(__valCollect["pDate"].ToString());
            //if (__valCollect["pTelbTranVer"] is string) int.TryParse(__valCollect["pTelbTranVer"].ToString(), out pTelbTranVer);
            //if (pTelbTranVer == 1) {
            //    sTelbTranVerName = Lang.txtTelbTranVer_v1;
            //} else if (pTelbTranVer == 2) {
            //    sTelbTranVerName = Lang.txtTelbTranVer_v2;
            //}

            //string _templatePath = __currDirectory + "ExcelTemplate\\RptReTelebtDailySCMv3.xlsx";

            //try {
            //    ReportInfo _info = new ReportInfo();

            //    __excel = ExcelFile.Load(_templatePath);
            //    ExcelFile __excel2 = ExcelFile.Load(_templatePath);
            //    ExcelFile __excel3 = ExcelFile.Load(_templatePath);

            //    var _Task_Date = Task.Run(() => _info.GetRptTelebetDailyInfo(pDate, 'N', 'N', pTelbTranVer).ToList());
            //    var _Task_Month = Task.Run(() => _info.GetRptTelebetDailyInfo(pDate, 'Y', 'N', pTelbTranVer).ToList());
            //    var _Task_All = Task.Run(() => _info.GetRptTelebetDailyInfo(pDate, 'N', 'Y', pTelbTranVer).ToList());

            //    Task.WaitAll(_Task_Date, _Task_Month, _Task_All);

            //    List<GetRptTelebetDailyInfoResult> LstDateInfo = _Task_Date.Result;
            //    List<GetRptTelebetDailyInfoResult> LstMonthInfo = _Task_Month.Result;
            //    List<GetRptTelebetDailyInfoResult> LstAllInfo = _Task_All.Result;

            //    string _printCompStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, __compMainNo, StatusType.ALL);

            //    var _Task_Sheet1 = Task.Run(() => GenData(LstDateInfo, __excel.Worksheets[0], _printCompStr, sTelbTranVerName));
            //    var _Task_Sheet2 = Task.Run(() => GenData(LstMonthInfo, __excel.Worksheets[1], _printCompStr, sTelbTranVerName));
            //    var _Task_Sheet3 = Task.Run(() => GenData(LstAllInfo, __excel.Worksheets[2], _printCompStr, sTelbTranVerName));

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

        //private void GenData(List<GetRptTelebetDailyInfoResult> _dataLst, ExcelWorksheet _ws, string _printCompStr, string _pTelbTranVerStr) {

        //    _ws.Cells["C2"].Value = pDate.ToString(ConstantString.STR_DATE);
        //    _ws.Cells["G2"].Value = _pTelbTranVerStr;
        //    _ws.Cells["J2"].Value = _printCompStr;
        //    _ws.Cells["J3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

        //    int _startRow = 5;

        //    if (_dataLst.Count > 0 && _dataLst != null) {
        //        foreach (GetRptTelebetDailyInfoResult _data in _dataLst) {
        //            _ws.Cells["A" + _startRow].Value = _data.AdmissionID;
        //            _ws.Cells["B" + _startRow].Value = _data.TelbCustomerID;
        //            _ws.Cells["C" + _startRow].Value = _data.CurrCode;
        //            _ws.Cells["D" + _startRow].Value = _data.TelbTranVerName;
        //            _ws.Cells["E" + _startRow].Value = FormatAmount(_data.CapitalSum);
        //            _ws.Cells["F" + _startRow].Value = FormatAmount(_data.RollingSum);
        //            _ws.Cells["G" + _startRow].Value = FormatAmount(_data.WinLossSum);
        //            _ws.Cells["H" + _startRow].Value = FormatAmount(_data.WithdrawalCapitalSum);
        //            _ws.Cells["I" + _startRow].Value = FormatAmount(_data.WithdrawalWinSum);
        //            _ws.Cells["J" + _startRow].Value = FormatAmount(_data.Tips);
        //            _ws.Cells["K" + _startRow].Value = FormatAmount(_data.TableCheckOutAmtSum);
        //            _ws.Cells["L" + _startRow].Value = _data.BPlayRatio;
        //            _ws.Cells["M" + _startRow].Value = _data.BPlayRefNo;
        //            _ws.Cells["N" + _startRow].Value = _data.IsExit == "Y" ? Lang.wStatusOperateExit : Lang.txtNotExit;

        //            _startRow++;
        //        }
        //    } else {
        //        _ws.Cells["A" + _startRow].Value = Lang.global_msgNoRecord;
        //    }
        //}

        private decimal FormatAmount(decimal? pValue) {

            decimal _rtn = 0;
            if (pValue != null)
                _rtn = pValue.Value / 10000;
            return _rtn;
        }
    }
}
