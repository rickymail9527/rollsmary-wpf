using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System.Drawing;

namespace RollsMary.Data.Infos.Report {
    public class ExRptAgentSpecialCreate : BaseExcelReport, IExcelReport {
        public ExRptAgentSpecialCreate(NameValueCollection valCollect) {
            __valCollect = valCollect;
        }
        public byte[] ExportExcelReport() {
            try {
                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());

                ReportInfo _info = new ReportInfo();
                List<GetRptAgentSpecialCreateResult> _agentSpecialCreateLst = _info.GetRptAgentSpecialCreate(pAgentCodeIn, pFDate, pTDate);

                string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentSpecialCreate.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                

                _ws.Cells["P1"].Value += " " + __localDateTimeNow.ToString("yyyy/MM/dd HH:mm");

                int _startRow = 3;

                if (_agentSpecialCreateLst.Count() > 0) {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();
                    foreach (var item in _agentSpecialCreateLst) {
                        _ws.Cells["A" + _rowNumStr].Value = item.wAgentCodeIn;
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCode_Old;
                        _ws.Cells["C" + _rowNumStr].Value = item.wAgentCode;
                        _ws.Cells["D" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["E" + _rowNumStr].Value = item.wNickName;
                        _ws.Cells["F" + _rowNumStr].Value = item.wMDBoss_CName;
                        _ws.Cells["G" + _rowNumStr].Value = item.wAgentTypeTitle;
                        _ws.Cells["H" + _rowNumStr].Value = item.wCreateDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                        _ws.Cells["I" + _rowNumStr].Value = item.wDiffCreateDateDayCnt;
                        _ws.Cells["J" + _rowNumStr].Value = item.wCageCName;
                        _ws.Cells["K" + _rowNumStr].Value = item.wLocationTitle;
                        _ws.Cells["L" + _rowNumStr].Value = item.wLastInDateTime == null ? Lang.txtInactive : Convert.ToDateTime(item.wLastInDateTime).ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);
                        if (item.wLastInDateTime == null) {
                            _ws.Cells["L" + _rowNumStr].Style.Font.Color = Color.Red;
                        }

                        _ws.Cells["M" + _rowNumStr].Value = item.wLastInDateTimeDayCnt == null ? Lang.txtInactive : (item.wLastInDateTimeDayCnt ?? 0).ToString();
                        if (item.wLastInDateTimeDayCnt == null) {
                            _ws.Cells["M" + _rowNumStr].Style.Font.Color = Color.Red;
                        }

                        _ws.Cells["N" + _rowNumStr].Value = item.wIsSpecialCreateQualified == "S" ? Lang.txtStatusYes : Lang.txtStatusNo;
                        if (item.wIsSpecialCreateQualified != "S") {
                            _ws.Cells["N" + _rowNumStr].Style.Font.Color = Color.Red;
                        }

                        switch (item.wIsSpecialCreateQualifiedDtl) {
                            case "QUALIFIED": _ws.Cells["O" + _rowNumStr].Value = Lang.txtSpecialCreateQualified;
                                break;
                            case "NOTIN_UNQUALIFIED":
                                _ws.Cells["O" + _rowNumStr].Value = item.wDiffCreateDateDayCnt.ToString() + Lang.txtSpecialCreateUnQualifiedNoInDays;
                                _ws.Cells["O" + _rowNumStr].Style.Font.Color = Color.Red;
                                break;
                            case "IN_UNQUALIFIED":
                                _ws.Cells["O" + _rowNumStr].Value = item.wDiffCreateDateDayCnt.ToString() + Lang.txtSpecialCreateUnQualifiedInDays;
                                _ws.Cells["O" + _rowNumStr].Style.Font.Color = Color.Red;
                                break;
                            case "TERMINAL":
                                _ws.Cells["O" + _rowNumStr].Value = Lang.txtStop;
                                _ws.Cells["O" + _rowNumStr].Style.Font.Color = Color.Red;
                                break;
                        }

                        _ws.Cells["P" + _rowNumStr].Value = item.wProposer;
                        _ws.Cells["Q" + _rowNumStr].Value = item.wVIPFollowCName;
                        _ws.Cells["R" + _rowNumStr].Value = item.wMDTeamName;
                        _ws.Cells["S" + _rowNumStr].Value = item.wMDFollowCName;
                        _ws.Cells["T" + _rowNumStr].Value = item.wPropoDept;


                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                } else {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;

        }
    }
}
