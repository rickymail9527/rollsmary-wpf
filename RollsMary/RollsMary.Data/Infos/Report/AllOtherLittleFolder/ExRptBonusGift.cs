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
    /// 109.BonusGift
    ///  Export109RptBonusGift
    /// </summary>
    public class ExRptBonusGift : BaseExcelReport, IExcelReport {

        public ExRptBonusGift(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptBonusGift.xlsx"; // Server.MapPath("~/ExcelTemplate/RptBonusGift.xlsx");

            try {
                //wcf start
                var rpt = new ReportInfo();
                List<GetRptBonusGiftResult> Lst = new List<GetRptBonusGiftResult>();

                Lst = rpt.GetRptvwBonusGiftList(pFDate, pTDate, pAgentCodeIn, pCompNo, pType, pLineGrp);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                //_ws.Cells["A2"].Value = _ws.Cells["A2"].Value.ToString()
                //    .Replace("XXXX", pFDate.Value.Year.ToString())
                //    .Replace("YY", pFDate.Value.Month.ToString())
                //    .Replace("ZZ", pFDate.Value.Day.ToString())
                //    .Replace("AAAA", pTDate.Value.Year.ToString())
                //    .Replace("BB", pTDate.Value.Month.ToString())
                //    .Replace("DD", pTDate.Value.Day.ToString())
                //    .ToString();

                _ws.Cells["A2"].Value = Lang.txtDateOption + ": " + Lang.txtFr + " " + (pFDate == null ? "-" : (pFDate.Value.Year.ToString() + "-" + pFDate.Value.Month.ToString() + "-" + pFDate.Value.Day.ToString()))
                                        + " " + Lang.txtTo + " " + (pTDate == null ? "-" : (pTDate.Value.Year.ToString() + "-" + pTDate.Value.Month.ToString() + "-" + pTDate.Value.Day.ToString() + " "));

                int _startRow = 4;

                if (Lst.Count > 0) {
                    foreach (var item in Lst.OrderBy(q => q.wDate)) {
                        _ws.Cells["A" + _startRow].Value = ((DateTime)item.wDate).ToString(ConstantString.STR_DATE);
                        _ws.Cells["B" + _startRow].Value = item.wCompCName;
                        _ws.Cells["C" + _startRow].Value = item.wTitle;
                        _ws.Cells["D" + _startRow].Value = item.wAgentCode;
                        _ws.Cells["E" + _startRow].Value = item.wCName;
                        _ws.Cells["F" + _startRow].Value = item.wRemark;

                        _startRow++;
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);

                // end wcf*/
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}