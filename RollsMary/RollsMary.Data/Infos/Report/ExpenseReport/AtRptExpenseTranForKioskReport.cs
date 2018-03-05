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
    /// Expense Tran Report
    /// </summary>
    public class AtRptExpenseTranForKioskReport : BaseActiveReport, IActiveReport {

        public AtRptExpenseTranForKioskReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            string pAgentCode = "";
            string pVoucherNo = "";
            string pRoomNo = "";
            string pExpSite = "";
            string pDate = "";
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pCompNo"] is string) if (!Int32.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo)) pCompNo = -1;
            //if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCode"] is string) pAgentCode = __valCollect["pAgentCode"].ToString();
            // if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pExpCode"] is string) pExpCode = __valCollect["pExpCode"].ToString();
            if (__valCollect["pPrtGrp"] is string) pPrtGrp = __valCollect["pPrtGrp"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());//DateTime.TryParse(__valCollect["pFDate"].ToString(), out pFDate);
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());//DateTime.TryParse(__valCollect["pTDate"].ToString(), out pTDate);
            if (__valCollect["pVoucherNo"] is string) pVoucherNo = __valCollect["pVoucherNo"].ToString();
            if (__valCollect["pRoomNo"] is string) pRoomNo = __valCollect["pRoomNo"].ToString();
            if (__valCollect["pExpSite"] is string) pExpSite = __valCollect["pExpSite"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            pLangCode = pLangCode == "" ? "zh-TW" : pLangCode;
            // pLangCode = "en-US";

            __showReturn = pShowReturn;
            pAgentCodeIn = "";
            ReportInfo _info = new ReportInfo();

            string _rptType = "rExpenseTran";
            langDict = new Dictionary<string, string>();
            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rExpenseTran");

            pDate = "(" + ((pFDate == null) ? "" : ((DateTime)pFDate).ToString(ConstantString.STR_DATE)) + " " +
                  _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.global_txtTo) + " " +
                  ((pTDate == null) ? "" : ((DateTime)pTDate).ToString(ConstantString.STR_DATE)) + ")";

            AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.txtCompany));
            AddLangDict("txtExpenseTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpenseTotal", Lang.txtExpenseTotal));
            AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate));
            AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtPrintLocation));

            AddLangDict("txtExpSite", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpSite", Lang.txtExpSite, _rptType));
            AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.txtRptExpenseTran, _rptType));                // 消費記錄報表
            AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtInvDate", Lang.wDate, _rptType));                           // 日期
            AddLangDict("txtAccountNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccountNo", Lang.txtAgentCode));                       // 戶口
            AddLangDict("txtCustName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCustName", Lang.global_txtCustName));
            AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wVoucherNo, _rptType));                       // 單編號
            AddLangDict("txtExpense", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpense", Lang.txtExpense));
            AddLangDict("txtExpTypeCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtExpTypeCode", Lang.wExpTypeCode, _rptType));         // 消費項目
            AddLangDict("txtQty", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtQty", Lang.wUnit, _rptType));                                // 數量
            AddLangDict("txtTotAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotAmount", Lang.global_txtTotalAmount, _rptType));    // 總額
            AddLangDict("txtInvDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtInvDate", Lang.wVoucherDt, _rptType));                   // 單日期
            AddLangDict("txtRoomNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRoomNo", Lang.wRoomCName, _rptType));                     // 房號
            AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.wUpdBy));
            AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.wRemark));
            AddLangDict("txtAgentExpTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentExpTotal", Lang.txtExpenseTotal, _rptType));  // 戶口總額
            AddLangDict("txtCompanySum", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompanySum", Lang.txtCompanySum, _rptType));
            AddLangDict("txtSum", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSum", Lang.txtSum, _rptType));                                // 總和
            AddLangDict("txtCompAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompAll", Lang.typeCompAll, _rptType));
            AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.global_txtAll, _rptType));

            List<GetLookUpLangResult> _lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" ||
                                                                                     q.wType == "TT_COMPANY_GRP").ToList();
            /*
            if (string.IsNullOrEmpty(pAgentCodeIn) && !string.IsNullOrEmpty(pAgentCode)) {
                var _qAgent = _info.GetMAgentKiosk(pAgentCode);
                
                if (_qAgent.Any()) {
                    pAgentCodeIn = _qAgent.FirstOrDefault().wAgentCodeIn;
                } else {
                    string _msg = "Agent Code provided: " + pAgentCode + " not exists";
                    AcsUtils.WriteEvtLog(_msg, null);
                    return PrintMsgPDFDocument(_msg);
                    // Response.Write("Agent Code provided: " + pAgentCode + " not exists");
                }
            }
            */
            if (string.IsNullOrEmpty(pAgentCodeIn) && !string.IsNullOrEmpty(pAgentCode)) {
                pAgentCodeIn = pAgentCode;
            }
            //var  _expList = _info.GetRptExpTranByFilter(pLineGrp, pCompNo, bCageCodeIn, pAgentCodeIn,
            //                                    pExpCode, pPrtGrp, pFDate, pTDate, pVoucherNo, pRoomNo, "", pExpSite, pLocationGrp, "",pLangCode)
            //                                    .OrderBy(o => o.wAgentCode).ThenByDescending(od => od.wDate).ThenByDescending(od => od.wCurDateTime).ToList();

            var _expList = _info.GetRptExpTranByFilter(pLineGrp, pCompNo, pCageCodeIn, pAgentCodeIn,
                                                pExpCode, pPrtGrp, pFDate, pTDate, pVoucherNo, pRoomNo, "", pExpSite, pLocationGrp, "", pLangCode)
                                                .OrderBy(o => o.wAgentCode).ThenByDescending(od => od.wDate).ThenByDescending(od => od.wCurDateTime).ToList();

            //if (pCompanies == "")
            //    pCompaniesStr = langDict["txtAll"];
            //else {
            //    var _rt = new RequestModels.Report.GetCompNameList_ByCompNoListRt();
            //    _rt.pCompNo = pCompanies;
            //    _rt.pLang = pLangCode;
            //    string _companiesStr = _info.GetCompNameList_ByCompNoList(_rt).FirstOrDefault().CompName;
            //    if (_companiesStr != null) {
            //        pCompaniesStr = _companiesStr;
            //    }
            //}

            if (pCageCodeIn == "")
                pCompaniesStr = langDict["txtAll"];
            else {
                var _rt = new RequestModels.Report.GetCageNameList_ByCageNoListRt();
                _rt.pCageCodeIn = pCages;
                _rt.pLang = pLangCode;
                string _companiesStr = _info.GetCageNameList_ByCageNoList(_rt).FirstOrDefault().CageName;
                if (_companiesStr != null) {
                    pCompaniesStr = _companiesStr;
                }
            }

            string _expSiteDesc = "";
            string _currentAgent = "";
            if (pExpSite == "ALL" || pExpSite == "") {
                _expSiteDesc = langDict["txtAll"];  // Lang.global_txtAll;
            } else {
                _expSiteDesc = "";
                //if (__wcf.GetMLookUp().Where(q => q.wType == "EXPSITE" && q.wCode == pExpSite).Any())
                //    _expSiteDesc = __wcf.GetMLookUp().Where(q => q.wType == "EXPSITE" && q.wCode == pExpSite).FirstOrDefault().wTitle;
                var lookUp = _info.GetRptLookUpList(string.Empty, "EXPSITE", pExpSite, "").FirstOrDefault();
                if (lookUp != null) {
                    _expSiteDesc = lookUp.wTitle;
                }
                /*
                if (_wcf.GetMLookUp().Where(q => q.wType == "EXPSITE" && q.wCode == pExpSite).Any())
                    _expSiteDesc = _wcf.GetMLookUp().Where(q => q.wType == "EXPSITE" && q.wCode == pExpSite).FirstOrDefault().wTitle;
                 * */
            }


            if (_expList.Count() > 0) {
                AtRptKioskExpenseTran rptExpenseTran = new AtRptKioskExpenseTran();

                decimal _agentExpTotal = 0;
                decimal _allTotal = 0;
                _currentAgent = _expList.FirstOrDefault().wAgentCodeIn;
                int count = 0;

                foreach (var item in _expList) {
                    if (_currentAgent == item.wAgentCodeIn) {
                        _agentExpTotal = _agentExpTotal + (item.wAmount ?? 0);
                    } else {
                        if (count > 0) {
                            _expList.ElementAt(count - 1).wAgentExpTotal = _agentExpTotal;
                            _agentExpTotal = (item.wAmount ?? 0);
                            _currentAgent = item.wAgentCodeIn;
                        }
                    }

                    _allTotal = _allTotal + (item.wAmount ?? 0);
                    count++;

                    if (pAgentCode == "") {
                        if ((count) == _expList.Count())
                            _expList.ElementAt(count - 1).wAgentExpTotal = (item.wAmount ?? 0);
                    } else {
                        if ((count) == _expList.Count())
                            _expList.ElementAt(count - 1).wAgentExpTotal = _agentExpTotal;
                    }
                }//for each

                //var _totalVar = from record in _expList
                //                group record by record.wCompCName into _tbl
                //                select new {
                //                    wCompName = _tbl.Key,
                //                    wTotal = _tbl.Sum(s => s.wAmount)
                //                };

                var _totalVar = from record in _expList
                                group record by record.wCageCName into _tbl
                                select new {
                                    wCageCName = _tbl.Key,
                                    wTotal = _tbl.Sum(s => s.wAmount)
                                };

                _totalVar = _totalVar.ToList();

                rptExpenseTran.SetParam(_expList, langDict, pLangCode);

                rptExpenseTran.DataSource = _expList;
                try {


                    rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pExpSiteDesc", Value = _expSiteDesc, PromptUser = false });
                    rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = pDate, PromptUser = false });
                    rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pTotal", Value = string.Format("{0:#,###.0;-#,###.0}", _allTotal), PromptUser = false });
                    rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                    rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = (_lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").FirstOrDefault().wTitle ?? __compGroupName), PromptUser = false });
                    rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = _info.GetLookUpLang("TT_COMPANY", pCompMainNo.ToString(), pLangCode).FirstOrDefault().wTitle, PromptUser = false });
                    rptExpenseTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                } catch (Exception ex) {
                    //  SysUtil.WriteEvtLog("error", "ActiveReport-rExpenseTranReport add Param", ex);
                    AcsUtils.WriteEvtLog(ex.Message, ex);
                    return EmptyPDFDocument;
                }

                rptExpenseTran.Run(false);
                return ExportPDF(rptExpenseTran.Document);
            } else {
                return PrintKioskNotRecord();
            }
        }
    }
}