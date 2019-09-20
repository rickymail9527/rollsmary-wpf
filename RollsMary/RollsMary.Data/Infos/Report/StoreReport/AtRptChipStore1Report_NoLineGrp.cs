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
    /// 存碼細報表  --ok
    /// 查詢-->存碼狀況查詢-->tab存碼細/總數表->細數表
    /// ExportAtRptChipStore1
    /// </summary>
    public class AtRptChipStore1Report_NoLineGrp : BaseActiveReport, IActiveReport {

        public AtRptChipStore1Report_NoLineGrp(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {

            string _pIsInternal = "F";
            string pLocation = "";
            string pIBType = "";
            string pLang = "";
            int pCustomerRid = 0;
            string pLocationName = "";
            pCompNo = 0;
            pCompaniesStr = "";
            bool pShowUsrId = true;
            string pIsSysTran = "";
            string pIncludeInactiveAccount = "";
            if (__valCollect["pIsInternal"] is string) _pIsInternal = __valCollect["pIsInternal"].ToString();
            if (__valCollect["bCageCodeIn"] is string) bCageCodeIn = __valCollect["bCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pVoucherNo"] is string) pRefNo = __valCollect["pVoucherNo"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pCustomerRid"] is string) int.TryParse(__valCollect["pCustomerRid"].ToString(), out pCustomerRid);
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIsSysTran"] is string) pIsSysTran = __valCollect["pIsSysTran"].ToString();

            var _info = new ReportInfo();
            string _langType = "rChipStore1";
            List<GetRptLangResult> __langList = _info.GetRptLang(pLangCode, _langType);
            langDict = new Dictionary<string, string>();

            AddLangDict("txtTitle", _info.GetRptTranslatedCode(__langList, pLangCode, "txtTitle", Lang.typeCHIPSTORE1RPT_Report, _langType));                 // 存碼細報表
            AddLangDict("txtLocation", _info.GetRptTranslatedCode(__langList, pLangCode, "txtLocation", Lang.txtArea));                                 // 地區
            AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(__langList, pLangCode, "txtCurrCode", Lang.global_txtCurrency));                             // 貨幣
            AddLangDict("txtDate", _info.GetRptTranslatedCode(__langList, pLangCode, "txtDate", Lang.wDate));                                            // 日期
            AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(__langList, pLangCode, "txtPrintDate", Lang.txtPrintDate));                             // 列印日期
            AddLangDict("txtType", _info.GetRptTranslatedCode(__langList, pLangCode, "txtType", Lang.wTranType));                                         // 類型
            AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(__langList, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation));           // 列印地點
            AddLangDict("txtAgent", _info.GetRptTranslatedCode(__langList, pLangCode, "txtAgent", Lang.txtAgent));                                      // 代理
            AddLangDict("txtPage", _info.GetRptTranslatedCode(__langList, pLangCode, "txtPage", Lang.wPrtPage));                                      // 頁數
            AddLangDict("txtTime", _info.GetRptTranslatedCode(__langList, pLangCode, "txtTime", Lang.wDateTime));                                       // 時間
            AddLangDict("txtCompany", _info.GetRptTranslatedCode(__langList, pLangCode, "txtCompany", Lang.txtCompany));                                // 公司        
            AddLangDict("txtRefNo", _info.GetRptTranslatedCode(__langList, pLangCode, "txtRefNo", Lang.wRefNo));                                        // 單號碼
            AddLangDict("txtDeposit", _info.GetRptTranslatedCode(__langList, pLangCode, "txtDeposit", Lang.txtRptDeposit, _langType));                  // 存(萬)
            AddLangDict("txtWithdraw", _info.GetRptTranslatedCode(__langList, pLangCode, "txtWithdraw", Lang.txtRptWithdraw, _langType));               // 提(萬)
            AddLangDict("txtBalance", _info.GetRptTranslatedCode(__langList, pLangCode, "txtBalance", Lang.wCashChip_ToNew_Tenk, _langType));                  // 結存(萬)
            AddLangDict("txtCustomer", _info.GetRptTranslatedCode(__langList, pLangCode, "txtCustomer", Lang.txtCustomer));                             // 客人
            AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(__langList, pLangCode, "txtUpdBy", Lang.wUpdBy));                                        // 經手人
            AddLangDict("txtRemark", _info.GetRptTranslatedCode(__langList, pLangCode, "txtRemark", Lang.wRemark));                                   // 備註
            AddLangDict("GrpChip", _info.GetRptTranslatedCode(__langList, pLangCode, "GrpChip", Lang.global_txtChipTranTypeI));                                         // 存單
            AddLangDict("GrpChipB", _info.GetRptTranslatedCode(__langList, pLangCode, "GrpChipB", Lang.txtChipTranTypeB));                                      // 存卡
            AddLangDict("CapitalTranMDtl", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranMDtl", Lang.txtMSOrder));                // 月息存單
            AddLangDict("CapitalTranTypeY", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeY", Lang.txtCapitalTranTypeY));              // 食貨存卡
            AddLangDict("CapitalTranTypeS", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeS", Lang.txtHSCard));              // 股本存卡
            AddLangDict("CapitalTranTypeH", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeH", Lang.typeCAPITALTRAN_H_DTL_Core));              // 凍結存款單
            AddLangDict("CapitalTranTypeO", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeO", Lang.txtCapitalTranO));              // 營運卡
            AddLangDict("CustChipTranTypeTB", _info.GetRptTranslatedCode(__langList, pLangCode, "CustChipTranTypeTB", Lang.txtCustChipTranTypeTB));        // 電投客人存卡
            AddLangDict("CapitalTranTypeF", _info.GetRptTranslatedCode(__langList, pLangCode, "CapitalTranTypeF", Lang.txtFMSCard));              // 凍M存卡
            AddLangDict("txtFrom", _info.GetRptTranslatedCode(__langList, pLangCode, "txtFrom", Lang.txtFr));                                           // 由
            AddLangDict("txtPreliminary", _info.GetRptTranslatedCode(__langList, pLangCode, "txtPreliminary", Lang.txtPreliminary));                    // 最初
            AddLangDict("txtTo", _info.GetRptTranslatedCode(__langList, pLangCode, "txtTo", Lang.txtTo));                                               // 至
            AddLangDict("txtLatest", _info.GetRptTranslatedCode(__langList, pLangCode, "txtLatest", Lang.txtLatest));                                   // 最新
            AddLangDict("txtChipTotal", _info.GetRptTranslatedCode(__langList, pLangCode, "txtChipTotal", Lang.txtChipTotal));                          // 存碼總和
            AddLangDict("txtAll", _info.GetRptTranslatedCode(__langList, pLangCode, "txtAll", Lang.txtAll));
            AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(__langList, pLangCode, "txtSelectAll", Lang.global_txtSelectAll));
            AddLangDict("txtSuffix10K", _info.GetRptTranslatedCode(__langList, pLangCode, "txtSuffix10K", Lang.global_txtTenk));            // 10K

            List<GetLookUpLangResult> _lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" ||
                                                                                                         q.wType == "TT_COMPANY_GRP"
                                                                                                          ).ToList();


            List<GetRptChipTranDtl_WithoutLineGrpResult> _TranDataLstMain = new List<GetRptChipTranDtl_WithoutLineGrpResult>();
            if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                _TranDataLstMain = _info.GetRptChipTranDtl_NoGrp(pCompNo, pAgentCodeIn, pFDate, pTDate, pIBType, pLineGrp, pRefNo, _pIsInternal, pLocation, pCustomerRid, pIsSysTran, pIncludeInactiveAccount, pLang).ToList();

                //_TranDataLstMain = _info.GetRptChipTranDtl(0, "1000010180", Convert.ToDateTime("28/10/2014"), Convert.ToDateTime("03/06/2016"), "B", "", "", "N", "", 0, "zh-TW").ToList();
            }

            //pCurrCode = _wcf.GetCurrCode(pLocation);


            foreach (GetRptChipTranDtl_WithoutLineGrpResult _r in _TranDataLstMain) {
                _r.wUpUserName = (_r.wRptType == "D" ? _r.wUpUserName : Lang.txtSystem);

                //新SP沒提供wTranTypeDesc
                // _r.wTranTypeDesc = (_r.wRptType == "B") ? Lang.txtBFAmount + ":" : (_r.wRptType == "D") ? "" : (_r.wRptType == "S") ? Lang.global_txtBalance + ":" : "";

                /* Disabled for OP#21374 Bug: 存卡細數報表顯示
                if (_prevAgentCode == _r.wAgentCode)
                    _r.wAgentCode = "";
                else
                    _prevAgentCode = _r.wAgentCode;

                if (_prevAgentName == _r.wAgentName)
                    _r.wAgentName = "";
                else
                    _prevAgentName = _r.wAgentName;
				*/

                if (!__isMacauTime) {
                    if (_r.wTranDate != null) {
                        _r.wTranDate = ((DateTime)_r.wTranDate).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)_r.wTranDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_r.wTranDate)) ? 1 : 0);
                    }
                }
            }

            if (_TranDataLstMain.Count() > 0) {
                var _Currlst = from q in _TranDataLstMain
                               group q.wCurrCode
                               by new { q.wCurrCode };

                AtRptChipTran2_WithoutLineGrp rpt_cs1Main = new AtRptChipTran2_WithoutLineGrp();
                AtRptChipTran2Invoice_WithoutLineGrp _rptChipTran2InvoiceMain = new AtRptChipTran2Invoice_WithoutLineGrp();
                ((DataDynamics.ActiveReports.Label)_rptChipTran2InvoiceMain.Sections["pageHeader"].Controls["hRefNo"]).Text = (pSearchType == "F") ? Lang.txtIOURefNo : Lang.wRefNo;
                ((DataDynamics.ActiveReports.TextBox)rpt_cs1Main.Sections["pageHeader"].Controls["tbAgent"]).Text = (pSearchType == "TB") ? Lang.txtCustomer : Lang.txtAgent;

                // Loop and Gen report
                int tmpcheck = 0;

                foreach (var _Curr in _Currlst) {
                    AtRptChipTran2_WithoutLineGrp rpt_cs1 = new AtRptChipTran2_WithoutLineGrp();
                    AtRptChipTran2Invoice_WithoutLineGrp _rptChipTran2Invoice = new AtRptChipTran2Invoice_WithoutLineGrp();
                    if (tmpcheck == 0) {
                        rpt_cs1 = rpt_cs1Main;
                        _rptChipTran2Invoice = _rptChipTran2InvoiceMain;
                    }

                    List<GetRptChipTranDtl_WithoutLineGrpResult> _TranDataLst = _TranDataLstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                    if (pSearchType == "B" || pSearchType == "TB") {
                        rpt_cs1.SetParam(_TranDataLst, langDict);
                        //rpt_cs1.DataSource = _TranDataLst;
                    } else {
                        _rptChipTran2Invoice.SetParam(_TranDataLst, langDict, pShowUsrId);
                        //_rptChipTran2Invoice.DataSource = _TranDataLst;
                    }

                    ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).DataSource = _TranDataLst;

                    if (pFDate != null && pTDate != null) {
                        string _sDateRange = Lang.txtFr + " " + ((pFDate == null) ? Lang.txtPreliminary : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE)) + " " + Lang.global_txtTo + " " + ((pTDate == null) ? Lang.txtLatest : pTDate.Value.ToString(ConstantString.STR_DATEMINUTE));
                        if (pLangCode != "zh-TW")
                            _sDateRange = pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " To " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);

                        ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pDate", Value = _sDateRange, PromptUser = false });
                    }
                    ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });

                    ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLineGrp", Value = pLineGrp, PromptUser = false });

                    ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() {
                        Key = "pSearchType",
                        Value = pSearchType == "I" ? langDict["GrpChip"] :
                            (pSearchType == "B" ? langDict["GrpChipB"] :
                            (pSearchType == "M" ? langDict["CapitalTranMDtl"] :
                            (pSearchType == "Y" ? langDict["CapitalTranTypeY"] :
                            (pSearchType == "S" ? langDict["CapitalTranTypeS"] :
                            (pSearchType == "H" ? langDict["CapitalTranTypeH"] :
                            (pSearchType == "O" ? langDict["CapitalTranTypeO"] :
                            (pSearchType == "TB" ? langDict["CustChipTranTypeTB"] : langDict["CapitalTranTypeF"]))))))),
                        PromptUser = false
                    });

                    if (pLangCode != "zh-TW") {
                        if (pLocation == "")   // Select All
                            pLocationName = langDict["txtSelectAll"];
                        else {
                            pLocationName = _info.GetRptLookUpList(pLineGrp, "COUNTRY", pLocation, "Y").FirstOrDefault().wDescr ?? pLocationName;
                        }
                    }

                    if (pSearchType == "TB")
                        rpt_cs1.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgent", Value = _TranDataLst.FirstOrDefault().wDepositor + "(" + _TranDataLst.FirstOrDefault().wTelbCustomerID + ")", PromptUser = false });
                    else
                        ((pSearchType == "B") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgent", Value = _TranDataLst.FirstOrDefault().wAgentName + "(" + _TranDataLst.FirstOrDefault().wAgentCode + ")", PromptUser = false });

                    ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = (_lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").FirstOrDefault().wTitle ?? __compGroupName) + " " + langDict["txtTitle"], PromptUser = false });

                    ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCode", Value = _info.GetLookUpLang("TT_CURRENCY", _Curr.Key.wCurrCode, pLangCode).FirstOrDefault().wTitle, PromptUser = false });

                    ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pLocationName", Value = pLocationName, PromptUser = false });
                    ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = _info.GetLookUpLang("TT_COMPANY", pCompMainNo.ToString(), pLangCode).FirstOrDefault().wTitle, PromptUser = false });
                    ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });

                    ((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1 : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2Invoice).Run(false);

                    if (tmpcheck > 0) {
                        rpt_cs1Main.Document.Pages.AddRange(rpt_cs1.Document.Pages);
                        _rptChipTran2InvoiceMain.Document.Pages.AddRange(_rptChipTran2Invoice.Document.Pages);
                    }
                    tmpcheck++;
                }
                //if (pSearchType == "B" || pSearchType == "TB")
                //    rpt_cs1Main.Run(false);
                //else
                //    _rptChipTran2InvoiceMain.Run(false);

                return ExportPDF(((pSearchType == "B" || pSearchType == "TB") ? (DataDynamics.ActiveReports.ActiveReport)rpt_cs1Main : (DataDynamics.ActiveReports.ActiveReport)_rptChipTran2InvoiceMain).Document);
            } else {
                if (pKioskType == "Y")
                    return PrintKioskNotRecord();
                else
                    return PrintNotRecord();
            }
        }
    }
}