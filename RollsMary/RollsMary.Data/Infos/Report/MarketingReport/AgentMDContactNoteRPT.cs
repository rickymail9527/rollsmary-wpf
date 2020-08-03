using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {
    public class AgentMDContactNoteRPT : BaseExcelReport, IExcelReport {
        const int _startRowNum = 6;

        public AgentMDContactNoteRPT(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        public byte[] ExportExcelReport() {
            string pYearMth = "";
            long pDeptRID = 0;
            long pTeamRID = 0;
            string pIsValid = "";
            string pLangCode = "";



            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pDeptRID"] is string) if (!long.TryParse(__valCollect["pDeptRID"].ToString(), out pDeptRID)) pDeptRID = -1;
            if (__valCollect["pTeamRID"] is string) if (!long.TryParse(__valCollect["pTeamRID"].ToString(), out pTeamRID)) pTeamRID = -1;
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pIsValid"] is string) pIsValid = __valCollect["pIsValid"].ToString();


            string _templatePath = __currDirectory + "ExcelTemplate\\AgentMDContactNoteRPT.xlsx"; // Server.MapPath("~/ExcelTemplate/RptIOUPenaltyPreview.xlsx");
            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();

            string isMask = _info.GetSysTable_ByItemCode("MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();
            //    isMask = StaticSysInfo.mSysTable.Where(a => a.wItemCode == "MDREPORT_MASK_AGENTNAME").Select(a => a.wValue).FirstOrDefault();


            try {
                List<GetRptAgentMDContactNoteResult> _Data = new List<GetRptAgentMDContactNoteResult>();
                _Data = _info.GetRptAgentMDContactNote(pYearMth, pDeptRID, pTeamRID, pIsValid);

                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;

                //set header
                string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);
                // _ws.Cells["B2"].Value = pTeamRID; //小組
                _ws.Cells["B2"].Value = pYearMth; //週期
                //_ws.Cells["H2"].Value = RollsMary.Share.Global.OptionLst.DepartmentLst.OptionsAll.Where(a => a.KeyID == pDeptRID).Select(a => a.Title).FirstOrDefault(); //部門
                _ws.Cells["E2"].Value = _mainCompanyStr;
                _ws.Cells["H2"].Value = DateTime.Now.ToString();

                int _rowNum = _startRowNum;
                string _rowNumStr = _rowNum.ToString();
                //fill content
                foreach (GetRptAgentMDContactNoteResult item in _Data) {

                    _ws.Cells["A" + _rowNumStr].Value = item.wAgentCodeIn;
                    _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Display;
                    _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode_Old;
                    _ws.Cells["D" + _rowNumStr].Value = isMask == "Y" ? "***" : item.wCName;
                    _ws.Cells["E" + _rowNumStr].Value = item.wAgentType;
                    //_ws.Cells["E" + _rowNumStr].Value = Share.Global.OptionLst.AgentIdentityDtlV2Lst.Options.Where(x => x.Key == item.wAgentType).Select(x => x.Title).FirstOrDefault() ?? "";
                    _ws.Cells["F" + _rowNumStr].Value = item.wMarketLevelType;
                    _ws.Cells["G" + _rowNumStr].Value = item.wInDateTime;
                    _ws.Cells["H" + _rowNumStr].Value = item.wOutDateTime;
                    _ws.Cells["I" + _rowNumStr].Value = item.wFollowDt;
                    _ws.Cells["J" + _rowNumStr].Value = item.wRecordTime;
                    _ws.Cells["K" + _rowNumStr].Value = FormatAmount(item.wRollingKey);
                    _ws.Cells["L" + _rowNumStr].Value = item.wLocation;
                    _ws.Cells["M" + _rowNumStr].Value = item.wCompCName;
                    _ws.Cells["N" + _rowNumStr].Value = item.wContactCompCName;
                    _ws.Cells["O" + _rowNumStr].Value = item.wIsValid;
                    _ws.Cells["P" + _rowNumStr].Value = item.wTeamName;
                    _ws.Cells["Q" + _rowNumStr].Value = item.wFollowByCName;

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
