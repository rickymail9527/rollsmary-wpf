using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// Agent Card Credit Amount
    /// </summary>
    public class ExRptAgentCardCreditAmt : BaseExcelReport, IExcelReport {

        public ExRptAgentCardCreditAmt(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pStatus = "A";
            string pHolderName = "";
            string pCardNo = "";
            bool pShowUsrId = true;

            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pStatus"] is string) pStatus = __valCollect["pStatus"].ToString();
            if (__valCollect["pHolderName"] is string) pHolderName = __valCollect["pHolderName"].ToString();
            if (__valCollect["pCardNo"] is string) pCardNo = __valCollect["pCardNo"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;

            string _templatePath = __currDirectory + "ExcelTemplate\\RptAgentCardCreditAmt.xlsx";
            var _info = new ReportInfo();
            try {
                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "");
                langDict = new Dictionary<string, string>();
                //AddLangDict
                AddLangDict("txtAgentLevel3", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentLevel3", Lang.global_txtAgentTypeShare));                             // 太陽城存卡報表
                AddLangDict("txtAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgent", Lang.wAgent));                                           // 地區

                if (pCompNo == 0)
                    pCompaniesStr = Lang.global_txtAll;
                else {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null) {
                        pCompaniesStr = _companiesStr;
                    }
                }

                List<GetRptAgentCardCreditAmtResult> _lst = _info.GetRptAgentCardCreditAmt(pAgentCodeIn, pHolderName, pCardNo, pStatus, pLineGrp).ToList();

                string _searchAgentCode = "";
                if (!String.IsNullOrEmpty(pAgentCodeIn)) {
                    var agent = _info.GetRptAgentList(pAgentCodeIn, string.Empty).FirstOrDefault();
                    if (agent != null) {
                        _searchAgentCode = agent.wAgentCode;
                    }
                }

                __excel.LoadXlsx(_templatePath, XlsxOptions.None);
                ExcelWorksheet _ws = __excel.Worksheets[0];

                _ws.Cells["A1"].Value = __compGroupName + Lang.typeRAGENCARDCREDITAMTRPT_Report;
                // _ws.Cells["A1"].Value += ("(" + pCompaniesStr + ")");
                // _ws.Cells["B2"].Value = pAgentCName;// +((pAgentCodeIn != "") ? ("(" + pAgentCodeIn + ")") : "");
                _ws.Cells["B2"].Value = _searchAgentCode;
                if (_ws.Cells["B2"].Value.ToString() == "")
                    _ws.Cells["B2"].Value = Lang.global_txtAll;
                //_ws.Cells["M3"].Value = __compMainName;
                _ws.Cells["M2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                //_ws.Cells["B4"].Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));

                int startRow = 4;

                if (_lst.Count() > 0) {
                    var __base = 10000;
                    var options = Share.Global.OptionLst.AgentCardTypeLst.Options;

                    string _rowId = "";
                    foreach (var item in _lst) {
                        _rowId = startRow.ToString();
                        _ws.Cells["A" + _rowId].Value = item.wAgentCode;
                        _ws.Cells["B" + _rowId].Value = item.wAgentCName;
                        _ws.Cells["C" + _rowId].Value = item.wAccountType;
                        _ws.Cells["D" + _rowId].Value = langDict.FirstOrDefault(m => m.Key == item.wAgentType).Value;
                        _ws.Cells["E" + _rowId].Value = item.wMthInterestAmt == 0 ? 0 : item.wMthInterestAmt / __base;
                        _ws.Cells["F" + _rowId].Value = item.wCardNo;
                        _ws.Cells["G" + _rowId].Value = item.wHolderName;
                        _ws.Cells["H" + _rowId].Value = options.FirstOrDefault(m => m.Key == item.wType).Title;
                        _ws.Cells["I" + _rowId].Value = item.wCreditType;
                        _ws.Cells["J" + _rowId].Value = item.wTelCountryCode;
                        //_ws.Cells["" + _rowId].Value = item.wTelNo;
                        _ws.Cells["K" + _rowId].Value = item.wCreditAmt;
                        _ws.Cells["L" + _rowId].Value = pShowUsrId ? item.wUsrId : item.wUpdCName;
                        _ws.Cells["M" + _rowId].Value = item.wUpdDt;
                        _ws.Cells["N" + _rowId].Value = item.wTempCreditAmt;
                        _ws.Cells["O" + _rowId].Value = item.wTempExpireDate;
                        _ws.Cells["P" + _rowId].Value = pShowUsrId ? item.wTempUsrId : item.wTempUpdCName;
                        _ws.Cells["Q" + _rowId].Value = item.wTempUpdDt;
                        _ws.Cells["R" + _rowId].Value = item.wRemark;
                        startRow++;
                    }
                } else {
                    _ws.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }
                //if (pIsReturnStream)
                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
