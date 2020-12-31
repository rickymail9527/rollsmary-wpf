using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {
    public class KPIMDACHIEVEMENTDTLRPT : BaseExcelReport, IExcelReport {
        const int _startRowNum = 2;

        public KPIMDACHIEVEMENTDTLRPT(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            string pYearMth = "";
            string pIncludeProgramRolling = "";

            //if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pIncludeProgramRolling"] is string) pIncludeProgramRolling = __valCollect["pIncludeProgramRolling"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\KPIRptAchievementDtl.xlsx";

            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();
            string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();

            // string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();


            try {
                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "GLOBAL");
                var txtStatusYes = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStatusYes", Lang.txtStatusYes);
                var txtStatusNo = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtStatusNo", Lang.txtStatusNo);
                var statusYesVal = "Y";
                List<GetRptMDKPIRollCommResult> _Data = new List<GetRptMDKPIRollCommResult>();
                _Data = _info.GetRptMDKPIRollComm(0, pYearMth, pIncludeProgramRolling);

                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;

                //set header
                //string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);
                //// _ws.Cells["B2"].Value = pTeamRID; //小組
                //_ws.Cells["B2"].Value = pYearMth; //週期
                ////_ws.Cells["H2"].Value = RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll.Where(a => a.KeyID == pDeptRID).Select(a => a.Title).FirstOrDefault(); //部門
                //_ws.Cells["E2"].Value = _mainCompanyStr;
                //_ws.Cells["H2"].Value = DateTime.Now.ToString();

                int _rowNum = _startRowNum;
                string _rowNumStr = _rowNum.ToString();
                //fill content
                foreach (GetRptMDKPIRollCommResult item in _Data) {

                    _ws.Cells["A" + _rowNumStr].Value = item.wTeamName;
                    _ws.Cells["B" + _rowNumStr].Value = item.wUsrCName;
                    _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Display;
                    _ws.Cells["D" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wAgentCName;
                    _ws.Cells["E" + _rowNumStr].Value = item.wLocationCName;
                    _ws.Cells["F" + _rowNumStr].Value = item.wType;
                    _ws.Cells["G" + _rowNumStr].Value = item.wWinLossTypeStr;
                    _ws.Cells["H" + _rowNumStr].Value = item.wCurrCode;
                    _ws.Cells["I" + _rowNumStr].Value = item.wSourceTypeStr;
                    _ws.Cells["J" + _rowNumStr].Value = FormatAmount(item.wRollAmtHKD);
                    _ws.Cells["K" + _rowNumStr].Value = item.wRollComm;
                    _ws.Cells["L" + _rowNumStr].Value = item.wIsMiss;
                    _ws.Cells["M" + _rowNumStr].Value = item.wDetailRemark;
                    _ws.Cells["N" + _rowNumStr].Value = item.wIsBossCustomer.Equals(statusYesVal, StringComparison.OrdinalIgnoreCase) ? txtStatusYes : txtStatusNo;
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
