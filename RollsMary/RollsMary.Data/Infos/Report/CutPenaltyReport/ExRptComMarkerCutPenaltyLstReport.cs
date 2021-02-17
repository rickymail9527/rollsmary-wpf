using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;


namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 綜合截息現況列表
    /// </summary>
    public class ExRptComMarkerCutPenaltyLstReport : BaseExcelReport, IExcelReport {
        public ExRptComMarkerCutPenaltyLstReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pLocationName = "";
            string pShowByCurrCode = "N";

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pSelectedCompany = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowOverDueOnly"] is string) pShowOverDueOnly = __valCollect["pShowOverDueOnly"].ToString();
            if (__valCollect["pSettleDate"] is string) DateTime.TryParse(__valCollect["pSettleDate"].ToString(), out pSettleDate);
            if (__valCollect["pShowLineGrp"] is string) pShowLineGrp = __valCollect["pShowLineGrp"].ToString();
            if (__valCollect["pIncludeOthLineGrp"] is string) pIncludeOthLineGrp = __valCollect["pIncludeOthLineGrp"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pRollSource"] is string) pRollSource = __valCollect["pRollSource"].ToString();
            if (__valCollect["pShowByCurrCode"] is string) pShowByCurrCode = __valCollect["pShowByCurrCode"].ToString();
            if (__valCollect["pIncludeNonSettle"] is string) pIncludeNonSettle = __valCollect["pIncludeNonSettle"].ToString();

            try {
                ReportInfo _info = new ReportInfo();

                List<GetRptMarkerCutPenalty_AA77770_ChipTranSumResult> _AA77770Lst = _info.GetRptMarkerCutPenalty_AA77770_ChipTranSum("", pLineGrp, pLocation, pLocationGrp, pShowByCurrCode);

                #region 借貸
                List<GetRptMarkerCutPenaltyListResult> _markerAllLst = _info.GetRptMarkerCutPenaltyList(pAgentCodeIn, pSelectedCompany, pCages, pRefNo, pShowSubLevel, pLineGrp, pShowOverDueOnly,
                                                                       pSettleDate, pShowLineGrp, pIncludeOthLineGrp, pType, pRollSource, pIncludeInactiveAccount);

                langDict = new Dictionary<string, string>();
                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMarkerCutPenaltyLstReport");
                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRMARKERCUTPENALTYLSTRPT_Report, "rMarkerCutPenaltyLstReport"));//借貸截息現況列表
                AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea, "rMarkerCutPenaltyLstReport"));//地區
                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.wCurrCode, "rMarkerCutPenaltyLstReport"));//貨幣
                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate, "rMarkerCutPenaltyLstReport"));//日期
                AddLangDict("txtCompCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompCName", Lang.global_txtCageCName, "rMarkerCutPenaltyLstReport"));//廳名
                AddLangDict("txtLineGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLineGrp", Lang.txtLineGrp, "rMarkerCutPenaltyLstReport")); //線組
                AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", Lang.txtAgentCode, "rMarkerCutPenaltyLstReport"));//戶號
                AddLangDict("txtAgentCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCName", Lang.txtAgentCName, "rMarkerCutPenaltyLstReport"));//戶口名稱
                AddLangDict("txtBorrower", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBorrower", Lang.wBorrower, "rMarkerCutPenaltyLstReport"));//借款人
                AddLangDict("txtRealCustName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRealCustName", Lang.txtHasRealCustName, "rMarkerCutPenaltyLstReport"));//有實名登記客人名稱
                AddLangDict("txtCurDateTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurDateTime", Lang.txtMarkTime, "rMarkerCutPenaltyLstReport"));//貸款時間
                AddLangDict("txtPenaltyDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPenaltyDate", Lang.txtPenaltyDate, "rMarkerCutPenaltyLstReport"));//罰息日期
                AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wVoucherNo, "rMarkerCutPenaltyLstReport"));//單編號
                AddLangDict("txtPenaltyRate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPenaltyRate", Lang.txtPenaltyRate, "rMarkerCutPenaltyLstReport"));//息率
                AddLangDict("txtOutstanding", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOutstanding", Lang.txtOutstandingAmt, "rMarkerCutPenaltyLstReport"));//尚欠金額
                AddLangDict("txtOutstanding_Round", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOutstanding_Round", Lang.txtOutstanding_Round, "rMarkerCutPenaltyLstReport"));//尚欠金額(四捨5入)
                AddLangDict("txtOutstanding_Penalty", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOutstanding_Penalty", Lang.txtOutstanding_Penalty, "rMarkerCutPenaltyLstReport"));//尚欠金額利息
                AddLangDict("txtFreezeAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFreezeAmt", Lang.txtRptFreezeAmt, "rMarkerCutPenaltyLstReport"));//凍結
                AddLangDict("txtRptFreezeAmt_Round", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRptFreezeAmt_Round", Lang.txtRptFreezeAmt_Round, "rMarkerCutPenaltyLstReport"));//凍結金額(四捨5入)
                AddLangDict("txtRptFreezeAmt_Penalty", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRptFreezeAmt_Penalty", Lang.txtRptFreezeAmt_Penalty, "rMarkerCutPenaltyLstReport"));//凍結金額利息
                AddLangDict("txtFreezeOutstanding", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFreezeOutstanding", Lang.txtFreezeOutstanding, "rMarkerCutPenaltyLstReport"));//扣後尚欠
                AddLangDict("txtFreezeOutstanding_Round", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFreezeOutstanding_Round", Lang.txtFreezeOutstanding_Round, "rMarkerCutPenaltyLstReport"));//扣後尚欠(四捨5入)
                AddLangDict("txtFreezeOutstanding_Penalty", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFreezeOutstanding_Penalty", Lang.txtFreezeOutstanding_Penalty, "rMarkerCutPenaltyLstReport"));//扣後尚欠利息
                AddLangDict("txtUplvlAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUplvlAgent", Lang.txtUpperAgent, "rMarkerCutPenaltyLstReport"));//上線
                AddLangDict("txtDirectCredit_AgentCode_Display", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDirectCredit_AgentCode_Display", Lang.txtDirectCredit_AgentCode_Display, "rMarkerCutPenaltyLstReport"));//直接授信戶號
                AddLangDict("txtDirectCredit_AgentCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDirectCredit_AgentCName", Lang.txtDirectCredit_AgentCName, "rMarkerCutPenaltyLstReport")); //直接授信戶口名稱
                AddLangDict("txtDirectCredit_CreditDay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDirectCredit_CreditDay", Lang.txtDirectCredit_CreditDay, "rMarkerCutPenaltyLstReport"));//天期
                AddLangDict("txtDiffCreditDay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDiffCreditDay", Lang.txtDiffCreditDay, "rMarkerCutPenaltyLstReport"));//天期差
                AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", Lang.global_txtTypeCode, "rMarkerCutPenaltyLstReport"));//類型
                AddLangDict("txtIOUSource", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUSource", Lang.wRollSource, "rMarkerCutPenaltyLstReport"));//借貸來源
                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.wRemark, "rMarkerCutPenaltyLstReport"));//備註
                AddLangDict("txtDays", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDays", Lang.txtRollingPeriod_DAY, "rMarkerCutPenaltyLstReport"));//日數
                AddLangDict("txtDeadline", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDeadline", Lang.wExpirePeriod, "rMarkerCutPenaltyLstReport"));//限期
                AddLangDict("txtOverdue", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverdue", Lang.global_txtTtlExpireOutstanding, "rMarkerCutPenaltyLstReport"));//過期
                AddLangDict("txtBelongTo_DirectCredit_CreditDay", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBelongTo_DirectCredit_CreditDay", Lang.txtBelongTo_DirectCredit_CreditDay, "rMarkerCutPenaltyLstReport"));//屬授信天期
                AddLangDict("txtBelongTo_DirectCredit_DiffAmt_Round", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBelongTo_DirectCredit_DiffAmt_Round", Lang.txtBelongTo_DirectCredit_DiffAmt_Round, "rMarkerCutPenaltyLstReport"));//屬授信天期差金額(四捨五入)
                AddLangDict("txtBelongTo_DirectCredit_DiffPenalty", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBelongTo_DirectCredit_DiffPenalty", Lang.txtBelongTo_DirectCredit_DiffPenalty, "rMarkerCutPenaltyLstReport"));//屬授信天期差利息

                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord, "rMarkerCutPenaltyLstReport"));//沒有記錄
                AddLangDict("txtGrandTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrandTotal", Lang.txtTotal, "rMarkerCutPenaltyLstReport")); //總計
                AddLangDict("txtSubTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSubTotal", Lang.txtSubTotal, "rMarkerCutPenaltyLstReport"));//小計
                AddLangDict("txt10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txt10K", Lang.global_txtTenk, "rMarkerCutPenaltyLstReport"));//萬
                AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rMarkerCutPenaltyLstReport"));//全選
                AddLangDict("txtOverdueMarkerM", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverdueMarkerM", Lang.global_optMarker_M, "rMarkerCutPenaltyLstReport"));//過期M
                AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.txtAll, "rMarkerCutPenaltyLstReport")); //全部

                AddLangDict("txtMarkerCutPenaltyTotalRpt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMarkerCutPenaltyTotalRpt", Lang.txtMarkerCutPenaltyTotalRpt, "rMarkerCutPenaltyLstReport"));//借貸截息現況總表
                AddLangDict("txtAgentLineGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentLineGrp", Lang.txtAgentLineGrp, "rMarkerCutPenaltyLstReport"));//代理線組
                AddLangDict("txtShareLineGrp", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtShareLineGrp", Lang.txtShareLineGrp, "rMarkerCutPenaltyLstReport"));//股東線組
                AddLangDict("txtReducePenaltyRate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtReducePenaltyRate", Lang.txtReducePenaltyRate, "rMarkerCutPenaltyLstReport"));//減息率(或舊數)
                AddLangDict("txtCashM", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCashM", Lang.txtCashM, "rMarkerCutPenaltyLstReport"));//現金M
                AddLangDict("txtDayOrMonthSettle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDayOrMonthSettle", Lang.txtDayOrMonthSettle, "rMarkerCutPenaltyLstReport"));//日結/月結數
                AddLangDict("txtHoldCommNoCollect", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtHoldCommNoCollect", Lang.txtHoldCommNoCollect, "rMarkerCutPenaltyLstReport"));//HOLD佣不收
                AddLangDict("txtAA77770FreezeAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAA77770FreezeAmt", Lang.txtAA77770FreezeAmt, "rMarkerCutPenaltyLstReport"));//AA77770凍結
                AddLangDict("txtChipFreezeAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChipFreezeAmt", Lang.txtChipFreezeAmt, "rMarkerCutPenaltyLstReport"));//存卡凍結
                AddLangDict("txtCompNoCollect", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompNoCollect", Lang.txtCompNoCollect, "rMarkerCutPenaltyLstReport"));//公司不收
                AddLangDict("txtTotalCapital", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotalCapital", Lang.txtTotalCapital, "rMarkerCutPenaltyLstReport"));//總本金
                AddLangDict("txtCurDayPenalty", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurDayPenalty", Lang.txtCurDayPenalty, "rMarkerCutPenaltyLstReport"));//當日利息數
                AddLangDict("txtCompanyTotalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompanyTotalAmt", Lang.txtCompanyTotalAmt, "rMarkerCutPenaltyLstReport"));//公司總數
                AddLangDict("txtSumAgentAndShareAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSumAgentAndShareAmt", Lang.txtSumAgentAndShareAmt, "rMarkerCutPenaltyLstReport"));//綜合(代理+股東)

                //AddLangDict("txtComMarkerCutPenaltyTotalRpt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtComMarkerCutPenaltyTotalRpt", Lang.txtComMarkerCutPenaltyTotalRpt, "rComMarkerCutPenaltyLstReport"));//綜合截息現況總表

                foreach (RollSourceModel iou in RollSource.Options_RollSource_All)
                    AddLangDict(iou.Key, _info.GetRptTranslatedCode(_langLst, pLangCode, iou.Key, iou.Title, "rMarkerCutPenaltyLstReport"));

                Dictionary<string, List<GetRptMarkerCutPenaltyListResult>> _dict = new Dictionary<string, List<GetRptMarkerCutPenaltyListResult>>();

                if (!__isMacauTime && _markerAllLst.Count() > 0) {
                    foreach (GetRptMarkerCutPenaltyListResult _rec in _markerAllLst) {
                        if (_rec.wCurDateTime != null) {
                            _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                        }

                        if (_rec.wPenaltyDate != null) {
                            _rec.wPenaltyDate = ((DateTime)_rec.wPenaltyDate).AddHours(-8).AddHours(__timeZoneDiff);
                            ((DateTime)_rec.wPenaltyDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wPenaltyDate)) ? 1 : 0);
                        }
                    }
                }

                List<string> _markerSheetKeys = (from p in _markerAllLst
                                                 select (string.IsNullOrWhiteSpace(p.wCurrCode) ? "" : p.wCurrCode)).Distinct().ToList();

                if (_markerSheetKeys.Count == 0) {
                    //因為考慮到如果沒記錄的話，要畫界面，所以加了一條空記錄去畫界面
                    _markerSheetKeys.Add(string.Empty);
                }

                if (pLangCode == "en-GB") {
                    if (pLocation == "")   // Select All
                        pLocationName = langDict["txtSelectAll"];
                    else {
                        pLocationName = _info.GetRptLookUpList(pShowLineGrp, "COUNTRY", pLocation, "Y").FirstOrDefault().wDescr ?? pLocationName;
                    }
                }


                string _templatePath = __currDirectory + "ExcelTemplate\\RptComMarkerCutPenaltyLst.xlsx";
                __excel = ExcelFile.Load(_templatePath);

                #region 借貸截息現況總表


                ExcelWorksheet _tempMarkerTotalWS = __excel.Worksheets[0];

                foreach (string _item in _markerSheetKeys) {
                    ExcelWorksheet _totalWS = __excel.Worksheets.AddCopy(pSettleDate.ToString(ConstantString.STR_DATE) + " " + langDict["txtMarkerCutPenaltyTotalRpt"] + (string.IsNullOrEmpty(_item) ? "" : ("-" + _item)), _tempMarkerTotalWS);
                    SetMarkerWorkSheetTotal(_totalWS, _markerAllLst.Where(x => x.wCurrCode == _item).ToList(), _item, _AA77770Lst.Where(s => s.wIBType == "FI" && s.wCurrCode == _item).ToList());
                }
                #endregion

                #region 借貸截息現況列表
                ExcelWorksheet _tempMarkerWS = __excel.Worksheets[1];

                foreach (string _item in _markerSheetKeys) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(langDict["txtTitle"] + (string.IsNullOrEmpty(_item) ? "" : ("-" + _item)), _tempMarkerWS);
                    SetMarkerWorkSheetDetail(_ws, _markerAllLst.Where(x => x.wCurrCode == _item).ToList(), _item, pLocationName, pShowOverDueOnly);
                }
                #endregion

                #endregion

                //2019-08-19 IsTelB時隱藏營運和海外
                if (!base.__IsTelB) {
                    #region 營運&海外 
                    string[] pTypes = new string[] { "Y", "F" };
                    foreach (var _pType in pTypes) {
                        List<GetRptSpecialMarkerCutPenaltyLstResult> _specialMarkerAllLst = _info.GetRptSpecialMarkerCutPenaltyLst(pAgentCodeIn, pSelectedCompany, pCages, pRefNo, pShowSubLevel, pLineGrp, pShowOverDueOnly,
                                                                      pSettleDate, pShowLineGrp, pIncludeOthLineGrp, _pType, pShowByCurrCode, pIncludeNonSettle, pIncludeInactiveAccount).Where(x => x.wOutstanding_10k != 0).ToList();
                        if (!__isMacauTime && _specialMarkerAllLst.Count() > 0) {
                            foreach (GetRptSpecialMarkerCutPenaltyLstResult _rec in _specialMarkerAllLst) {
                                if (_rec.wLoanDateTime != null) {
                                    _rec.wLoanDateTime = ((DateTime)_rec.wLoanDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                    ((DateTime)_rec.wLoanDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wLoanDateTime)) ? 1 : 0);
                                }
                                if (_rec.wCheckOutDateTime != null) {
                                    _rec.wCheckOutDateTime = ((DateTime)_rec.wCheckOutDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                    ((DateTime)_rec.wCheckOutDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCheckOutDateTime)) ? 1 : 0);
                                }
                                if (_rec.wPenaltyDate != null) {
                                    _rec.wPenaltyDate = ((DateTime)_rec.wPenaltyDate).AddHours(-8).AddHours(__timeZoneDiff);
                                    ((DateTime)_rec.wPenaltyDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wPenaltyDate)) ? 1 : 0);
                                }
                            }
                        }

                        List<string> _specialMarkerSheetKeys = (from p in _specialMarkerAllLst
                                                                select (string.IsNullOrWhiteSpace(p.wCurrCode) ? "" : p.wCurrCode)).Distinct().ToList();

                        if (_specialMarkerSheetKeys.Count == 0) {
                            //因為考慮到如果沒記錄的話，要畫界面，所以加了一條空記錄去畫界面
                            _specialMarkerSheetKeys.Add(string.Empty);
                        }

                        #region 營運/海外 借貸截息現況總表
                        ExcelWorksheet _tempSpecialMarkerTotalWS = __excel.Worksheets[0];

                        foreach (string _item in _specialMarkerSheetKeys) {
                            ExcelWorksheet _totalWS = __excel.Worksheets.AddCopy(pSettleDate.ToString(ConstantString.STR_DATE) + " " + (_pType == "Y" ? Lang.txtOpSpecMarkerCutPenaltyTotalRpt : Lang.txtForSpecMarkerCutPenaltyTotalRpt) + (string.IsNullOrEmpty(_item) ? "" : ("-" + _item)), _tempSpecialMarkerTotalWS);
                            SetSpecialMarkerWorkSheetTotal(_totalWS, _specialMarkerAllLst.Where(x => x.wCurrCode == _item).ToList(), _item, _AA77770Lst.Where(s => s.wIBType == (_pType == "Y" ? "FY" : "FF") && s.wCurrCode == _item).ToList(), _pType);
                        }
                        #endregion

                        #region 營運/海外 借貸截息現況列表
                        ExcelWorksheet _tempSpecialMarkerWS = __excel.Worksheets[2];

                        foreach (string _item in _specialMarkerSheetKeys) {
                            ExcelWorksheet _ws = __excel.Worksheets.AddCopy((_pType == "Y" ? Lang.typeROPSPECMARKERCUTPENALTYLSTRPT_Report : Lang.typeRFORSPECMARKERCUTPENALTYLSTRPT_Report) + (string.IsNullOrEmpty(_item) ? "" : ("-" + _item)), _tempSpecialMarkerWS);
                            SetSpecialMarkerWorkSheetDetail(_ws, _specialMarkerAllLst.Where(x => x.wCurrCode == _item).ToList(), _item, pLocationName, pShowOverDueOnly, _pType);
                        }
                        #endregion
                    }
                    #endregion
                }

                __excel.Worksheets[2].Delete();
                __excel.Worksheets[1].Delete();
                __excel.Worksheets[0].Delete();

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }

        private void SetMarkerWorkSheetTotal(ExcelWorksheet pWS, List<GetRptMarkerCutPenaltyListResult> pLst, string pCurrCode, List<GetRptMarkerCutPenalty_AA77770_ChipTranSumResult> pAA77770Lst) {
            pWS.Cells["A1"].Value = langDict["txtDate"];//日期
            pWS.Cells["A2"].Value = langDict["txtMarkerCutPenaltyTotalRpt"] + (string.IsNullOrEmpty(pCurrCode) ? "" : ("-" + pCurrCode));//Title
            pWS.Cells["B1"].Value = pSettleDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//日期

            int _totalStartRow = 4;
            string _totalStartRowStr = _totalStartRow.ToString();

            #region 代理線組
            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Merged = true;//合併
            pWS.Cells["A" + _totalStartRow.ToString()].Value = langDict["txtAgentLineGrp"];//代理線組
            pWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(204, 192, 218));//背景顏色

            _totalStartRow = _totalStartRow + 2;
            _totalStartRowStr = _totalStartRow.ToString();

            pWS.Cells["A" + _totalStartRowStr].Value = langDict["txtLineGrp"];//線組
            pWS.Cells["B" + _totalStartRowStr].Value = langDict["txtOutstanding_Round"];//尚欠金額(四捨5入)
            pWS.Cells["C" + _totalStartRowStr].Value = langDict["txtReducePenaltyRate"];//減息率(或舊數)
            pWS.Cells["D" + _totalStartRowStr].Value = "Credit";//Credit
            pWS.Cells["E" + _totalStartRowStr].Value = langDict["txtCashM"];//現金M
            pWS.Cells["F" + _totalStartRowStr].Value = langDict["txtDayOrMonthSettle"];//日結/月結數
            pWS.Cells["G" + _totalStartRowStr].Value = langDict["txtBelongTo_DirectCredit_DiffAmt_Round"];//屬授信天期差金額(四捨5入)
            pWS.Cells["H" + _totalStartRowStr].Value = langDict["txtHoldCommNoCollect"];//HOLD佣不收
            pWS.Cells["I" + _totalStartRowStr].Value = langDict["txtAA77770FreezeAmt"];//AA77770凍結
            pWS.Cells["J" + _totalStartRowStr].Value = langDict["txtRptFreezeAmt_Round"];//凍結金額(四捨5入)
            pWS.Cells["K" + _totalStartRowStr].Value = langDict["txtChipFreezeAmt"];//存卡凍結
            pWS.Cells["L" + _totalStartRowStr].Value = langDict["txtCompNoCollect"];//公司不收
            pWS.Cells["M" + _totalStartRowStr].Value = langDict["txtTotalCapital"];//總本金
            pWS.Cells["N" + _totalStartRowStr].Value = langDict["txtCurDayPenalty"];//當日利息數
            pWS.Cells["P" + _totalStartRowStr].Value = langDict["txtRemark"];//備註

            //背景顏色
            pWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 0));
            pWS.Cells["B" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(230, 184, 183));
            pWS.Cells["C" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["D" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["E" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["F" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["G" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 192, 0));
            pWS.Cells["H" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["I" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["J" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
            pWS.Cells["K" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["L" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["M" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["N" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["O" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["P" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));

            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

            _totalStartRow++;
            _totalStartRowStr = _totalStartRow.ToString();

            List<string> _agent_ShareGrpLst = new List<string>();
            List<GetRptMarkerCutPenaltyListResult> _agentLineGrp_Lst = pLst.Where(s => s.wLineGrpName == "代理線組").ToList();
            if (_agentLineGrp_Lst != null && _agentLineGrp_Lst.Count > 0) {
                _agent_ShareGrpLst = _agentLineGrp_Lst.Select(s => s.wShareGrp).Distinct().ToList();
                foreach (string _shareGrp in _agent_ShareGrpLst) {
                    pWS.Cells["A" + _totalStartRowStr].Value = _shareGrp;//線組
                    pWS.Cells["B" + _totalStartRowStr].Value = _agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wOutstanding_10k_Round ?? 0);//尚欠金額(四捨5入
                    pWS.Cells["G" + _totalStartRowStr].Value = _agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wBelongTo_DirectCredit_DiffAmt_10k_Round ?? 0); ;//屬授信天期差金額(四捨5入)
                    pWS.Cells["H" + _totalStartRowStr].Value = _agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp && s.wRollSource == "HOLD_COMM").Sum(p => p.wFreezeAmtOutstanding_10k_Round ?? 0);//HOLD佣不收
                    pWS.Cells["I" + _totalStartRowStr].Value = pAA77770Lst.Where(s => s.wLineGrpName == "代理線組" && s.wShareGrp == _shareGrp).Select(p => p.wTranAmt_Round).FirstOrDefault();//AA77770凍結
                    pWS.Cells["J" + _totalStartRowStr].Value = _agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wFreezeAmt_10k_Round ?? 0);//凍結金額(四捨5入)

                    pWS.Cells["M" + _totalStartRowStr].Formula = String.Format("=B{0}-SUM(C{0}:L{0})", _totalStartRowStr);//總本金
                    pWS.Cells["N" + _totalStartRowStr].Formula = String.Format("=M{0}*10", _totalStartRowStr);//當日利息數

                    pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

                    _totalStartRow++;
                    _totalStartRowStr = _totalStartRow.ToString();
                }

                pWS.Cells["O" + (_totalStartRow - _agent_ShareGrpLst.Count).ToString()].Formula = String.Format("=SUM(N{0}:N{1})", _totalStartRow - _agent_ShareGrpLst.Count, _totalStartRow - 1);//總數
                pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1 - _agent_ShareGrpLst.Count, 14, _totalStartRow - 2, 14).Merged = true;//合併
            }

            char[] _ALChars = "BCDEFGHIJKLMN".ToCharArray();
            int _agentTotalSumStartRow = _totalStartRow - _agent_ShareGrpLst.Count;
            int _agentTotalSumEndRow = _totalStartRow - 1;
            string _agentTotalStartRowStr = _totalStartRowStr;
            pWS.Cells["A" + _totalStartRowStr].Value = langDict["txtCompanyTotalAmt"];//公司總數
            foreach (var _char in _ALChars) {
                if (_agent_ShareGrpLst.Count > 0) {
                    pWS.Cells[_char.ToString() + _totalStartRowStr].Formula = String.Format("=SUM({0}{1}:{0}{2})", _char, _agentTotalSumStartRow, _agentTotalSumEndRow);
                } else {
                    pWS.Cells[_char.ToString() + _totalStartRowStr].Value = 0;
                }
                pWS.Cells[_char.ToString() + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;
            }
            if (_agent_ShareGrpLst.Count > 0) {
                pWS.Cells["O" + _totalStartRowStr].Formula = String.Format("=SUM(O{0})", _agentTotalSumStartRow);
            } else {
                pWS.Cells["O" + _totalStartRowStr].Value = 0;
            }
            pWS.Cells["O" + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;

            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框
            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));//背景顏色
            #endregion

            _totalStartRow = _totalStartRow + 2;
            _totalStartRowStr = _totalStartRow.ToString();

            #region 股東線組
            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Merged = true;//合併
            pWS.Cells["A" + _totalStartRow.ToString()].Value = langDict["txtShareLineGrp"];//股東線組
            pWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(204, 192, 218));//背景顏色

            _totalStartRow = _totalStartRow + 2;
            _totalStartRowStr = _totalStartRow.ToString();

            pWS.Cells["A" + _totalStartRowStr].Value = langDict["txtLineGrp"];//線組
            pWS.Cells["B" + _totalStartRowStr].Value = langDict["txtOutstanding_Round"];//尚欠金額(四捨5入)
            pWS.Cells["C" + _totalStartRowStr].Value = langDict["txtReducePenaltyRate"];//減息率(或舊數)
            pWS.Cells["D" + _totalStartRowStr].Value = "Credit";//Credit
            pWS.Cells["E" + _totalStartRowStr].Value = langDict["txtCashM"];//現金M
            pWS.Cells["F" + _totalStartRowStr].Value = langDict["txtDayOrMonthSettle"];//日結/月結數
            pWS.Cells["G" + _totalStartRowStr].Value = langDict["txtBelongTo_DirectCredit_DiffAmt_Round"];//屬授信天期差金額(四捨5入)
            pWS.Cells["H" + _totalStartRowStr].Value = langDict["txtHoldCommNoCollect"];//HOLD佣不收
            pWS.Cells["I" + _totalStartRowStr].Value = langDict["txtAA77770FreezeAmt"];//AA77770凍結
            pWS.Cells["J" + _totalStartRowStr].Value = langDict["txtRptFreezeAmt_Round"];//凍結金額(四捨5入)
            pWS.Cells["K" + _totalStartRowStr].Value = langDict["txtChipFreezeAmt"];//存卡凍結
            pWS.Cells["L" + _totalStartRowStr].Value = langDict["txtCompNoCollect"];//公司不收
            pWS.Cells["M" + _totalStartRowStr].Value = langDict["txtTotalCapital"];//總本金
            pWS.Cells["N" + _totalStartRowStr].Value = langDict["txtCurDayPenalty"];//當日利息數
            pWS.Cells["P" + _totalStartRowStr].Value = langDict["txtRemark"];//備註

            //背景顏色
            pWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 0));
            pWS.Cells["B" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(230, 184, 183));
            pWS.Cells["C" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["D" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["E" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["F" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["G" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 192, 0));
            pWS.Cells["H" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["I" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["J" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
            pWS.Cells["K" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["L" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["M" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["N" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["O" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["P" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));

            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

            _totalStartRow++;
            _totalStartRowStr = _totalStartRow.ToString();

            List<string> _share_ShareGrpLst = new List<string>();
            List<GetRptMarkerCutPenaltyListResult> _shareLineGrp_Lst = pLst.Where(s => s.wLineGrpName == "股東線組").ToList();
            if (_shareLineGrp_Lst != null && _shareLineGrp_Lst.Count > 0) {
                _share_ShareGrpLst = _shareLineGrp_Lst.Select(s => s.wShareGrp).Distinct().ToList();
                foreach (string _shareGrp in _share_ShareGrpLst) {
                    pWS.Cells["A" + _totalStartRowStr].Value = _shareGrp;//線組
                    pWS.Cells["B" + _totalStartRowStr].Value = _shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wOutstanding_10k_Round ?? 0);//尚欠金額(四捨5入
                    pWS.Cells["G" + _totalStartRowStr].Value = _shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wBelongTo_DirectCredit_DiffAmt_10k_Round ?? 0); ;//屬授信天期差金額(四捨5入)
                    pWS.Cells["H" + _totalStartRowStr].Value = _shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp && s.wRollSource == "HOLD_COMM").Sum(p => p.wFreezeAmtOutstanding_10k_Round ?? 0);//HOLD佣不收
                    pWS.Cells["I" + _totalStartRowStr].Value = pAA77770Lst.Where(s => s.wLineGrpName == "股東線組" && s.wShareGrp == _shareGrp).Select(p => p.wTranAmt_Round).FirstOrDefault();//AA77770凍結
                    pWS.Cells["J" + _totalStartRowStr].Value = _shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wFreezeAmt_10k_Round ?? 0);//凍結金額(四捨5入)

                    pWS.Cells["M" + _totalStartRowStr].Formula = String.Format("=B{0}-SUM(C{0}:L{0})", _totalStartRowStr);//總本金
                    pWS.Cells["N" + _totalStartRowStr].Formula = String.Format("=M{0}*10", _totalStartRowStr);//當日利息數

                    pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

                    _totalStartRow++;
                    _totalStartRowStr = _totalStartRow.ToString();
                }

                pWS.Cells["O" + (_totalStartRow - _share_ShareGrpLst.Count).ToString()].Formula = String.Format("=SUM(N{0}:N{1})", _totalStartRow - _share_ShareGrpLst.Count, _totalStartRow - 1);//總數
                pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1 - _share_ShareGrpLst.Count, 14, _totalStartRow - 2, 14).Merged = true;//合併
            }

            int _shareTotalSumStartRow = _totalStartRow - _share_ShareGrpLst.Count;
            int _shareTotalSumEndRow = _totalStartRow - 1;
            string _shareTotalStartRowStr = _totalStartRowStr;

            pWS.Cells["A" + _totalStartRowStr].Value = langDict["txtCompanyTotalAmt"];//公司總數
            foreach (var _char in _ALChars) {
                if (_share_ShareGrpLst.Count > 0) {
                    pWS.Cells[_char.ToString() + _totalStartRowStr].Formula = String.Format("=SUM({0}{1}:{0}{2})", _char, _shareTotalSumStartRow, _shareTotalSumEndRow);
                } else {
                    pWS.Cells[_char.ToString() + _totalStartRowStr].Value = 0;
                }
                pWS.Cells[_char.ToString() + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;
            }
            if (_share_ShareGrpLst.Count > 0) {
                pWS.Cells["O" + _totalStartRowStr].Formula = String.Format("=SUM(O{0})", _shareTotalSumStartRow);
            } else {
                pWS.Cells["O" + _totalStartRowStr].Value = 0;
            }
            pWS.Cells["O" + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;

            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框
            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));//背景顏色
            #endregion

            _totalStartRow = _totalStartRow + 3;
            _totalStartRowStr = _totalStartRow.ToString();

            #region 綜合(代理+股東)
            pWS.Cells["A" + _totalStartRowStr].Value = langDict["txtSumAgentAndShareAmt"];//綜合(代理+股東)
            _ALChars = "BCDEFGHIJKLMNO".ToCharArray();
            foreach (var _char in _ALChars) {
                pWS.Cells[_char.ToString() + _totalStartRowStr].Formula = String.Format("=SUM({0}{1},{0}{2})", _char, _agentTotalStartRowStr, _shareTotalStartRowStr);
                pWS.Cells[_char.ToString() + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;
            }

            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框
            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));//背景顏色
            #endregion
        }

        private void SetMarkerWorkSheetDetail(ExcelWorksheet pWS, List<GetRptMarkerCutPenaltyListResult> pLst, string pCurrCode, string pLocationName, string pShowOverDueOnly) {
            pWS.Cells["A2"].Value = langDict["txtLocation"] + ":";
            pWS.Cells["D2"].Value = langDict["txtCurrCode"] + ":";
            pWS.Cells["A3"].Value = langDict["txtDate"] + ":";
            pWS.Cells["A4"].Value = langDict["txtType"] + ":";

            pWS.Cells["A1"].Value = (pLangCode == "en-GB" ? __compGroupEName : __compGroupName) + " " + langDict["txtTitle"];
            pWS.Cells["B2"].Value = pLocationName;
            pWS.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            pWS.Cells["E2"].Value = pCurrCode;
            pWS.Cells["E4"].Value = pLangCode == "en-GB" ? __compMainEName : __compMainName;
            pWS.Cells["B4"].Value = (pShowOverDueOnly == "Y") ? langDict["txtOverdueMarkerM"] : langDict["txtAll"];

            int _startRow = 6;
            string headerRowStr = (_startRow - 1).ToString();
            pWS.Cells["A" + headerRowStr].Value = langDict["txtCompCName"];
            pWS.Cells["B" + headerRowStr].Value = langDict["txtLineGrp"];
            pWS.Cells["C" + headerRowStr].Value = langDict["txtLineGrp"];
            pWS.Cells["D" + headerRowStr].Value = langDict["txtAgentCode"];
            pWS.Cells["E" + headerRowStr].Value = langDict["txtAgentCName"];
            pWS.Cells["F" + headerRowStr].Value = langDict["txtBorrower"];
            pWS.Cells["G" + headerRowStr].Value = langDict["txtRealCustName"];
            pWS.Cells["H" + headerRowStr].Value = langDict["txtCurDateTime"];
            pWS.Cells["I" + headerRowStr].Value = langDict["txtPenaltyDate"];
            pWS.Cells["J" + headerRowStr].Value = langDict["txtRefNo"];
            pWS.Cells["K" + headerRowStr].Value = langDict["txtPenaltyRate"];
            pWS.Cells["L" + headerRowStr].Value = langDict["txtOutstanding"];
            pWS.Cells["M" + headerRowStr].Value = langDict["txtOutstanding_Round"];
            pWS.Cells["N" + headerRowStr].Value = langDict["txtOutstanding_Penalty"];
            pWS.Cells["O" + headerRowStr].Value = langDict["txtFreezeAmt"];
            pWS.Cells["P" + headerRowStr].Value = langDict["txtRptFreezeAmt_Round"];
            pWS.Cells["Q" + headerRowStr].Value = langDict["txtRptFreezeAmt_Penalty"];
            pWS.Cells["R" + headerRowStr].Value = langDict["txtFreezeOutstanding"];
            pWS.Cells["S" + headerRowStr].Value = langDict["txtFreezeOutstanding_Round"];
            pWS.Cells["T" + headerRowStr].Value = langDict["txtFreezeOutstanding_Penalty"];
            pWS.Cells["U" + headerRowStr].Value = langDict["txtUplvlAgent"];
            pWS.Cells["V" + headerRowStr].Value = langDict["txtDirectCredit_AgentCode_Display"];
            pWS.Cells["W" + headerRowStr].Value = langDict["txtDirectCredit_AgentCName"];
            pWS.Cells["X" + headerRowStr].Value = langDict["txtDirectCredit_CreditDay"];
            pWS.Cells["Y" + headerRowStr].Value = langDict["txtDiffCreditDay"];
            pWS.Cells["Z" + headerRowStr].Value = langDict["txtType"];
            pWS.Cells["AA" + headerRowStr].Value = langDict["txtIOUSource"];
            pWS.Cells["AB" + headerRowStr].Value = langDict["txtRemark"];
            pWS.Cells["AC" + headerRowStr].Value = langDict["txtDays"];
            pWS.Cells["AD" + headerRowStr].Value = langDict["txtDeadline"];
            pWS.Cells["AE" + headerRowStr].Value = langDict["txtOverdue"];
            pWS.Cells["AF" + headerRowStr].Value = langDict["txtBelongTo_DirectCredit_CreditDay"];
            pWS.Cells["AG" + headerRowStr].Value = langDict["txtBelongTo_DirectCredit_DiffAmt_Round"];
            pWS.Cells["AH" + headerRowStr].Value = langDict["txtBelongTo_DirectCredit_DiffPenalty"];

            if (pLst != null && pLst.Count > 0) {
                List<string> agentCodes = (from p in pLst
                                           select p.wAgentCode).Distinct().ToList();

                foreach (var agentCode in agentCodes) {
                    DateTime startTime = __localDateTimeNow;
                    var items = pLst.Where(q => q.wAgentCode == agentCode).OrderByDescending(p => p.wCurDateTime);

                    foreach (var item in items) {
                        string _rowId = _startRow.ToString();
                        pWS.Cells["A" + _rowId].Value = item.wCageCName;
                        pWS.Cells["B" + _rowId].Value = item.wLineGrpName;
                        pWS.Cells["C" + _rowId].Value = item.wShareGrp;
                        pWS.Cells["D" + _rowId].Value = item.wAgentCode_Display;
                        pWS.Cells["E" + _rowId].Value = item.wAgentCName;
                        pWS.Cells["F" + _rowId].Value = item.wBorrower;
                        pWS.Cells["G" + _rowId].Value = item.wRealCustName;
                        pWS.Cells["H" + _rowId].Value = item.wCurDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                        pWS.Cells["I" + _rowId].Value = item.wPenaltyDate.HasValue ? item.wPenaltyDate.Value.ToString(ConstantString.STR_DATE) : "";
                        pWS.Cells["J" + _rowId].Value = item.wRefNo;
                        pWS.Cells["K" + _rowId].Value = item.wPenaltyRate;
                        pWS.Cells["L" + _rowId].Value = item.wOutstanding_10k;
                        pWS.Cells["M" + _rowId].Value = item.wOutstanding_10k_Round;
                        pWS.Cells["N" + _rowId].Value = item.wOutstanding_Penalty;
                        pWS.Cells["O" + _rowId].Value = item.wFreezeAmt_10k;
                        pWS.Cells["P" + _rowId].Value = item.wFreezeAmt_10k_Round;
                        pWS.Cells["Q" + _rowId].Value = item.wFreezeAmt_Penalty;
                        pWS.Cells["R" + _rowId].Value = item.wFreezeAmtOutstanding_10k;
                        pWS.Cells["S" + _rowId].Value = item.wFreezeAmtOutstanding_10k_Round;
                        pWS.Cells["T" + _rowId].Value = item.wFreezeAmtOutstanding_Penalty;
                        pWS.Cells["U" + _rowId].Value = item.wLvlAgent;
                        pWS.Cells["V" + _rowId].Value = item.wDirectCredit_AgentCode_Display;
                        pWS.Cells["W" + _rowId].Value = item.wDirectCredit_AgentCName;
                        pWS.Cells["X" + _rowId].Value = item.wDirectCredit_CreditDay;
                        pWS.Cells["Y" + _rowId].Value = item.wDiffCreditDay is null || item.wDiffCreditDay < 0 ? "NA" : item.wDiffCreditDay.ToString();
                        pWS.Cells["Z" + _rowId].Value = item.wTranTypeDesc;
                        pWS.Cells["AA" + _rowId].Value = (!string.IsNullOrEmpty(item.wRollSource)) ? ((langDict.ContainsKey(item.wRollSource)) ? langDict[item.wRollSource] : item.wRollSource) : string.Empty;
                        pWS.Cells["AB" + _rowId].Value = item.wRemark;
                        pWS.Cells["AC" + _rowId].Value = item.wPassDays;
                        pWS.Cells["AD" + _rowId].Value = item.wCreditDay;
                        pWS.Cells["AE" + _rowId].Value = item.wOverDueDays;
                        pWS.Cells["AF" + _rowId].Value = item.wBelongTo_DirectCredit_CreditDay is null ? "NA" : item.wBelongTo_DirectCredit_CreditDay.ToString();
                        pWS.Cells["AG" + _rowId].Value = item.wBelongTo_DirectCredit_DiffAmt_10k_Round;
                        pWS.Cells["AH" + _rowId].Value = item.wBelongTo_DirectCredit_DiffPenalty;
                        pWS.Cells.GetSubrangeRelative(_startRow - 1, 0, 34, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        for (int i = 0; i < 34; i++) {
                            ExcelCell _cell = pWS.Cells[_startRow - 1, i];
                            _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        }
                        _startRow++;

                    }

                    // Total of each agent
                    pWS.Cells.GetSubrangeRelative(_startRow - 1, 0, 34, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    for (int i = 0; i < 34; i++) {
                        ExcelCell _cell = pWS.Cells[_startRow - 1, i];
                        _cell.Style.FillPattern.SetSolid(Color.LightGray);
                        _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    }

                    var _agent_Outstanding_10k_Total = items.Sum(p => p.wOutstanding_10k);
                    var _agent_FreezeAmt_10k_Total = items.Sum(p => p.wFreezeAmt_10k);
                    var _agent_FreezeAmtOutstanding_10k_Total = items.Sum(p => p.wFreezeAmtOutstanding_10k);

                    pWS.Cells["J" + _startRow.ToString()].Value = langDict["txtSubTotal"];
                    pWS.Cells["L" + _startRow.ToString()].Value = ((int)_agent_Outstanding_10k_Total).ToString() + langDict["txt10K"];
                    pWS.Cells["O" + _startRow.ToString()].Value = ((int)_agent_FreezeAmt_10k_Total).ToString() + langDict["txt10K"];
                    pWS.Cells["R" + _startRow.ToString()].Value = ((int)_agent_FreezeAmtOutstanding_10k_Total).ToString() + langDict["txt10K"];
                    _startRow++;
                }
                var Total = pLst.Sum(p => p.wOutstanding_10k);
                string paddingStr = "***";
                pWS.Cells["A" + _startRow.ToString()].Value = paddingStr;
                pWS.Cells["B" + _startRow.ToString()].Value = paddingStr;
                pWS.Cells["C" + _startRow.ToString()].Value = paddingStr;
                pWS.Cells["D" + _startRow.ToString()].Value = paddingStr;
                pWS.Cells["E" + _startRow.ToString()].Value = paddingStr;
                pWS.Cells["F" + _startRow.ToString()].Value = paddingStr;
                pWS.Cells["G" + _startRow.ToString()].Value = paddingStr;
                pWS.Cells["H" + _startRow.ToString()].Value = paddingStr;
                pWS.Cells["I" + _startRow.ToString()].Value = paddingStr;
                pWS.Cells["J" + _startRow.ToString()].Value = langDict["txtGrandTotal"];
                pWS.Cells["L" + _startRow.ToString()].Value = Lang.txtAltogether + ((int)Total).ToString() + langDict["txt10K"];
                pWS.Cells.GetSubrangeRelative(_startRow - 1, 0, 34, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                for (int i = 0; i < 34; i++) {
                    ExcelCell _cell = pWS.Cells[_startRow - 1, i];
                    _cell.Style.FillPattern.SetSolid(Color.LightGray);
                    _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                }
            } else {
                pWS.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }
        }

        private void SetSpecialMarkerWorkSheetTotal(ExcelWorksheet pWS, List<GetRptSpecialMarkerCutPenaltyLstResult> pLst, string pCurrCode, List<GetRptMarkerCutPenalty_AA77770_ChipTranSumResult> pAA77770Lst, string pType) {
            pWS.Cells["A1"].Value = Lang.wDate;//日期
            pWS.Cells["A2"].Value = pType == "Y" ? Lang.txtOpSpecMarkerCutPenaltyTotalRpt : Lang.txtForSpecMarkerCutPenaltyTotalRpt;//Title
            pWS.Cells["B1"].Value = pSettleDate.ToString(ConstantString.STR_DATE_YEAR_MONTH_DAY);//日期

            int _totalStartRow = 4;
            string _totalStartRowStr = _totalStartRow.ToString();

            #region 代理線組
            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Merged = true;//合併
            pWS.Cells["A" + _totalStartRow.ToString()].Value = Lang.txtAgentLineGrp;//代理線組
            pWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(204, 192, 218));//背景顏色

            _totalStartRow = _totalStartRow + 2;
            _totalStartRowStr = _totalStartRow.ToString();

            pWS.Cells["A" + _totalStartRowStr].Value = Lang.txtLineGrp;//線組
            pWS.Cells["B" + _totalStartRowStr].Value = Lang.txtOutstanding_Round;//尚欠金額(四捨5入)
            pWS.Cells["C" + _totalStartRowStr].Value = Lang.txtReducePenaltyRate;//減息率(或舊數)
            pWS.Cells["D" + _totalStartRowStr].Value = "Credit";//Credit
            pWS.Cells["E" + _totalStartRowStr].Value = Lang.txtCashM;//現金M
            pWS.Cells["F" + _totalStartRowStr].Value = Lang.txtDayOrMonthSettle;//日結/月結數
            pWS.Cells["G" + _totalStartRowStr].Value = Lang.txtBelongTo_DirectCredit_DiffAmt_Round;//屬授信天期差金額(四捨5入)
            pWS.Cells["H" + _totalStartRowStr].Value = Lang.txtHoldCommNoCollect;//HOLD佣不收
            pWS.Cells["I" + _totalStartRowStr].Value = Lang.txtAA77770FreezeAmt;//AA77770凍結
            pWS.Cells["J" + _totalStartRowStr].Value = Lang.txtRptFreezeAmt_Round;//凍結金額(四捨5入)
            pWS.Cells["K" + _totalStartRowStr].Value = Lang.txtChipFreezeAmt;//存卡凍結
            pWS.Cells["L" + _totalStartRowStr].Value = Lang.txtCompNoCollect;//公司不收
            pWS.Cells["M" + _totalStartRowStr].Value = Lang.txtTotalCapital;//總本金
            pWS.Cells["N" + _totalStartRowStr].Value = Lang.txtCurDayPenalty;//當日利息數
            pWS.Cells["P" + _totalStartRowStr].Value = Lang.txtRemark;//備註

            //背景顏色
            pWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 0));
            pWS.Cells["B" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(230, 184, 183));
            pWS.Cells["C" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["D" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["E" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["F" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["G" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 192, 0));
            pWS.Cells["H" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["I" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["J" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
            pWS.Cells["K" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["L" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["M" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["N" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["O" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["P" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));

            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

            _totalStartRow++;
            _totalStartRowStr = _totalStartRow.ToString();

            List<string> _agent_ShareGrpLst = new List<string>();
            List<GetRptSpecialMarkerCutPenaltyLstResult> _agentLineGrp_Lst = pLst.Where(s => s.wLineGrpName == "代理線組").ToList();
            if (_agentLineGrp_Lst != null && _agentLineGrp_Lst.Count > 0) {
                _agent_ShareGrpLst = _agentLineGrp_Lst.Select(s => s.wShareGrp).Distinct().ToList();
                foreach (string _shareGrp in _agent_ShareGrpLst) {
                    pWS.Cells["A" + _totalStartRowStr].Value = _shareGrp;//線組
                    pWS.Cells["B" + _totalStartRowStr].Value = _agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wOutstanding_10k_Round ?? 0);//尚欠金額(四捨5入
                    pWS.Cells["G" + _totalStartRowStr].Value = _agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wBelongTo_DirectCredit_DiffAmt_10k_Round ?? 0); ;//屬授信天期差金額(四捨5入)
                    pWS.Cells["H" + _totalStartRowStr].Value = _agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp && s.wRollSource == "HOLD_COMM").Sum(p => p.wFreezeAmtOutstanding_10k_Round ?? 0);//HOLD佣不收
                    pWS.Cells["I" + _totalStartRowStr].Value = pAA77770Lst.Where(s => s.wLineGrpName == "代理線組" && s.wShareGrp == _shareGrp).Select(p => p.wTranAmt_Round).FirstOrDefault();//AA77770凍結
                    pWS.Cells["J" + _totalStartRowStr].Value = _agentLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wFreezeAmt_10k_Round ?? 0);//凍結金額(四捨5入)

                    pWS.Cells["M" + _totalStartRowStr].Formula = String.Format("=B{0}-SUM(C{0}:L{0})", _totalStartRowStr);//總本金
                    pWS.Cells["N" + _totalStartRowStr].Formula = String.Format("=M{0}*10", _totalStartRowStr);//當日利息數

                    pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

                    _totalStartRow++;
                    _totalStartRowStr = _totalStartRow.ToString();
                }

                pWS.Cells["O" + (_totalStartRow - _agent_ShareGrpLst.Count).ToString()].Formula = String.Format("=SUM(N{0}:N{1})", _totalStartRow - _agent_ShareGrpLst.Count, _totalStartRow - 1);//總數
                pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1 - _agent_ShareGrpLst.Count, 14, _totalStartRow - 2, 14).Merged = true;//合併
            }

            char[] _ALChars = "BCDEFGHIJKLMN".ToCharArray();
            int _agentTotalSumStartRow = _totalStartRow - _agent_ShareGrpLst.Count;
            int _agentTotalSumEndRow = _totalStartRow - 1;
            string _agentTotalStartRowStr = _totalStartRowStr;
            pWS.Cells["A" + _totalStartRowStr].Value = Lang.txtCompanyTotalAmt;//公司總數
            foreach (var _char in _ALChars) {
                if (_agent_ShareGrpLst.Count > 0) {
                    pWS.Cells[_char.ToString() + _totalStartRowStr].Formula = String.Format("=SUM({0}{1}:{0}{2})", _char, _agentTotalSumStartRow, _agentTotalSumEndRow);
                } else {
                    pWS.Cells[_char.ToString() + _totalStartRowStr].Value = 0;
                }
                pWS.Cells[_char.ToString() + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;
            }
            if (_agent_ShareGrpLst.Count > 0) {
                pWS.Cells["O" + _totalStartRowStr].Formula = String.Format("=SUM(O{0})", _agentTotalSumStartRow);
            } else {
                pWS.Cells["O" + _totalStartRowStr].Value = 0;
            }
            pWS.Cells["O" + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;

            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框
            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));//背景顏色
            #endregion

            _totalStartRow = _totalStartRow + 2;
            _totalStartRowStr = _totalStartRow.ToString();

            #region 股東線組
            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Merged = true;//合併
            pWS.Cells["A" + _totalStartRow.ToString()].Value = Lang.txtShareLineGrp;//股東線組
            pWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(204, 192, 218));//背景顏色

            _totalStartRow = _totalStartRow + 2;
            _totalStartRowStr = _totalStartRow.ToString();

            pWS.Cells["A" + _totalStartRowStr].Value = Lang.txtLineGrp;//線組
            pWS.Cells["B" + _totalStartRowStr].Value = Lang.txtOutstanding_Round;//尚欠金額(四捨5入)
            pWS.Cells["C" + _totalStartRowStr].Value = Lang.txtReducePenaltyRate;//減息率(或舊數)
            pWS.Cells["D" + _totalStartRowStr].Value = "Credit";//Credit
            pWS.Cells["E" + _totalStartRowStr].Value = Lang.txtCashM;//現金M
            pWS.Cells["F" + _totalStartRowStr].Value = Lang.txtDayOrMonthSettle;//日結/月結數
            pWS.Cells["G" + _totalStartRowStr].Value = Lang.txtBelongTo_DirectCredit_DiffAmt_Round;//屬授信天期差金額(四捨5入)
            pWS.Cells["H" + _totalStartRowStr].Value = Lang.txtHoldCommNoCollect;//HOLD佣不收
            pWS.Cells["I" + _totalStartRowStr].Value = Lang.txtAA77770FreezeAmt;//AA77770凍結
            pWS.Cells["J" + _totalStartRowStr].Value = Lang.txtRptFreezeAmt_Round;//凍結金額(四捨5入)
            pWS.Cells["K" + _totalStartRowStr].Value = Lang.txtChipFreezeAmt;//存卡凍結
            pWS.Cells["L" + _totalStartRowStr].Value = Lang.txtCompNoCollect;//公司不收
            pWS.Cells["M" + _totalStartRowStr].Value = Lang.txtTotalCapital;//總本金
            pWS.Cells["N" + _totalStartRowStr].Value = Lang.txtCurDayPenalty;//當日利息數
            pWS.Cells["P" + _totalStartRowStr].Value = Lang.txtRemark;//備註

            //背景顏色
            pWS.Cells["A" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 255, 0));
            pWS.Cells["B" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(230, 184, 183));
            pWS.Cells["C" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["D" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["E" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["F" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["G" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(255, 192, 0));
            pWS.Cells["H" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["I" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["J" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(216, 228, 188));
            pWS.Cells["K" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["L" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["M" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["N" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["O" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));
            pWS.Cells["P" + _totalStartRow.ToString()].Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));

            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

            _totalStartRow++;
            _totalStartRowStr = _totalStartRow.ToString();

            List<string> _share_ShareGrpLst = new List<string>();
            List<GetRptSpecialMarkerCutPenaltyLstResult> _shareLineGrp_Lst = pLst.Where(s => s.wLineGrpName == "股東線組").ToList();
            if (_shareLineGrp_Lst != null && _shareLineGrp_Lst.Count > 0) {
                _share_ShareGrpLst = _shareLineGrp_Lst.Select(s => s.wShareGrp).Distinct().ToList();
                foreach (string _shareGrp in _share_ShareGrpLst) {
                    pWS.Cells["A" + _totalStartRowStr].Value = _shareGrp;//線組
                    pWS.Cells["B" + _totalStartRowStr].Value = _shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wOutstanding_10k_Round ?? 0);//尚欠金額(四捨5入
                    pWS.Cells["G" + _totalStartRowStr].Value = _shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wBelongTo_DirectCredit_DiffAmt_10k_Round ?? 0); ;//屬授信天期差金額(四捨5入)
                    pWS.Cells["H" + _totalStartRowStr].Value = _shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp && s.wRollSource == "HOLD_COMM").Sum(p => p.wFreezeAmtOutstanding_10k_Round ?? 0);//HOLD佣不收
                    pWS.Cells["I" + _totalStartRowStr].Value = pAA77770Lst.Where(s => s.wLineGrpName == "股東線組" && s.wShareGrp == _shareGrp).Select(p => p.wTranAmt_Round).FirstOrDefault();//AA77770凍結
                    pWS.Cells["J" + _totalStartRowStr].Value = _shareLineGrp_Lst.Where(s => s.wShareGrp == _shareGrp).Sum(p => p.wFreezeAmt_10k_Round ?? 0);//凍結金額(四捨5入)

                    pWS.Cells["M" + _totalStartRowStr].Formula = String.Format("=B{0}-SUM(C{0}:L{0})", _totalStartRowStr);//總本金
                    pWS.Cells["N" + _totalStartRowStr].Formula = String.Format("=M{0}*10", _totalStartRowStr);//當日利息數

                    pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框

                    _totalStartRow++;
                    _totalStartRowStr = _totalStartRow.ToString();
                }

                pWS.Cells["O" + (_totalStartRow - _share_ShareGrpLst.Count).ToString()].Formula = String.Format("=SUM(N{0}:N{1})", _totalStartRow - _share_ShareGrpLst.Count, _totalStartRow - 1);//總數
                pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1 - _share_ShareGrpLst.Count, 14, _totalStartRow - 2, 14).Merged = true;//合併
            }

            int _shareTotalSumStartRow = _totalStartRow - _share_ShareGrpLst.Count;
            int _shareTotalSumEndRow = _totalStartRow - 1;
            string _shareTotalStartRowStr = _totalStartRowStr;

            pWS.Cells["A" + _totalStartRowStr].Value = Lang.txtCompanyTotalAmt;//公司總數
            foreach (var _char in _ALChars) {
                if (_share_ShareGrpLst.Count > 0) {
                    pWS.Cells[_char.ToString() + _totalStartRowStr].Formula = String.Format("=SUM({0}{1}:{0}{2})", _char, _shareTotalSumStartRow, _shareTotalSumEndRow);
                } else {
                    pWS.Cells[_char.ToString() + _totalStartRowStr].Value = 0;
                }
                pWS.Cells[_char.ToString() + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;
            }
            if (_share_ShareGrpLst.Count > 0) {
                pWS.Cells["O" + _totalStartRowStr].Formula = String.Format("=SUM(O{0})", _shareTotalSumStartRow);
            } else {
                pWS.Cells["O" + _totalStartRowStr].Value = 0;
            }
            pWS.Cells["O" + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;

            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框
            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.FillPattern.SetSolid(Color.FromArgb(146, 208, 80));//背景顏色
            #endregion


            _totalStartRow = _totalStartRow + 3;
            _totalStartRowStr = _totalStartRow.ToString();

            #region 綜合(代理+股東)
            pWS.Cells["A" + _totalStartRowStr].Value = Lang.txtSumAgentAndShareAmt;//綜合(代理+股東)
            _ALChars = "BCDEFGHIJKLMNO".ToCharArray();
            foreach (var _char in _ALChars) {
                pWS.Cells[_char.ToString() + _totalStartRowStr].Formula = String.Format("=SUM({0}{1},{0}{2})", _char, _agentTotalStartRowStr, _shareTotalStartRowStr);
                pWS.Cells[_char.ToString() + _totalStartRowStr].Style.NumberFormat = ConstantString.STR_AMT_FORMAT_Zero;
            }

            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);//加外邊框
            pWS.Cells.GetSubrangeAbsolute(_totalStartRow - 1, 0, _totalStartRow - 1, 15).Style.FillPattern.SetSolid(Color.FromArgb(217, 217, 217));//背景顏色
            #endregion
        }

        private void SetSpecialMarkerWorkSheetDetail(ExcelWorksheet pWS, List<GetRptSpecialMarkerCutPenaltyLstResult> pLst, string pCurrCode, string pLocationName, string pShowOverDueOnly, string pType) {
            List<string> agentCodes = (from p in pLst
                                       select p.wAgentCode).Distinct().ToList();

            if (pType == "Y") {
                pWS.Cells["A1"].Value = __compGroupName + Lang.typeROPSPECMARKERCUTPENALTYLSTRPT_Report;
                pWS.Cells["B5"].Value = Lang.txtSPIOURefNo;
            }

            if (pType == "F")
                pWS.Cells["A1"].Value = __compGroupName + Lang.typeRFORSPECMARKERCUTPENALTYLSTRPT_Report;

            pWS.Cells["E2"].Value = pCurrCode;
            pWS.Cells["B2"].Value = pLocationName;
            pWS.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            pWS.Cells["B4"].Value = (pShowOverDueOnly == "Y") ? Lang.global_optMarker_M : Lang.txtAll;
            pWS.Cells["E4"].Value = __compMainName;
            int startRow = 6;

            //HeaderCellFormat(pWS);


            if (pLst.Count() > 0) {
                foreach (var agentCode in agentCodes) {
                    DateTime startTime = __localDateTimeNow;
                    var items = pLst.Where(q => q.wAgentCode == agentCode).OrderByDescending(p => p.wCurDateTime);

                    foreach (var item in items) {
                        string _rowId = startRow.ToString();
                        pWS.Cells["A" + _rowId].Value = item.wCageCName;
                        pWS.Cells["B" + _rowId].Value = item.wLineGrpName;
                        pWS.Cells["C" + _rowId].Value = item.wShareGrp;
                        if (pType == "Y") {
                            pWS.Cells["D" + _rowId].Value = item.wOperateRefNo;
                        }
                        pWS.Cells["E" + _rowId].Value = item.wAgentCode_Display;
                        pWS.Cells["F" + _rowId].Value = item.wAgentCName;
                        pWS.Cells["G" + _rowId].Value = item.wBorrower;
                        pWS.Cells["H" + _rowId].Value = item.wLoanDateTime.Value.ToString("yy-MM-dd");
                        pWS.Cells["I" + _rowId].Value = item.wCheckOutDateTime.HasValue ? item.wCheckOutDateTime.Value.ToString("yy-MM-dd") : "";
                        pWS.Cells["J" + _rowId].Value = item.wPenaltyDate.HasValue ? item.wPenaltyDate.Value.ToString("yy-MM-dd") : "";
                        pWS.Cells["K" + _rowId].Value = item.wRefNo;
                        pWS.Cells["L" + _rowId].Value = item.wPenaltyRate;
                        pWS.Cells["M" + _rowId].Value = item.wOutstanding_10k;
                        pWS.Cells["N" + _rowId].Value = item.wOutstanding_10k_Round;
                        pWS.Cells["O" + _rowId].Value = item.wOutstanding_Penalty;
                        pWS.Cells["P" + _rowId].Value = item.wFreezeAmt_10k;
                        pWS.Cells["Q" + _rowId].Value = item.wFreezeAmt_10k_Round;
                        pWS.Cells["R" + _rowId].Value = item.wFreezeAmt_Penalty;
                        pWS.Cells["S" + _rowId].Value = item.wFreezeAmtOutstanding_10k;
                        pWS.Cells["T" + _rowId].Value = item.wFreezeAmtOutstanding_10k_Round;
                        pWS.Cells["U" + _rowId].Value = item.wFreezeAmtOutstanding_Penalty;
                        if (item.wType == "F") {
                            pWS.Cells["V" + _rowId].Value = item.wSiteCName ?? "";
                        } else {
                            pWS.Cells["V" + _rowId].Value = item.wBetLocation;
                        }
                        pWS.Cells["W" + _rowId].Value = item.wLvlAgent;
                        pWS.Cells["X" + _rowId].Value = item.wDirectCredit_AgentCode_Display;
                        pWS.Cells["Y" + _rowId].Value = item.wDirectCredit_AgentCName;
                        pWS.Cells["Z" + _rowId].Value = item.wDirectCredit_CreditDay;
                        pWS.Cells["AA" + _rowId].Value = item.wDiffCreditDay is null || item.wDiffCreditDay < 0 ? "NA" : item.wDiffCreditDay.ToString();
                        pWS.Cells["AB" + _rowId].Value = item.wTranTypeDesc;
                        pWS.Cells["AC" + _rowId].Value = item.wRollSource;
                        pWS.Cells["AD" + _rowId].Value = item.wRemark;
                        pWS.Cells["AE" + _rowId].Value = item.wPassDays;
                        pWS.Cells["AF" + _rowId].Value = item.wCreditDay;
                        pWS.Cells["AG" + _rowId].Value = item.wOverDueDays;
                        pWS.Cells["AH" + _rowId].Value = item.wBelongTo_DirectCredit_CreditDay is null ? "NA" : item.wBelongTo_DirectCredit_CreditDay.ToString();
                        pWS.Cells["AI" + _rowId].Value = item.wBelongTo_DirectCredit_DiffAmt_10k_Round;
                        pWS.Cells["AJ" + _rowId].Value = item.wBelongTo_DirectCredit_DiffPenalty;
                        pWS.Cells.GetSubrangeRelative(startRow - 1, 0, 36, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        for (int i = 0; i < 36; i++) {
                            ExcelCell _cell = pWS.Cells[startRow - 1, i];
                            _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        }

                        DetailCellFormat(pWS, startRow - 1);
                        startRow++;
                    }

                    // Total of each agent
                    TotalCellFormat(pWS, startRow - 1);
                    var _agent_Outstanding_10k_Total = items.Sum(p => p.wOutstanding_10k);
                    var _agent_FreezeAmt_10k_Total = items.Sum(p => p.wFreezeAmt_10k);
                    var _agent_FreezeAmtOutstanding_10k_Total = items.Sum(p => p.wFreezeAmtOutstanding_10k);

                    pWS.Cells["K" + startRow.ToString()].Value = Lang.txtSubTotal;
                    pWS.Cells["M" + startRow.ToString()].Value = ((int)_agent_Outstanding_10k_Total).ToString() + Lang.txt10K;
                    pWS.Cells["P" + startRow.ToString()].Value = ((int)_agent_FreezeAmt_10k_Total).ToString() + Lang.txt10K;
                    pWS.Cells["S" + startRow.ToString()].Value = ((int)_agent_FreezeAmtOutstanding_10k_Total).ToString() + Lang.txt10K;
                    startRow++;

                }
                var Total = pLst.Sum(p => p.wOutstanding_10k);
                string paddingStr = "***";
                pWS.Cells["A" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["B" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["C" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["D" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["E" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["F" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["G" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["H" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["I" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["J" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["K" + startRow.ToString()].Value = Lang.txtTotal;
                pWS.Cells["M" + startRow.ToString()].Value = Lang.txtAltogether + ((int)Total).ToString() + Lang.global_txtTenk;

                TotalCellFormat(pWS, startRow - 1);

                //Hide column for non-F report
                if (pType != "F")
                    pWS.Cells["V4"].Value = Lang.txtSite;
            } else {
                pWS.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }
        }

        private void HeaderCellFormat(ExcelWorksheet pWS) {

            #region Style
            //title Style
            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style1.Font = new ExcelFont {
                Name = "新細明體",
                Size = 320
            };

            //value Style
            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Right
            };
            _style2.Font = new ExcelFont {
                Name = "宋体",
                Size = 180
            };

            //Style 3
            CellStyle _style3 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Top,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style3.Font = new ExcelFont {
                Name = "宋体",
                Size = 180
            };
            //Column Style
            CellStyle _style4 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style4.Font = new ExcelFont {
                Name = "新細明體",
                Size = 180
            };
            _style4.FillPattern.SetSolid(Color.LightGray);
            _style4.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

            #endregion

            //pWS.Cells["A2"].Value = Lang.txtArea + ":";
            //pWS.Cells["A3"].Value = Lang.wDate + ":";
            //pWS.Cells["A4"].Value = Lang.wType + ":";
            //pWS.Cells["D2"].Value = Lang.wCurrCode + ":";
            //pWS.Cells["D4"].Value = Lang.txtRptPrintLocation + ":";
            ////Column Name
            //pWS.Cells["A5"].Value = Lang.txtRptPrintLocation;
            //pWS.Cells["B5"].Value = Lang.txtLineGrp;
            //pWS.Cells["C5"].Value = Lang.txtLineGrp;
            //pWS.Cells["C5"].Value = Lang.txtAgentNum;
            //pWS.Cells["D5"].Value = Lang.txtAgentCName;
            //pWS.Cells["E5"].Value = Lang.global_txtBorrower;
            //pWS.Cells["F5"].Value = Lang.txtIOUTime;
            //pWS.Cells["G5"].Value = Lang.txtSettlementTime;
            //pWS.Cells["H5"].Value = Lang.wVoucherNo;
            //pWS.Cells["I5"].Value = Lang.txtOutstandingAmt;
            //pWS.Cells["J5"].Value = Lang.wCountry;
            //pWS.Cells["K5"].Value = Lang.global_txtUpperAgent;
            //pWS.Cells["L5"].Value = Lang.global_txtTypeCode;
            //pWS.Cells["M5"].Value = Lang.wRemark;
            //pWS.Cells["N5"].Value = Lang.txtRollingPeriod_DAY;
            //pWS.Cells["O5"].Value = Lang.wExpirePeriod;
            //pWS.Cells["P5"].Value = Lang.global_txtTtlExpireOutstanding;

            pWS.Cells.GetSubrangeAbsolute(0, 0, 0, 35).Merged = true;
            pWS.Cells["A1"].Style = _style1;
            pWS.Cells.GetSubrangeAbsolute(1, 0, 3, 8).Style = _style2;
            pWS.Cells["J4"].Style = _style3;
            pWS.Cells.GetSubrangeAbsolute(4, 0, 4, 35).Style = _style4;

            pWS.Columns[1].AutoFit(1, pWS.Rows[2], pWS.Rows[2]);
        }

        private void DetailCellFormat(ExcelWorksheet pWS, int pRowNum) {
            #region Style

            CellStyle _style1 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style1.Font = new ExcelFont {
                Name = "新細明體",
                Size = 180
            };
            _style1.WrapText = true;
            _style1.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

            //Remark style
            CellStyle _style2 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style2.Font = new ExcelFont {
                Name = "新細明體",
                Size = 180
            };
            _style2.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);


            pWS.Cells.GetSubrangeAbsolute(pRowNum, 0, pRowNum, 28).Style = _style1;
            pWS.Cells[pRowNum, 29].Style = _style2;
            pWS.Cells.GetSubrangeAbsolute(pRowNum, 30, pRowNum, 35).Style = _style1;
            #endregion
        }

        private void TotalCellFormat(ExcelWorksheet pWS, int pRowNum) {
            //Column Style
            CellStyle _style4 = new CellStyle {
                VerticalAlignment = VerticalAlignmentStyle.Bottom,
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _style4.Font = new ExcelFont {
                Name = "宋体",
                Size = 180
            };
            _style4.FillPattern.SetSolid(Color.LightGray);
            _style4.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);

            pWS.Cells.GetSubrangeAbsolute(pRowNum, 0, pRowNum, 35).Style = _style4;
        }
    }
}
