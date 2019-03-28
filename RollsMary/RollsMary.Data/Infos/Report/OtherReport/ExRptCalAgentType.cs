using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRptCalAgentType : BaseExcelReport, IExcelReport {
        public ExRptCalAgentType(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pAgentData_AgentCode = "", pLocation = "", pLocationName = "";
            int pNumOfMonth = 2;
            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCode"] is string) pAgentData_AgentCode = __valCollect["pAgentCode"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pIsSummary"] is string) pIsSummary = __valCollect["pIsSummary"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pNumOfMonth"] is string && !string.IsNullOrEmpty(__valCollect["pNumOfMonth"])) int.TryParse(__valCollect["pNumOfMonth"].ToString(), out pNumOfMonth);
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptReCalAgentTypeTemp.xlsx"; // Server.MapPath("~/ExcelTemplate/RptReCalAgentTypeTemp.xlsx");

            ReportInfo _info = new ReportInfo();

            try {
                string _langType = "rCalAgentTypeReport";

                //AddLookUpLangDict
                List<GetLookUpLangResult> _lookUpLangLst = _info.GetLookUpLang("", "", pLangCode);
                lookUplangDict = new Dictionary<string, string>();
                foreach (GetLookUpLangResult _rec in _lookUpLangLst.Where(q => q.wType == "TT_COMPANY")) {
                    AddLookUpLangDict("TT_COMPANY_" + _rec.wCode, _rec.wTitle);
                }
                foreach (GetLookUpLangResult _rec in _lookUpLangLst.Where(q => q.wType == "TT_LINEGRP")) {
                    AddLookUpLangDict("TT_LINEGRP" + _rec.wCode, _rec.wTitle);
                }

                AddLookUpLangDict("TT_LOCATION", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "TT_LOCATION", pLocation, pLangCode, pLocation));
                AddLookUpLangDict("FORMAT_AGENTCODE", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "FORMAT_AGENTCODE", "groupno", pLangCode, Lang.txtGroup));
                AddLookUpLangDict("COMPANY_GRPNAME", _info.GetLookUpTranslatedByCode(_lookUpLangLst, "COMPANY_GRPNAME", "", pLangCode, __compGroupName));

                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, _langType);
                langDict = new Dictionary<string, string>();
                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeCALAGENTTYPERPT_Report, _langType));                           // 身份重計報表
                AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation));                     // 列印地點
                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate));                                       // 列印日期
                AddLangDict("txtYearMth", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtYearMth", Lang.txtYearMth));                                          // 週期
                AddLangDict("txtRollingPeriod_MTH", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRollingPeriod_MTH", Lang.txtRollingPeriod_MTH));             // 月數
                AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.wAccount));             // 戶口
                AddLangDict("txtCurrentIdentity", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrentIdentity", Lang.txtCurrentIdentity));             // 目前身份
                AddLangDict("txtSysSuggestIdentity", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSysSuggestIdentity", Lang.txtSysSuggestIdentity));             // 系統建議身份
                AddLangDict("txtAgentRatioCapital", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentRatioCapital", Lang.txtAgentRatioCapital));             // A進場比率(本金)
                AddLangDict("txtPlayerRatioCapital", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPlayerRatioCapital", Lang.txtPlayerRatioCapital));             // P進場比率(本金)
                AddLangDict("txtAgentRatioTimes", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentRatioTimes", Lang.txtAgentRatioTimes));             // A進場比率(次數)
                AddLangDict("txtPlayerRatioTimes", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPlayerRatioTimes", Lang.txtPlayerRatioTimes));             // P進場比率(次數)
                AddLangDict("txtAgentCapital", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCapital", Lang.txtAgentCapital));             // A進場(本金)
                AddLangDict("txtPlayerCapital", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPlayerCapital", Lang.txtPlayerCapital));             // P進場(本金)
                AddLangDict("txtAgentTimes", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentTimes", Lang.txtAgentTimes));             // A進場(次數)
                AddLangDict("txtPlayerTimes", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPlayerTimes", Lang.txtPlayerTimes));             // P進場(次數)

                List<GetRptCalAgentTypeResult> _lstMain = _info.GetRptCalAgentType(pAgentCodeIn, pYearMth.Substring(0, 4), pYearMth.Substring(4, 2), pNumOfMonth, pIncludeInactiveAccount);

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A2"].Value += pYearMth.ToString();
                _ws.Cells["A3"].Value += pNumOfMonth.ToString();
                _ws.Cells["A4"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);

                Func<string, string> convertAgentTypeDisplay = (s) => {
                    string str = "";
                    var opt = Share.Global.OptionLst.AgentGamblersOptLst.Options.FirstOrDefault(m => m.Key == s);
                    if (opt != null) str = opt.Title;
                    return str;
                };

                if (_lstMain.Count() == 0) {
                    _ws.Cells["A6"].Value = _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord);
                } else {
                    int _startRow = 6;

                    int _rowNum = _startRow;
                    foreach (var _rec in _lstMain) {
                        string _rowNumStr = _rowNum.ToString();
                        decimal _totalCap, _totalTimes, _downLineTotalCap, _downLineTotalTimes;
                        _totalCap = (_rec.wPlace_AgentCapital + _rec.wPlace_GamblersCapital) ?? 0;
                        _totalTimes = (_rec.wPlace_AgentCount + _rec.wPlace_GamblersCount) ?? 0;
                        _downLineTotalCap = (_rec.wPlace_DownAgentCapital + _rec.wPlace_DownGamblersCapital) ?? 0;
                        _downLineTotalTimes = (_rec.wPlace_DownAgentCount + _rec.wPlace_DownGamblersCount) ?? 0;

                        _ws.Cells["A" + _rowNum].Value = _rec.wAgentCode_Display;
                        _ws.Cells["B" + _rowNum].Value = _rec.wCName;
                        _ws.Cells["C" + _rowNum].Value = _rec.wIsShareAgent;
                        _ws.Cells["D" + _rowNum].Value = convertAgentTypeDisplay(_rec.wOrg_AgentType);
                        _ws.Cells["E" + _rowNum].Value = convertAgentTypeDisplay(_rec.wAgentType);
                        _ws.Cells["F" + _rowNum].Value = _totalCap == 0 ? 0 : _rec.wPlace_AgentCapital / _totalCap * 100;
                        _ws.Cells["F" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["G" + _rowNum].Value = _totalCap == 0 ? 0 : _rec.wPlace_GamblersCapital / _totalCap * 100;
                        _ws.Cells["G" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["H" + _rowNum].Value = _totalTimes == 0 ? 0 : _rec.wPlace_AgentCapital;
                        _ws.Cells["H" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["I" + _rowNum].Value = _totalTimes == 0 ? 0 : _rec.wPlace_GamblersCapital;
                        _ws.Cells["I" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";

                        _ws.Cells["J" + _rowNum].Value = _downLineTotalCap == 0 ? 0 : _rec.wPlace_DownAgentCapital / _downLineTotalCap * 100;
                        _ws.Cells["J" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["K" + _rowNum].Value = _downLineTotalCap == 0 ? 0 : _rec.wPlace_DownGamblersCapital / _downLineTotalCap * 100;
                        _ws.Cells["K" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["L" + _rowNum].Value = _totalTimes == 0 ? 0 : _rec.wPlace_DownAgentCapital;
                        _ws.Cells["L" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["M" + _rowNum].Value = _totalTimes == 0 ? 0 : _rec.wPlace_DownGamblersCapital;
                        _ws.Cells["M" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";


                        _ws.Cells["N" + _rowNum].Value = _totalTimes == 0 ? 0 : _rec.wPlace_AgentCount / _totalTimes * 100;
                        _ws.Cells["N" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["O" + _rowNum].Value = _totalTimes == 0 ? 0 : _rec.wPlace_GamblersCount / _totalTimes * 100;
                        _ws.Cells["O" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["P" + _rowNum].Value = _rec.wPlace_AgentCount;
                        _ws.Cells["Q" + _rowNum].Value = _rec.wPlace_GamblersCount;

                        _ws.Cells["R" + _rowNum].Value = _downLineTotalTimes == 0 ? 0 : _rec.wPlace_DownAgentCount / _downLineTotalTimes * 100;
                        _ws.Cells["R" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["S" + _rowNum].Value = _downLineTotalTimes == 0 ? 0 : _rec.wPlace_DownGamblersCount / _downLineTotalTimes * 100;
                        _ws.Cells["S" + _rowNum].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["T" + _rowNum].Value = _rec.wPlace_DownAgentCount;
                        _ws.Cells["U" + _rowNum].Value = _rec.wPlace_DownGamblersCount;

                        _ws.Cells["V" + _rowNum].Value = _rec.wMarketLevelType == "STAR" ? "Y" : "N";
                        _ws.Cells["W" + _rowNum].Value = _rec.wAgentCount > 0 ? "Y" : "N";
                        _ws.Cells["X" + _rowNum].Value = _rec.wIsManualAgentType == "Y" ? "Y" : "N";
                        _ws.Cells["Y" + _rowNum].Value = _rec.wStatus;

                        _rowNum++;
                    }

                }
                return ExportExcelStream(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);//  Response.Write(ex.Message);
            }

            return __streamArr;
        }
    }
}
