using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.WS_OPDB;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 
    ///  ExRptOperateTranCustEnquiryReport
    /// </summary>
    public class ExRptOperateTranCustEnquiryReport : BaseExcelReport, IExcelReport {

        public ExRptOperateTranCustEnquiryReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {

            string pRefNoLst = "";
            int _sBase = 10000;

            if (__valCollect["pRefNo"] is string) pRefNoLst = __valCollect["pRefNo"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptOperateTranCustEnquiry.xlsx";

            ReportInfo _info = new ReportInfo();
            try {

                //remove temp for run
                // else if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                // pCompaniesStr = __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).First().wCName;
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                List<OpRefNoModel> _OpRefNoList = new List<OpRefNoModel>();
                foreach (string item in pRefNoLst.Split(',')) {
                    OpRefNoModel _refNo = new OpRefNoModel();
                    _refNo.wRefNo = item;
                    _OpRefNoList.Add(_refNo);
                }
                WS_OPDB.OPDB_GetValue_GetRefNoRt _pRt = new WS_OPDB.OPDB_GetValue_GetRefNoRt() { pOpRefNoList = _OpRefNoList.ToArray() };


                List<WS_OPDB.GetRptOperateCust_TopAnalysisResult> _lst = _info.OPDB_GetRptOperateCust_TopAnalysis(_pRt).ToList();

                //_ws = LoadInfo(_ws, _lst);
                int _startRow = 4;
                int _rowNum = _startRow;
                if (_lst.Count() > 0) {
                    foreach (GetRptOperateCust_TopAnalysisResult item in _lst) {
                        char[] Cells = "CDEF".ToCharArray();
                        foreach (var charV in Cells) {
                            _ws.Cells[charV + _rowNum].Style.NumberFormat = "#,##0;-#,##0";
                        }

                        _ws.Cells["A" + _rowNum.ToString()].Value = _rowNum - 3;
                        _ws.Cells["B" + _rowNum.ToString()].Value = (item.wCurDateTime == null) ? "" : ((DateTime)item.wCurDateTime).ToString(ConstantString.STR_DATE);
                        _ws.Cells["C" + _rowNum.ToString()].Value = item.wCapital / _sBase;
                        _ws.Cells["D" + _rowNum.ToString()].Value = item.wWinLoss / _sBase;
                        _ws.Cells["E" + _rowNum.ToString()].Value = item.wRolling / _sBase;
                        _ws.Cells["F" + _rowNum.ToString()].Value = item.wMutiplyPercentage;
                        _ws.Cells["G" + _rowNum.ToString()].Value = item.wOperateCompPortionRemark;


                        _rowNum++;
                    }
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.WriteEvtLog(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}