using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {
    public class ExRptMaxRollingKey : BaseExcelReport, IExcelReport {
        const int _startRowNum = 5;

        public ExRptMaxRollingKey(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {

            decimal _base = 10000;
            decimal pCapitalAmt = 0;
            string pIsMDOnly = "N";

            string isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAmt"] is string) decimal.TryParse(__valCollect["pAmt"].ToString(), out pCapitalAmt);
            if (__valCollect["pShowLineGrp"] is string) pLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pIsMDOnly"] is string) pIsMDOnly = __valCollect["pIsMDOnly"].ToString();
            if (__valCollect["pRollSource"] is string) pRollSource = __valCollect["pRollSource"].ToString();

            if (string.IsNullOrEmpty(pRollSource)) pRollSource = "C,CI,I,MI,S";

            string _templatePath = __currDirectory + "ExcelTemplate\\RptMaxRollingKey.xlsx"; // Server.MapPath("~/ExcelTemplate/RptIOUPenaltyPreview.xlsx");
            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();

            try {
                List<GetRptMaxRollingKeyResult> _Data = new List<GetRptMaxRollingKeyResult>();
                _Data = _info.GetRptMaxRollingKey(pFDate, pTDate, pAgentCodeIn, pLineGrp, pIsMDOnly, (pCapitalAmt * _base), pRollSource);

                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;

                //set header
                string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);
                _ws.Cells["A2"].Value = Lang.txtDateRange + ": " + Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE));
                _ws.Cells["E2"].Value = __compMainName;
                _ws.Cells["H2"].Value = DateTime.Now.ToString();

                int _rowNum = _startRowNum;
                string _rowNumStr = _rowNum.ToString();
                //fill content
                foreach (GetRptMaxRollingKeyResult item in _Data) {

                    _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode_Old;
                    _ws.Cells["B" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wAgentCName;
                    _ws.Cells["C" + _rowNumStr].Value = item.wAgentType;
                    //_ws.Cells["C" + _rowNumStr].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == item.wAgentType).Select(x => x.Title).FirstOrDefault() ?? "";
                    _ws.Cells["D" + _rowNumStr].Value = item.wAccountType;
                    _ws.Cells["E" + _rowNumStr].Value = item.wMarketLevelType;
                    _ws.Cells["F" + _rowNumStr].Value = item.wInDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                    _ws.Cells["G" + _rowNumStr].Value = (item.wRollingKey.Value / _base).ToString(ConstantString.STR_AMT_FORMAT);
                    _ws.Cells["H" + _rowNumStr].Value = item.wCompCName;
                    _ws.Cells["I" + _rowNumStr].Value = item.wLocation;
                    _ws.Cells["J" + _rowNumStr].Value = item.wFollowByCName;

                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                }

                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;

        }
    }
}
