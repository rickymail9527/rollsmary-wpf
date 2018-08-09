using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// ExportAtRptOperateWLCustReport
    /// </summary>
    public class AtRptOperateWLCustReport : BaseActiveReport, IActiveReport {

        public AtRptOperateWLCustReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            string pShowCompWinLoss = "";
            string pShowType = "";
            string pCurrCodeType = string.Empty;
            int pIntroduceMode = 0;
            Int64 pOperateCompRID = 0;
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pShowCompWinLoss"] is string) pShowCompWinLoss = __valCollect["pShowCompWinLoss"].ToString();
            if (__valCollect["pShowType"] is string) pShowType = __valCollect["pShowType"].ToString();
            if (__valCollect["pIntroduceMode"] is string) int.TryParse(__valCollect["pIntroduceMode"].ToString(), out pIntroduceMode);
            if (__valCollect["pOperateCompRID"] is string) Int64.TryParse(__valCollect["pOperateCompRID"].ToString(), out pOperateCompRID);
            if (__valCollect["pCurrCodeType"] is string) pCurrCodeType = __valCollect["pCurrCodeType"].ToString();
            var _info = new ReportInfo();
            try {
                string __comp = Lang.global_txtAll;
                string pShowTypeC = pShowType == "O" ? Lang.global_txtSettleStatusOutstanding : Lang.txtSettleStatusSettled;
                string _wCapitalCurrCode = string.Empty;
                string _wSettleCurrCode = string.Empty;
                string _currCodeCName = string.Empty;

                if (pCompNo > 0) {
                    //__comp = _wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault().wCName;
                    __comp = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                }
                //  DataTable _compTable = new DataTable();


                List<GetRptOperateWinLossCustResult> _lst = _info.GetRptOperateWinLossCust(pCurrCodeType, pAgentCodeIn, pFDate, pTDate, pShowCompWinLoss, pShowType, pIntroduceMode, pOperateCompRID).Where(q => q.wRptType == 'D').ToList();
                AtRptOperateCustWinLoss rptOpWinLossAll = new AtRptOperateCustWinLoss();
                if (_lst != null && _lst.Count > 0) {
                    Dictionary<string, List<GetRptOperateWinLossCustResult>> _dict = GetRptDicitionaryByCurrCodeType(_lst, pCurrCodeType);

                    foreach (KeyValuePair<string, List<GetRptOperateWinLossCustResult>> _itemLst in _dict) {
                        _wCapitalCurrCode = _itemLst.Value.Where(r => !string.IsNullOrEmpty(r.wCapitalCurrCode)).Select(s => s.wCapitalCurrCode).FirstOrDefault();
                        _wSettleCurrCode = _itemLst.Value.Where(r => !string.IsNullOrEmpty(r.wSettleCurrCode)).Select(s => s.wSettleCurrCode).FirstOrDefault();
                        _currCodeCName = string.Empty;

                        if (pCurrCodeType == "C" && !string.IsNullOrEmpty(_wCapitalCurrCode)) {
                            _currCodeCName = _wCapitalCurrCode;

                        } else if (pCurrCodeType == "S" && !string.IsNullOrEmpty(_wSettleCurrCode)) {
                            _currCodeCName = _wSettleCurrCode;
                        }

                        List<GetRptOperateWinLossCustResult> _OpWLlst = _itemLst.Value;

                        AtRptOperateCustWinLoss rptOperateWinLoss = new AtRptOperateCustWinLoss();
                        rptOperateWinLoss.SetParam(_OpWLlst);
                        if (pFDate != null && pTDate != null)
                            rptOperateWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE)), PromptUser = false });
                        rptOperateWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                        rptOperateWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pComp", Value = __comp, PromptUser = false });
                        rptOperateWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCodeCName", Value = _currCodeCName == string.Empty ? "" : (string.Format("{0}{1}{2}", "(", _currCodeCName, ")")), PromptUser = false });
                        rptOperateWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowType", Value = pShowTypeC, PromptUser = false });
                        rptOperateWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                        rptOperateWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

                        //rptOperateWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pFDate", Value = pFDate.ToString(), PromptUser = false });
                        //rptOperateWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTDate", Value = pTDate.ToString(), PromptUser = false });
                        //rptOperateWinLoss.SetParam(_compTable);
                        rptOperateWinLoss.DataSource = _OpWLlst;
                        rptOperateWinLoss.Run(false);
                        rptOpWinLossAll.Document.Pages.AddRange(rptOperateWinLoss.Document.Pages);
                    }
                    return ExportPDF(rptOpWinLossAll.Document);

                } else {

                    PrintNotRecord();
                }


            } catch (Exception ex) {
                //Response.Write(ex.Message);
                //return new byte[0];
                AcsUtils.ActiveReportLogAndThrowException(ex.Message, ex);
            }
            return EmptyPDFDocument;
        }

        private Dictionary<string, List<GetRptOperateWinLossCustResult>> GetRptDicitionaryByCurrCodeType(List<GetRptOperateWinLossCustResult> winLossCustLst, string pCurrCodeType) {
            Dictionary<string, List<GetRptOperateWinLossCustResult>> _dict = new Dictionary<string, List<GetRptOperateWinLossCustResult>>();

            if (winLossCustLst.Where(r => r.wRptType == '0').Count() == winLossCustLst.Count() || pCurrCodeType == "A") {
                foreach (GetRptOperateWinLossCustResult _rec in winLossCustLst) {
                    GetRptDictionaryByKey(_dict, _rec, "Sheet");
                }
            } else {
                #region 按貨幣分類
                if (pCurrCodeType == "C") {
                    List<string> _currCodeLis = winLossCustLst.Where(r => !string.IsNullOrEmpty(r.wCapitalCurrCName)).GroupBy(g => g.wCapitalCurrCName).Select(s => s.Key).ToList();
                    foreach (GetRptOperateWinLossCustResult _rec in winLossCustLst) {
                        GetRptDictionaryByKey(_dict, _rec, _rec.wCapitalCurrCName, _currCodeLis);
                    }

                } else if (pCurrCodeType == "S") {
                    List<string> _currCodeLis = winLossCustLst.Where(r => !string.IsNullOrEmpty(r.wSettleCurrCName)).GroupBy(g => g.wSettleCurrCName).Select(s => s.Key).ToList();
                    foreach (GetRptOperateWinLossCustResult _rec in winLossCustLst) {
                        GetRptDictionaryByKey(_dict, _rec, _rec.wSettleCurrCName, _currCodeLis);
                    }

                }
                #endregion

            }
            return _dict;

        }

        private Dictionary<string, List<GetRptOperateWinLossCustResult>> GetRptDictionaryByKey(Dictionary<string, List<GetRptOperateWinLossCustResult>> dict, GetRptOperateWinLossCustResult rec, string key, List<string> currCodeLis = null) {

            if (!string.IsNullOrEmpty(key)) {
                if (dict.ContainsKey(key)) {
                    dict[key].Add(rec);
                } else {
                    dict.Add(key, new List<GetRptOperateWinLossCustResult>() { rec });
                }
            } else {
                foreach (var item in currCodeLis) {
                    if (dict.ContainsKey(item)) {
                        dict[item].Add(rec);
                    } else {
                        dict.Add(item, new List<GetRptOperateWinLossCustResult>() { rec });
                    }
                }

            }

            return dict;
        }


    }
}