using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 營運系統-->上/下數報表
    /// ExportAtRptOperateCompWLReport
    /// </summary>
    public class AtRptOperateCompWLReport : BaseActiveReport, IActiveReport {

        public AtRptOperateCompWLReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            string pShowType = "";
            string pCurrCodeType = "";
            Int64 pOperateCompRID = 0;
            if (__valCollect["pOperateCompRID"] is string) Int64.TryParse(__valCollect["pOperateCompRID"].ToString(), out pOperateCompRID);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pShowType"] is string) pShowType = __valCollect["pShowType"].ToString();
            if (__valCollect["pCurrCodeType"] is string) pCurrCodeType = __valCollect["pCurrCodeType"].ToString();

            bool _isDirectOutput = false;
            if (__valCollect["pDirectOutput"] is string) _isDirectOutput = __valCollect["pDirectOutput"].ToString() == "Y";
            var _info = new ReportInfo();
            try {
                string __comp = Lang.global_txtAll;
                string __pType = "";
                decimal _sBase = 10000;
                decimal wCompRealAmt = 0;
                string pShowTypeC = pShowType == "O" ? Lang.global_txtSettleStatusOutstanding : Lang.txtSettleStatusSettled;
                string _wCapitalCurrCode = string.Empty;
                string _wSettleCurrCode = string.Empty;
                string _currCodeCName = string.Empty;

                switch (pType) {
                    case "CUST":
                        __pType = Lang.txtCustomer;
                        break;

                    case "SHARE":
                        __pType = Lang.global_txtAgentTypeShare;
                        break;

                    case "COMP":
                        __pType = Lang.wComp;
                        break;
                }

                if (pOperateCompRID > 0) {
                    __comp = _info.GetCNameByGetMOperateCompList(pOperateCompRID, null, null, null);
                }


                List<GetRptOperateWinLossCompResult> _compLst = _info.GetRptOperateWinLossCompTable(pCurrCodeType, pType, pOperateCompRID, pAgentCodeIn, pFDate, pTDate, pShowType).Where(s => !(s.wRptType == "Z" || s.wRptType == "S" || s.wRptType == "0")).ToList();//_info.GetRptOperateWinLossCompTable("A", pType, pOperateCompRID, "", pFDate, pTDate, pShowType).Where(s => !(s.wRptType == "Z" && s.wCapitalCurrCode != null)).ToList();
                AtRptOperateCompWinLoss rptOpCompWinLossAll = new AtRptOperateCompWinLoss();

                if (_compLst.Count > 0) {
                    Dictionary<string, List<GetRptOperateWinLossCompResult>> _dict = GetRptDicitionaryByCurrCodeType(_compLst, pCurrCodeType);

                    foreach (KeyValuePair<string, List<GetRptOperateWinLossCompResult>> _itemLst in _dict) {
                        List<GetRptOperateWinLossCompResult> _lst = _itemLst.Value;
                        _wCapitalCurrCode = _itemLst.Value.Where(r => !string.IsNullOrEmpty(r.wCapitalCurrCode)).Select(s => s.wCapitalCurrCode).FirstOrDefault();
                        _wSettleCurrCode = _itemLst.Value.Where(r => !string.IsNullOrEmpty(r.wSettleCurrCode)).Select(s => s.wSettleCurrCode).FirstOrDefault();
                        _currCodeCName = string.Empty;

                        if (pCurrCodeType == "C" && !string.IsNullOrEmpty(_wCapitalCurrCode)) {
                            _currCodeCName = _wCapitalCurrCode;

                        } else if (pCurrCodeType == "S" && !string.IsNullOrEmpty(_wSettleCurrCode)) {
                            _currCodeCName = _wSettleCurrCode;
                        }

                        AtRptOperateCompWinLoss rptOperateCompWinLoss = new AtRptOperateCompWinLoss();
                        //if (pFDate != null && pTDate != null)
                        //    ((pSearchType == "B") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE)), PromptUser = false });

                        if (pFDate != null && pTDate != null)
                            rptOperateCompWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() {
                                Key = "pDate",
                                Value = Lang.txtFr + " " +
                                    ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + Lang.global_txtTo + " " +
                                    ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATE)),
                                PromptUser = false
                            });
                        #region draft
                        //to excert the negative symbol for each negative figure
                        foreach (GetRptOperateWinLossCompResult item in _lst) {
                            if (Utils.StringToDecimal(item.wCapital) != 0) {
                                item.wCapital = Utils.StringToDecimal(item.wCapital) / _sBase;
                            }
                            if (Utils.StringToDecimal(item.wRolling) != 0) {
                                item.wRolling = Utils.StringToDecimal(item.wRolling) / _sBase;
                            }

                            if (Utils.StringToDecimal(item.wWinLoss) != 0) {
                                item.wWinLoss = Utils.StringToDecimal(item.wWinLoss) / _sBase;
                            }
                            if (Utils.StringToDecimal(item.wRealWinLossHKD_Final) != 0) {
                                item.wRealWinLossHKD_Final = Utils.StringToDecimal(item.wRealWinLossHKD_Final) / _sBase;
                            }
                            if (Utils.StringToDecimal(item.wCommissionDiffHKD) != 0) {
                                item.wCommissionDiffHKD = Utils.StringToDecimal(item.wCommissionDiffHKD) / _sBase;
                            }

                            /*
                             if (!__isMacauTime) {
                                 if (item.wEndDate != null) {
                                     item.wEndDate = ((DateTime)item.wEndDate).AddHours(-8).AddHours(__timeZoneDiff);
                                     ((DateTime)item.wEndDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)item.wEndDate)) ? 1 : 0);
                                 }
                             }
                             */
                        }

                        #endregion draft

                        rptOperateCompWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                        rptOperateCompWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pComp", Value = __comp, PromptUser = false });
                        rptOperateCompWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTypeCName", Value = __pType, PromptUser = false });
                        rptOperateCompWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCodeCName", Value = _currCodeCName == string.Empty ? "" : (string.Format("{0}{1}{2}", "(", _currCodeCName, ")")), PromptUser = false });
                        rptOperateCompWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowType", Value = pShowTypeC, PromptUser = false });
                        rptOperateCompWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                        rptOperateCompWinLoss.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                        rptOperateCompWinLoss._type = pType;
                        rptOperateCompWinLoss.DataSource = _lst;//_filterLst;
                        rptOperateCompWinLoss.Run(false);
                        rptOpCompWinLossAll.Document.Pages.AddRange(rptOperateCompWinLoss.Document.Pages);
                    }

                    return ExportPDF(rptOpCompWinLossAll.Document);
                } else {
                    PrintNotRecord();
                }
            } catch (Exception ex) {
                // Response.Write(ex.Message);
                AcsUtils.ActiveReportLogAndThrowException(ex.Message, ex);
                //return new byte[0];
            }
            return EmptyPDFDocument;
        }


        private Dictionary<string, List<GetRptOperateWinLossCompResult>> GetRptDicitionaryByCurrCodeType(List<GetRptOperateWinLossCompResult> compLst, string pCurrCodeType) {
            Dictionary<string, List<GetRptOperateWinLossCompResult>> _dict = new Dictionary<string, List<GetRptOperateWinLossCompResult>>();

            if (compLst.Where(r => r.wRptType == "0").Count() == compLst.Count() || pCurrCodeType == "A") {
                foreach (GetRptOperateWinLossCompResult _rec in compLst) {
                    GetRptDictionaryByKey(_dict, _rec, "Sheet");
                }
            } else {
                #region 按貨幣分類
                if (pCurrCodeType == "C") {
                    List<string> _currCodeLis = compLst.Where(r => !string.IsNullOrEmpty(r.wCapitalCurrCName)).GroupBy(g => g.wCapitalCurrCName).Select(s => s.Key).ToList();
                    foreach (GetRptOperateWinLossCompResult _rec in compLst) {
                        GetRptDictionaryByKey(_dict, _rec, _rec.wCapitalCurrCName, _currCodeLis);
                    }

                } else if (pCurrCodeType == "S") {
                    List<string> _currCodeLis = compLst.Where(r => !string.IsNullOrEmpty(r.wSettleCurrCName)).GroupBy(g => g.wSettleCurrCName).Select(s => s.Key).ToList();
                    foreach (GetRptOperateWinLossCompResult _rec in compLst) {
                        GetRptDictionaryByKey(_dict, _rec, _rec.wSettleCurrCName, _currCodeLis);
                    }

                }
                #endregion

            }
            return _dict;

        }

        private Dictionary<string, List<GetRptOperateWinLossCompResult>> GetRptDictionaryByKey(Dictionary<string, List<GetRptOperateWinLossCompResult>> dict, GetRptOperateWinLossCompResult rec, string key, List<string> currCodeLis = null) {

            if (!string.IsNullOrEmpty(key)) {
                if (dict.ContainsKey(key)) {
                    dict[key].Add(rec);
                } else {
                    dict.Add(key, new List<GetRptOperateWinLossCompResult>() { rec });
                }
            } else {
                foreach (var item in currCodeLis) {
                    if (dict.ContainsKey(item)) {
                        dict[item].Add(rec);
                    } else {
                        dict.Add(item, new List<GetRptOperateWinLossCompResult>() { rec });
                    }
                }

            }

            return dict;
        }



    }
}