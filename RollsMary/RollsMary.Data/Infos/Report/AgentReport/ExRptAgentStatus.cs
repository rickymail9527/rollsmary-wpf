using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;


namespace RollsMary.Data.Infos.Report {
    public class ExRptAgentStatus : BaseExcelReport, IExcelReport {
        public ExRptAgentStatus() {

        }

        public ExRptAgentStatus(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {

            try {
                ReportInfo rptInfo = new ReportInfo();


                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
                if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
                if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();


                //DateTime? pFromDate;
                //  DateTime? pToDate;

                if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
                //  if (__valCollect["pFDate"] is string) pFromDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
                //    if (__valCollect["pTDate"] is string) pToDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());

                List<GetRptAgentStatusResult> agentStatusResultsLst = rptInfo.GetRptAgentStatus(pAgentCodeIn, 0, "", pFDate, pTDate, pIncludeInactiveAccount);


                string _templatePath = __currDirectory + "ExcelTemplate\\ExRptAgentStatusTemp.xlsx";
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                int _startRow = 2;

                ExcelWorksheet _ws = __excel.Worksheets.AddCopy("戶口狀態變動報表", _tempWS);
                __excel.Worksheets[0].Delete();

                if (agentStatusResultsLst.Count > 0) {
                    foreach (GetRptAgentStatusResult agentStatus in agentStatusResultsLst) {
                        _ws.Cells["A" + _startRow].Value = agentStatus.wUpdDt.ToString(ConstantString.STR_DATEMINUTE);

                        string statusContent = "";
                        switch (agentStatus.wStatus) {
                            case 'A':
                                statusContent = "你的帳戶剛ACTIVE以下戶口:" + agentStatus.wUpdDt.ToString(ConstantString.STR_DATEMINUTE) + " " + agentStatus.wAgentCode_Display + " - " + agentStatus.wAgentName;
                                break;
                            case 'I':
                                statusContent = "你的帳戶剛INACTIVE以下戶口:" + agentStatus.wUpdDt.ToString(ConstantString.STR_DATEMINUTE) + " " + agentStatus.wAgentCode_Display + " - " + agentStatus.wAgentName;
                                break;
                            case 'T':
                                statusContent = "你的帳戶剛INACTIVE以下戶口:" + agentStatus.wUpdDt.ToString(ConstantString.STR_DATEMINUTE) + " " + agentStatus.wAgentCode_Display + " - " + agentStatus.wAgentName;
                                break;
                        }
                        _ws.Cells["B" + _startRow].Value = statusContent;
                        _ws.Cells["C" + _startRow].Value = agentStatus.wUpdByName;
                        _ws.Cells["D" + _startRow].Value = agentStatus.wCageName;
                        _startRow++;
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
