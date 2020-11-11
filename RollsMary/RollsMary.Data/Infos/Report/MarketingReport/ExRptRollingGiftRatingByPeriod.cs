using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {
    public class ExRptRollingGiftRatingByPeriod : BaseExcelReport, IExcelReport {
        const int _startRowNum = 5;
        public string __pType = "";

        public ExRptRollingGiftRatingByPeriod(NameValueCollection valCollect, string pType = "") {
            __valCollect = valCollect;
            __pType = pType;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            //string pAgentCodeIn = "";
            string pYearMth = "";

            //if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            //if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptRollingGiftRatingByPeriod.xlsx";

            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();
            //string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
            // string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
            string isMask = "N";
            try {
                List<GetRptRollingGiftRatingByPeriodResult> _Data = new List<GetRptRollingGiftRatingByPeriodResult>();

                _Data = _info.GetRptRollingGiftRatingByPeriod(DateTime.UtcNow.AddHours(8));

                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;

                ////set header
                //string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);
                //// _ws.Cells["B2"].Value = pTeamRID; //小組
                //_ws.Cells["B2"].Value = pYearMth; //週期
                ////_ws.Cells["H2"].Value = RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll.Where(a => a.KeyID == pDeptRID).Select(a => a.Title).FirstOrDefault(); //部門
                //_ws.Cells["E2"].Value = _mainCompanyStr;
                _ws.Cells["B2"].Value = DateTime.Now.ToString();

                int _rowNum = _startRowNum;
                string _rowNumStr = _rowNum.ToString();
                //fill content
                int _PeroidNo = 0;
                string _AgentGroup = "";
                int _AgentRate = 1;

                foreach (GetRptRollingGiftRatingByPeriodResult item in _Data) {
                    if (_PeroidNo != item.wPeroidNo || _AgentGroup != item.wAgentGroup) {
                        _PeroidNo = item.wPeroidNo ?? 0;
                        _AgentGroup = item.wAgentGroup;
                        _AgentRate = 1;
                    }
                    _ws.Cells["A" + _rowNumStr].Value = item.wPeroidNo;
                    _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display;
                    _ws.Cells["C" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wCName;
                    _ws.Cells["D" + _rowNumStr].Value = item.wAccountType;
                    _ws.Cells["E" + _rowNumStr].Value = item.wRollingHKD / 10000;
                    _ws.Cells["F" + _rowNumStr].Value = item.wGiftAmount;
                    _ws.Cells["G" + _rowNumStr].Value = _AgentRate;
                    _AgentRate++;
                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }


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
