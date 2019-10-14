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
    /// 報表->巨額報表->巨額交易資料報表
    /// </summary>
    class ExRptRoveTranDetail : BaseExcelReport, IExcelReport {

        public ExRptRoveTranDetail(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pLocationName = "";
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());


            string _templatePath = __currDirectory + "ExcelTemplate\\RptRoveTranDetail.xlsx";

            try {
                //wcf start
                var rptInfo = new ReportInfo();
                List<GetRptBlackListTranLogResult> _allLst = rptInfo.GetRptBlackListTranLog(pFDate, pTDate, pAgentCodeIn, pCompNo, "");

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    pCompaniesStr = rptInfo.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
                }

                Dictionary<string, string> dicLogTransferType = new Dictionary<string, string>();


                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["B2"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                _tempWS.Cells["G2"].Value = pLocationName;
                _tempWS.Cells["M2"].Value = pCompaniesStr;
                _tempWS.Cells["U2"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["AM2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);


                if (_allLst == null || _allLst.Count == 0) {
                    _tempWS.Cells["A4"].Value = Lang.txtMsgNoRecord;
                } else {
                    string _rowNumStr = "4";
                    int _rowNum = 4;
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
