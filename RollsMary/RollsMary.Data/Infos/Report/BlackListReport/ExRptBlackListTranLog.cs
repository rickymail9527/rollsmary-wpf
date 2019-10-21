using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 黑名單報表
    /// </summary>
    class ExRptBlackListTranLog : BaseExcelReport, IExcelReport {

        public ExRptBlackListTranLog(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pLogTransferType = "";
            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pLogTransferType"] is string) pLogTransferType = __valCollect["pLogTransferType"].ToString();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptBlackListTranLog.xlsx";

            try {
                //wcf start
                var rptInfo = new ReportInfo();
                List<GetRptBlackListTranLogResult> _allLst = rptInfo.GetRptBlackListTranLog(pFDate, pTDate, pAgentCodeIn, pCompNo, pLogTransferType);

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    pCompaniesStr = rptInfo.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
                }

                Dictionary<string, string> dicLogTransferType = new Dictionary<string, string>();


                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["B2"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                _tempWS.Cells["B3"].Value = pCompaniesStr;
                _tempWS.Cells["B4"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["H2"].Value = string.IsNullOrWhiteSpace(pLogTransferType) ? Lang.global_txtAll : LogTransferTypeOptLst.Options.Where(w => w.Key == pLogTransferType).FirstOrDefault()?.Title;
                _tempWS.Cells["R3"].Value = __compMainName;
                _tempWS.Cells["R4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);


                if (_allLst == null || _allLst.Count == 0) {
                    _tempWS.Cells["A6"].Value = Lang.txtMsgNoRecord;
                } else {
                    string _rowNumStr = "6";
                    int _rowNum = 6;
                    foreach (var item in _allLst) {
                        _tempWS.Cells["A" + _rowNumStr].Value = (item.CrtTimestamp == null) ? "" : (((DateTime)item.CrtTimestamp).ToString(ConstantString.STR_DATEMINUTE));
                        _tempWS.Cells["B" + _rowNumStr].Value = item.AgentCodeDisplay;
                        _tempWS.Cells["C" + _rowNumStr].Value = item.AgentCName;
                        _tempWS.Cells["D" + _rowNumStr].Value = item.AgentIDNo;
                        _tempWS.Cells["E" + _rowNumStr].Value = item.AgentBirthDate == null ? "" : item.AgentBirthDate.Value.ToString(ConstantString.STR_DATE);
                        _tempWS.Cells["F" + _rowNumStr].Value = item.CustCName;
                        _tempWS.Cells["G" + _rowNumStr].Value = item.CustIDNo;
                        _tempWS.Cells["H" + _rowNumStr].Value = item.CustBirthDate == null ? "" : item.CustBirthDate.Value.ToString(ConstantString.STR_DATE);
                        _tempWS.Cells["I" + _rowNumStr].Value = item.CompCName;
                        _tempWS.Cells["J" + _rowNumStr].Value = string.IsNullOrWhiteSpace(item.LogTransferType) ? "" : LogTransferTypeOptLst.Options.Where(w => w.Key == item.LogTransferType).FirstOrDefault()?.Title;
                        //2019-09-25_11:00:26  OP#33185, OP#26107 黑名單報表加上CheckIN的LogTranType
                        _tempWS.Cells["K" + _rowNumStr].Value = string.IsNullOrWhiteSpace(item.LogTranType) ? "" : TranTypeLst.Options_BlackListLogTranType.Where(w => w.Key == item.LogTranType).FirstOrDefault()?.Title;
                        _tempWS.Cells["L" + _rowNumStr].Value = item.TranNo;
                        _tempWS.Cells["M" + _rowNumStr].Value = string.IsNullOrWhiteSpace(item.BlackListType) ? "" : LogBlackListTypeOptLst.Options.Where(w => w.Key == item.BlackListType).FirstOrDefault()?.Title;
                        _tempWS.Cells["N" + _rowNumStr].Value = item.BlackListName;
                        _tempWS.Cells["O" + _rowNumStr].Value = item.BlackListTransliterate;
                        _tempWS.Cells["P" + _rowNumStr].Value = item.BlackListIDTypeName;
                        _tempWS.Cells["Q" + _rowNumStr].Value = item.BlackListIDNo;
                        _tempWS.Cells["R" + _rowNumStr].Value = (item.BlackListBirthDate == null) ? "" : (((DateTime)item.BlackListBirthDate).ToString(ConstantString.STR_DATE));
                        _tempWS.Cells["S" + _rowNumStr].Value = string.IsNullOrWhiteSpace(item.LogType) ? "" : LogTypeBlackListOptLst.Options.Where(w => w.Key == item.LogType).FirstOrDefault()?.Title;
                        _tempWS.Cells["T" + _rowNumStr].Value = string.IsNullOrWhiteSpace(item.LogCondition) ? "" : LogConditionOptLst.Options.Where(w => w.Key == item.LogCondition).FirstOrDefault()?.Title;
                        _tempWS.Cells["U" + _rowNumStr].Value = item.UpdByCName;
                        _tempWS.Cells["V" + _rowNumStr].Value = item.AuthByCName;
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
    }
}
