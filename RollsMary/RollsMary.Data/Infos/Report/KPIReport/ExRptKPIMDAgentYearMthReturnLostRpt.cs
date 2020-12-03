using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {
    /*
     * 
     * KPI 週期回頭及流失戶口報表
     * 
     */
    public class ExRptAgentYearMthReturnLostRpt : BaseExcelReport, IExcelReport {
        const int _startRowNum = 2;

        public ExRptAgentYearMthReturnLostRpt(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            //string pAgentCodeIn = "";
            string pYearMth = "";

            //if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\KPIRptAgentReturnLossRpt.xlsx";



            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();

            string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
            // string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();




            try {
                List<SUNKPI_GetAgentInLostLstResult> _Data = new List<SUNKPI_GetAgentInLostLstResult>();
                _Data = _info.SUNKPI_GetAgentInLostLst(0, pYearMth, "", "", 1, 99999);

                int _excelSheet = 0;

                #region 本月入場
                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;
                int _rowNum = _startRowNum;
                string _rowNumStr = _rowNum.ToString();
                if (_Data.Where(a => a.wIsCurMth == "Y").Count() > 0) {
                    foreach (SUNKPI_GetAgentInLostLstResult item in _Data.Where(a => a.wIsCurMth == "Y")) {

                        _ws.Cells["A" + _rowNumStr].Value = item.wFollowTeam;
                        _ws.Cells["B" + _rowNumStr].Value = item.wFollowMember;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wAgentCName;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAccountType;
                        _ws.Cells["F" + _rowNumStr].Value = item.wStayArea;
                        _ws.Cells["G" + _rowNumStr].Value = item.wLanguage;
                        _ws.Cells["H" + _rowNumStr].Value = item.wActivePeriodInDays == null ? 0 : item.wActivePeriodInDays;
                        _ws.Cells["I" + _rowNumStr].Value = item.wLatestInDateTime == null ? "" : item.wLatestInDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["J" + _rowNumStr].Value = item.wLatestCompCName;
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRowNum.ToString()].Value = Share.Resources.Lang.txtMsgNoRecord;
                }

                #endregion

                #region 本月無入場
                _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;
                _rowNum = _startRowNum;
                _rowNumStr = _rowNum.ToString();
                if (_Data.Where(a => a.wIsCurMth == "N").Count() > 0) {
                    foreach (SUNKPI_GetAgentInLostLstResult item in _Data.Where(a => a.wIsCurMth == "N")) {

                        _ws.Cells["A" + _rowNumStr].Value = item.wFollowTeam;
                        _ws.Cells["B" + _rowNumStr].Value = item.wFollowMember;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wAgentCName;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAccountType;
                        _ws.Cells["F" + _rowNumStr].Value = item.wStayArea;
                        _ws.Cells["G" + _rowNumStr].Value = item.wLanguage;
                        _ws.Cells["H" + _rowNumStr].Value = item.wActivePeriodInDays == null ? 0 : item.wActivePeriodInDays;
                        _ws.Cells["I" + _rowNumStr].Value = item.wLatestInDateTime == null ? "" : item.wLatestInDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["J" + _rowNumStr].Value = item.wLatestCompCName;
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRowNum.ToString()].Value = Share.Resources.Lang.txtMsgNoRecord;
                }
                #endregion

                #region 流失
                _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;
                _rowNum = _startRowNum;
                _rowNumStr = _rowNum.ToString();
                if (_Data.Where(a => a.wIsLost == "Y").Count() > 0) {
                    foreach (SUNKPI_GetAgentInLostLstResult item in _Data.Where(a => a.wIsLost == "Y")) {

                        _ws.Cells["A" + _rowNumStr].Value = item.wFollowTeam;
                        _ws.Cells["B" + _rowNumStr].Value = item.wFollowMember;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["D" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wAgentCName;
                        _ws.Cells["E" + _rowNumStr].Value = item.wAccountType;
                        _ws.Cells["F" + _rowNumStr].Value = item.wStayArea;
                        _ws.Cells["G" + _rowNumStr].Value = item.wLanguage;
                        _ws.Cells["H" + _rowNumStr].Value = item.wActivePeriodInDays == null ? 0 : item.wActivePeriodInDays;
                        _ws.Cells["I" + _rowNumStr].Value = item.wLatestInDateTime == null ? "" : item.wLatestInDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["J" + _rowNumStr].Value = item.wLatestCompCName;
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRowNum.ToString()].Value = Share.Resources.Lang.txtMsgNoRecord;
                }

                #endregion


                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;

        }

        private string FormatAmount(decimal? pValue) {
            if (pValue != null && pValue != 0) {
                return (pValue.Value / 10000).ToString(ConstantString.STR_AMT_FORMAT_SHORT);
            }
            return "0";
        }
    }
}
