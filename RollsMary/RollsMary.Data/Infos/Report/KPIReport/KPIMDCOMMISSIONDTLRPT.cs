using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;

namespace RollsMary.Data.Infos.Report {
    public class KPIMDCOMMISSIONDTLRPT : BaseExcelReport, IExcelReport {
        const int _startRowNum = 2;
        public string __pType = "";

        public KPIMDCOMMISSIONDTLRPT(NameValueCollection valCollect, string pType = "") {
            __valCollect = valCollect;
            __pType = pType;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentCodeIn = "";
            string pYearMth = "";
            string pIncludeProgramRolling = "N";

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\KPIRptCommissionDtl.xlsx";

            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();

            try {
                List<SetProcessMDKPICommResult> _Data = new List<SetProcessMDKPICommResult>();
                if (__pType == "Y")
                    _Data = _info.SetProcessMDKPIComm(pYearMth, "KPIMDCOMMISSIONDTLRPT_OP", "N");
                else
                    _Data = _info.SetProcessMDKPIComm(pYearMth, "KPIMDCOMMISSIONDTLRPT", pIncludeProgramRolling);

                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;

                ////set header
                //string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);
                //// _ws.Cells["B2"].Value = pTeamRID; //小組
                //_ws.Cells["B2"].Value = pYearMth; //週期
                ////_ws.Cells["H2"].Value = RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll.Where(a => a.KeyID == pDeptRID).Select(a => a.Title).FirstOrDefault(); //部門
                //_ws.Cells["E2"].Value = _mainCompanyStr;
                //_ws.Cells["H2"].Value = DateTime.Now.ToString();

                int _rowNum = _startRowNum;
                string _rowNumStr = _rowNum.ToString();
                //fill content
                foreach (SetProcessMDKPICommResult item in _Data) {

                    _ws.Cells["A" + _rowNumStr].Value = item.wTeamName;
                    _ws.Cells["B" + _rowNumStr].Value = item.wRole;
                    _ws.Cells["C" + _rowNumStr].Value = item.wUsrCName;
                    _ws.Cells["D" + _rowNumStr].Value = item.wSalesUsrCName;
                    _ws.Cells["E" + _rowNumStr].Value = item.wRoleCommRate * 100;
                    _ws.Cells["F" + _rowNumStr].Value = item.wRollCashComm;
                    _ws.Cells["G" + _rowNumStr].Value = item.wRollIOUComm;
                    //_ws.Cells["H" + _rowNumStr].Value = item.wTotalSettleMCommRate;
                    _ws.Cells["H" + _rowNumStr].Value = item.wReturnIOUCommAmt;

                    _ws.Cells["I" + _rowNumStr].Value = item.wActiveRate;
                    _ws.Cells["J" + _rowNumStr].Value = item.wActiveCommRate;
                    _ws.Cells["K" + _rowNumStr].Value = item.wActiveCommAmt;
                    //_ws.Cells["K" + _rowNumStr].Value = FormatAmount(item.wRollingKey);
                    _ws.Cells["L" + _rowNumStr].Value = item.wFinalRoleCommAmt;

                    if (__pType == "Y") {
                        _ws.Columns["F"].Hidden = true;
                    }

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
