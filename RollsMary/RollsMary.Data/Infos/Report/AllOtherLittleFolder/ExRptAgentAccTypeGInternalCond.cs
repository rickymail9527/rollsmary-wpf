using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 報表->MD報表->尊悅卡（內部條件）報表
    /// </summary>
    class ExRptAgentAccTypeGInternalCond : BaseExcelReport, IExcelReport {

        public ExRptAgentAccTypeGInternalCond(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pSpecialAccountType = "";
            string pToYear = String.Empty;
            string pToMth = String.Empty;
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pSpecialAccountType"] is string) pSpecialAccountType = __valCollect["pSpecialAccountType"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentAccTypeGInternalCond.xlsx";

            if (!string.IsNullOrWhiteSpace(pYearMth)) {
                pToYear = pYearMth.Substring(0, 4);
                pToMth = pYearMth.Substring(4, 2);
            }
            try {
                //wcf start
                var rptInfo = new ReportInfo();
                List<GetRptAgentAccTypeGInternalCondResult> _allLst = rptInfo.GetRptAgentAccTypeGInternalCond(pAgentCodeIn, pSpecialAccountType, pToYear, pToMth);

                string isMask = rptInfo.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
                //string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();



                Dictionary<string, string> dicLogTransferType = new Dictionary<string, string>();



                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["B2"].Value = (String.IsNullOrEmpty(pAgentCode)) ? Lang.txtAll : pAgentCode;
                _tempWS.Cells["D2"].Value = pYearMth;
                _tempWS.Cells["K2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                if (_allLst == null || _allLst.Count == 0) {
                    _tempWS.Cells["A4"].Value = Lang.txtMsgNoRecord;
                } else {
                    string _rowNumStr = "4";
                    int _rowNum = 4;
                    foreach (var item in _allLst) {
                        _tempWS.Cells["A" + _rowNumStr].Value = item.AgentCodeIn; //戶口ID
                        _tempWS.Cells["B" + _rowNumStr].Value = item.AgentCode_Old;//戶口編號
                        _tempWS.Cells["C" + _rowNumStr].Value = isMask == "Y" ? "***" : item.AgentCName;//戶口名稱
                        _tempWS.Cells["D" + _rowNumStr].Value = item.AccountTypeName;//(現時)會籍身份
                        _tempWS.Cells["E" + _rowNumStr].Value = item.SpecialAccountTypeName;//(特批)會籍身份
                        _tempWS.Cells["F" + _rowNumStr].Value = item.ConditionStr;//條件
                        _tempWS.Cells["G" + _rowNumStr].Value = (item.CurMthWinLossAPlay10k == 0) ? "/" : ((decimal)item.CurMthWinLossAPlay10k).ToString(ConstantString.STR_AMT_FORMAT); //當月下水(萬)(A數)
                        _tempWS.Cells["H" + _rowNumStr].Value = (item.CurMthWinLossBPlay10k == 0) ? "/" : ((decimal)item.CurMthWinLossBPlay10k).ToString(ConstantString.STR_AMT_FORMAT); //當月下水(萬)(B數)
                        _tempWS.Cells["I" + _rowNumStr].Value = (item.CurMthWinLossFPlay10k == 0) ? "/" : ((decimal)item.CurMthWinLossFPlay10k).ToString(ConstantString.STR_AMT_FORMAT); //當月下水(萬)(F數)
                        _tempWS.Cells["J" + _rowNumStr].Value = item.MDFollowerGroup;//MD跟進組別
                        _tempWS.Cells["K" + _rowNumStr].Value = item.MDFollower;//MD跟進同事

                        FormatCell(_tempWS, _rowNum - 1);
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
        private void FormatCell(ExcelWorksheet ws, int currRow) {
            for (int i = 0; i < 11; i++) {
                ws.Rows[currRow].Cells[i].Style.Borders.SetBorders(MultipleBorders.All, Color.Black, LineStyle.Dotted);
            }
        }
    }
}
