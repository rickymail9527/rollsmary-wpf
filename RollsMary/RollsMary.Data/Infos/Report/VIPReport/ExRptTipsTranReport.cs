using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    ///  水錢
    ///  
    /// </summary>
    public class ExRptTipsTranReport : BaseExcelReport, IExcelReport {

        public ExRptTipsTranReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            //if (__valCollect["pFromDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFromDate"].ToString());
            //if (__valCollect["pToDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pToDate"].ToString());

            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pRegion"] is string) pRegion = __valCollect["pRegion"].ToString();
            if (__valCollect["pTipsTranUsrID"] is string) int.TryParse(__valCollect["pTipsTranUsrID"].ToString(), out pUsrRid);
            if (__valCollect["pTipsTranAgentID"] is string) int.TryParse(__valCollect["pTipsTranAgentID"].ToString(), out pAgentRid);
            if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptTipsTranReport.xlsx";
            ReportInfo _info = new ReportInfo();
            try {
                //*wcf start
                List<GetRptTipsTranFilterResult> _lst = new List<GetRptTipsTranFilterResult>();

                pYearMth = string.IsNullOrEmpty(pYearMth) ? DateTime.Now.Year.ToString() + DateTime.Now.Month.ToString("d2") : pYearMth;
                pRefNo = string.IsNullOrEmpty(pRefNo) ? null : pRefNo;
                pRegion = string.IsNullOrEmpty(pRegion) ? null : pRegion;
                pStatus = string.IsNullOrEmpty(pStatus) ? null : pStatus;


                _lst = _info.GetRptTipsTranFilter(pYearMth, pRefNo, pRegion, pUsrRid, pAgentRid, pStatus).ToList<GetRptTipsTranFilterResult>();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["B2"].Value = string.IsNullOrEmpty(pYearMth) ? DateTime.Now.Year.ToString() + DateTime.Now.Month.ToString("d2") : pYearMth;
                _ws.Cells["E2"].Value = string.IsNullOrEmpty(pStatus) ? Lang.txtAll : TipsTranOptLst.OptionsAll.Where(a => a.Key == pStatus).Select(a => a.Title).FirstOrDefault();
                _ws.Cells["H2"].Value = string.IsNullOrEmpty(pRegion) ? Lang.txtAll : pRegion;
                _ws.Cells["P2"].Value = __compMainName;
                _ws.Cells["S2"].Value = DateTime.Now.ToString("yyyy-MM-dd HH:mm");

                int _startRow = 5;

                if (_lst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    int _i = 0;
                    foreach (var item in _lst) {
                        _i++;

                        _ws.Cells["A" + _rowNumStr].Value = TipsTranOptLst.OptionsAll.Where(a => a.Key == item.wStatus.ToString()).Select(a => a.Title).FirstOrDefault();
                        _ws.Cells["B" + _rowNumStr].Value = string.IsNullOrEmpty(item.wRefNo) ? " - " : item.wRefNo;
                        _ws.Cells["C" + _rowNumStr].Value = string.IsNullOrEmpty(item.wCurrCode) ? " - " : item.wCurrCode;
                        _ws.Cells["D" + _rowNumStr].Value = string.IsNullOrEmpty(item.wAmount.ToString()) ? " - " : item.wAmount.ToString(ConstantString.STR_AMT_FORMAT_TWO);
                        _ws.Cells["E" + _rowNumStr].Value = string.IsNullOrEmpty(item.wTranByCName) ? " - " : item.wTranByCName;
                        _ws.Cells["F" + _rowNumStr].Value = string.IsNullOrEmpty(item.wAgentCodeLstCName) ? " - " : item.wAgentCodeLstCName;
                        _ws.Cells["G" + _rowNumStr].Value = string.IsNullOrEmpty(item.wPaymentMethod) ? " - " : item.wPaymentMethod;
                        _ws.Cells["H" + _rowNumStr].Value = string.IsNullOrEmpty(item.wCurrCode_Org) ? " - " : item.wCurrCode_Org;
                        _ws.Cells["I" + _rowNumStr].Value = string.IsNullOrEmpty(item.wAmount_Org.ToString()) ? " - " : item.wAmount_Org.ToString(ConstantString.STR_AMT_FORMAT_TWO);
                        _ws.Cells["J" + _rowNumStr].Value = string.IsNullOrEmpty(item.wRegionTitle) ? " - " : item.wRegionTitle;
                        _ws.Cells["K" + _rowNumStr].Value = string.IsNullOrEmpty(item.wRemark_Org) ? " - " : item.wRemark_Org;
                        _ws.Cells["L" + _rowNumStr].Value = string.IsNullOrEmpty(item.wCurDateTime.ToString("yyyy-MM-dd HH:mm")) ? " - " : item.wCurDateTime.ToString("yyyy-MM-dd HH:mm");
                        _ws.Cells["M" + _rowNumStr].Value = string.IsNullOrEmpty(item.wCrtByCName) ? " - " : item.wCrtByCName;
                        _ws.Cells["N" + _rowNumStr].Value = string.IsNullOrEmpty(item.wCrtByUsrID) ? " - " : item.wCrtByUsrID;
                        _ws.Cells["O" + _rowNumStr].Value = string.IsNullOrEmpty(item.wUpdDt.ToString()) ? " - " : item.wUpdDt.ToString();
                        _ws.Cells["P" + _rowNumStr].Value = string.IsNullOrEmpty(item.wUpdByCName.ToString()) ? " - " : item.wUpdByCName.ToString();
                        _ws.Cells["Q" + _rowNumStr].Value = string.IsNullOrEmpty(item.wUpdByUsrID.ToString()) ? " - " : item.wUpdByUsrID.ToString();
                        _ws.Cells["R" + _rowNumStr].Value = string.IsNullOrEmpty(item.wUpdByTeam) ? " - " : item.wUpdByTeam;
                        _ws.Cells["S" + _rowNumStr].Value = string.IsNullOrEmpty(item.wUsrLstCName) ? " - " : item.wUsrLstCName;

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