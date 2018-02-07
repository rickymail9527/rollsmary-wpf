using System;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 69.場面管理 (輸嬴數)
    ///  Export69EntranceCounterReport
    /// </summary>
    public class ExRptEntranceCounterReport : BaseExcelReport, IExcelReport {

        public ExRptEntranceCounterReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport() {
            double pDateTemp = 0;
            string pLocation = "";
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pDate"] is string) double.TryParse(__valCollect["pDate"].ToString(), out pDateTemp);
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();

            DateTime dtDateTime = new DateTime(1970, 1, 1, 0, 0, 0, 0);
            dtDateTime = dtDateTime.AddSeconds(pDateTemp).ToLocalTime().Date;
            DateTime dtDateTimeNx = dtDateTime.AddDays(1);
            string _templatePath = __currDirectory + "ExcelTemplate\\RptEntranceCounterTemp.xlsx";// Server.MapPath("~/ExcelTemplate/RptEntranceCounterTemp.xlsx");
            ReportInfo _info = new ReportInfo();
            try {
                string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                    //if (_info.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Any())
                    //{
                    //    pCompaniesStr = string.Join(",", _info.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0)).Select(q => q.wCName).ToArray<string>());
                    //}
                }

                //IQueryable<vwCustWinLossTranDisplay> _lst = _wcf.GetVwCustWinLossTranByComp(pCompNo);
                //int count = _lst.Count();
                //*wcf start
                var selection = from record in _info.GetVwCustWinLossTranByComp(pLocation, pLocationGrp, pCompNo, pCageCodeIn, pLineGrp)
                                where record.wDate >= dtDateTime && record.wDate <= dtDateTimeNx
                                orderby record.wStatus descending, record.wAgentCode ascending
                                select record;
                //var selection = _lst;
                int selectionCount = selection.Count();

                //List<spqGetAgWLByGreatThanAmtResult> _lst = _wcf.GetAgWLByGreatThanAmt(pCompNo, bCageCodeIn, pFAgentCode, pTAgentCode, _FromDate, _ToDate, pAmt, pSearchType, pShift, pLineGrp);

                foreach (GetCustWinLossTranByCompResult _r in selection) {
                    //_r.wStatus = (_r.wStatus == "C") ? Lang.txtOutSite : Lang.txtOnSite;
                    _r.wWinLoss = _r.wWinLoss / 10000;
                    //Convert Key/Value Name into diplsay
                }
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //輸嬴數表
                _ws.Cells["A1"].Value = __compGroupName + Lang.txtWinLossTable;
                _ws.Cells["B2"].Value = pCompaniesStr;
                _ws.Cells["H2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                int _row = 4;
                if (selection.Count() > 0) {
                    string _rowId = _row.ToString();

                    foreach (var item in selection) {
                        _ws.Cells["A" + _rowId].Value = item.wAgentCode;
                        _ws.Cells["B" + _rowId].Value = item.wCustName;
                        _ws.Cells["C" + _rowId].Value = item.wCapitalRemark;
                        _ws.Cells["D" + _rowId].Value = item.wLeaveRemark;
                        _ws.Cells["E" + _rowId].Value = item.wCustRemark;
                        _ws.Cells["F" + _rowId].Value = item.wStartTime;
                        _ws.Cells["G" + _rowId].Value = item.wEndTime;
                        _ws.Cells["H" + _rowId].Value = item.wWinLoss;
                        //_ws.Cells["I" + _rowId].Value = item.wStatus;
                        _ws.Cells["I" + _rowId].Value = (item.wStatus == 'C') ? Lang.RollStatusOptC : Lang.RollStatusOptO;//wStatus被改成char之後
                        _row++;
                        _rowId = _row.ToString();
                    }
                } else {
                    _ws.Cells["A" + _row.ToString()].Value = Lang.txtMsgNoRecord;
                }
                //  end wcf*/
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);//   Response.Write(ex.Message);
            }
            return __streamArr;
        }
    }
}