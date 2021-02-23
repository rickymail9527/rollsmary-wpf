using GemBox.Spreadsheet;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Specialized;
using System.IO;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptTelebetTranTransferFundSCMV3 : BaseExcelReport, IExcelReport {
        public ExRptTelebetTranTransferFundSCMV3(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            int pTelbTranVer = 0;

            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pTelbTranVer"] is string) int.TryParse(__valCollect["pTelbTranVer"], out pTelbTranVer);

            var _xlsx = "RptTelebetTranTransferFundSCMV3.xlsx";
            var _path = Path.Combine(__currDirectory + "ExcelTemplate", _xlsx);

            if (!File.Exists(_path))
                throw new FileNotFoundException($"The template file {_xlsx} doesn't find.");

            return this.ExportExcelReport(_path, pFDate, pTDate, pTelbTranVer);
        }

        private byte[] ExportExcelReport(string pTemplatePath, DateTime? pFDate, DateTime? pTDate, int pTelbTranVer) {
            string sTelbTranVerName = Lang.txtAll;
            //if (pTelbTranVer == 1) {
            //    sTelbTranVerName = Lang.txtTelbTranVer_v1;
            //} else if (pTelbTranVer == 2) {
            //    sTelbTranVerName = Lang.txtTelbTranVer_v2;
            //}

            //var _info = new ReportInfo();
            //var _lst = _info.GetRptTelebetTranTransferFund(pFDate, pTDate, pTelbTranVer);
            //if (_lst?.Count > 0) {
            //    using (var _tempMS = new MemoryStream(File.ReadAllBytes(pTemplatePath))) {
            //        var _excel = ExcelFile.Load(_tempMS, LoadOptions.XlsxDefault);
            //        var _ws = _excel.Worksheets[0];
            //        string _date = "";
            //        if (pFDate != null) _date = Lang.txtFr + " " + pFDate.Value.ToString(ConstantString.STR_DATEMINUTE);
            //        if (pTDate != null) _date = _date + " " + Lang.txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
            //        _ws.Rows[1].Cells["C"].Value = _date;
            //        _ws.Rows[1].Cells["K"].Value = __compMainName;
            //        _ws.Rows[2].Cells["K"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            //        _ws.Rows[1].Cells["G"].Value = sTelbTranVerName;

            //        var _row = 3;
            //        string _action = "點數轉移";
            //        foreach (var item in _lst.OrderBy(item => item.RefRID)) {
            //            _row++;
            //            _ws.Rows[_row].Cells["A"].Value = item.CrtTimestamp;
            //            _ws.Rows[_row].Cells["B"].Value = item.AgentCode_Display;
            //            _ws.Rows[_row].Cells["C"].Value = item.AgentCName;
            //            _ws.Rows[_row].Cells["D"].Value = _action;
            //            _ws.Rows[_row].Cells["E"].Value = item.TelbCustomerNumID;
            //            _ws.Rows[_row].Cells["F"].Value = item.CurrCode;
            //            _ws.Rows[_row].Cells["G"].Value = item.Amount;
            //            _ws.Rows[_row].Cells["H"].Value = item.FromTelbTranVerName;
            //            _ws.Rows[_row].Cells["I"].Value = item.FromAdmissionID;
            //            _ws.Rows[_row].Cells["J"].Value = item.ToTelbTranVerName;
            //            _ws.Rows[_row].Cells["K"].Value = item.ToAdmissionID;
            //            _ws.Rows[_row].Cells["L"].Value = item.UpdByCName;

            //            _ws.Rows[_row].Cells["G"].Style.HorizontalAlignment = HorizontalAlignmentStyle.Right;
            //            _ws.Rows[_row].Cells["G"].Style.NumberFormat = "#,##0;-#,##0";
            //            _ws.Rows[_row].Cells["I"].Style.NumberFormat = "###0";
            //            _ws.Rows[_row].Cells["K"].Style.NumberFormat = "###0";
            //        }

            //        using (var _ms = new MemoryStream()) {
            //            _excel.Save(_ms, SaveOptions.XlsxDefault);

            //            return _ms.ToArray();
            //        }
            //    }

            //}
            return null;
        }
    }
}
