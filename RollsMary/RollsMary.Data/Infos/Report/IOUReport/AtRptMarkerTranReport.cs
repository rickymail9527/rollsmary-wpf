using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 10.借貸提存表 (rpt link)
    /// Export10RptMarkerTran
    /// </summary>
    public class AtRptMarkerTranReport : BaseActiveReport, IActiveReport {

        public AtRptMarkerTranReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            string pIOUType = "";
            //string pAgentID = "";
            string pAgentCode_Display = "";
            string pAgentCName = "";
            string pLocation = "";
            string pLocationName = "";
            string pIsFromAPI = "";

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pCompanies = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pIOUType"] is string) pIOUType = __valCollect["pIOUType"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            //For display
            //if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentID"] is string) pAgentCode_Display = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pKioskType"] is string) pKioskType = __valCollect["pKioskType"].ToString();
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pRollSource"] is string) pRollSource = __valCollect["pRollSource"].ToString();
            if (__valCollect["pIsFromAPI"] is string) pIsFromAPI = __valCollect["pIsFromAPI"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            __showReturn = pShowReturn;

            //CH 現金
            //CC 現金碼
            //IOU 借貸
            //*wcf start
            var _info = new ReportInfo();
            List<GetRptMarkerTranResult> _markerDataLst = _info.GetMarkerTran2(pAgentCodeIn, pShowSubLevel, pCompanies, pCages, pFDate, pTDate, pIOUType, pRefNo, pLineGrp, pType, pRollSource, pLangCode, pIncludeInactiveAccount);

            langDict = new Dictionary<string, string>();
            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMarkerTran");
            AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRFORSPECMARKTRANRPT_Report, "rMarkerTran")); //表名            
            AddLangDict("txtAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgent", Lang.txtAgent, "rMarkerTran"));                        //會員賬號
            AddLangDict("txtVisible", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtVisible", Lang.txtDisplay, "rMarkerTran"));                  //顯示
            AddLangDict("txtIOUTranType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType", Lang.txtCapitalMType, "rMarkerTran"));     //借貸類型
            AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea, "rMarkerTran"));                   //地區
            AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.wCurrCode, "rMarkerTran"));                 //貨幣
            AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate, "rMarkerTran"));            //列印日期
            AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate, "rMarkerTran"));                             //日期
            AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation, "rMarkerTran")); //列印地點
            AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.global_txtComp, "rMarkerTran"));              //公司
            AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wRefNo, "rMarkerTran"));                          //單號
            AddLangDict("txtRefNo_Rtn", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo_Rtn", Lang.wRtnRefNo, "rMarkerTran"));               //歸還(單號)
            AddLangDict("txtAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmount", Lang.txtMarkerAmount10K, "rMarkerTran"));            //借貸額(萬)
            AddLangDict("txtTotSetAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotSetAmt", Lang.txtTotSetAmt10K, "rMarkerTran"));         //歸還額(萬)
            AddLangDict("txtAccAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccAmount", Lang.txtAccAmount, "rMarkerTran"));         //累計數(萬)
            AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.global_txtAll, "rMarkerTran"));                       //所有
            AddLangDict("txtIOUTranType_S", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_S", Lang.global_txtIOUTran_SO, "rMarkerTran"));//股本
            AddLangDict("txtIOUTranType_I", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_I", Lang.txtTranGroupI, "rMarkerTran"));//IOU
            AddLangDict("txtIOUTranType_CI", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUTranType_CI", Lang.txtComIOU, "rMarkerTran"));     //公司U
            AddLangDict("txtFrom", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFrom", Lang.txtFr, "rMarkerTran"));                             //由
            AddLangDict("txtPreliminary", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPreliminary", Lang.txtPreliminary, "rMarkerTran"));      //最初
            AddLangDict("txtTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.global_txtTo, "rMarkerTran"));                          //至
            AddLangDict("txtLatest", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLatest", Lang.txtLatest, "rMarkerTran"));                     //最新
            AddLangDict("txtUnderAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUnderAgent", Lang.txtUnderAgent, "rMarkerTran"));         //下線
            AddLangDict("txtOwn", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOwn", Lang.txtOwn, "rMarkerTran"));                              //本人
            AddLangDict("txtSum", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSum", Lang.txtSum, "rMarkerTran"));                              //總和
            AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.txtAgentCode, "rMarkerTran"));                //戶口
            AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord, "rMarkerTran"));            //沒有記錄  
            AddLangDict("txtBFAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBFAmount", Lang.txtBFAmount, "rMarkerTran"));            //前額  
            AddLangDict("txtBalance", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBalance", Lang.global_txtBalance, "rMarkerTran"));          //結餘        
            AddLangDict("txtSubLevelBal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSubLevelBal", Lang.txtSubLevelBal, "rMarkerTran"));      //下線累計數  
            AddLangDict("txtSuffix10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSuffix10K", "", "rMarkerTran"));      //下線累計數  
            AddLangDict("txtIOUSource", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUSource", Lang.wRollSource, "rMarkerTran"));                    //借貸來源
            AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rMarkerTran"));
            AddLangDict("txt10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txt10k", Lang.global_txt10k, "GLOBAL"));
            AddLangDict("txtTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotal", _info.GetRptLang(pLangCode, "rMarkerTran").Where(x => x.wFieldName.Equals("txtTotal")).FirstOrDefault().wValue, "rMarkerTran"));                              //所有總和

            List<GetLookUpLangResult> _lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" ||
                                                                                                               q.wType == "TT_LOCATION" ||
                                                                                                               q.wType == "TT_LINEGRP" ||
                                                                                                               q.wType == "TT_COMPANY_GRP" ||
                                                                                                               q.wType == "TT_TRAN_TYPE").ToList();


            foreach (RollSourceModel iou in RollSource.Options_RollSource_All)
                AddLangDict(iou.Key, _info.GetRptTranslatedCode(_langLst, pLangCode, iou.Key, iou.Title, "rMarkerTran"));







            Dictionary<string, List<GetRptMarkerTranResult>> _dict = new Dictionary<string, List<GetRptMarkerTranResult>>();

            string _prevAgentCode = "";
            string _prevAgentName = "";

            foreach (GetRptMarkerTranResult _r in _markerDataLst) {
                _r.wTranTypeDesc = (_r.wRptType == "B") ? langDict["txtBFAmount"] + ":" : (_r.wRptType == "D") ? "" : (_r.wRptType == "S") ? langDict["txtBalance"] + ":" : "";

                if (_prevAgentCode == _r.wAgentCode)
                    _r.wAgentCode = "";
                else
                    _prevAgentCode = _r.wAgentCode;

                if (_prevAgentName == _r.wAgentName)
                    _r.wAgentName = "";
                else
                    _prevAgentName = _r.wAgentName;

                if (!__isMacauTime && _r.wTranDate != null) {
                    _r.wTranDate = _r.wTranDate.AddHours(-8).AddHours(__timeZoneDiff);
                    _r.wTranDate.AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime(_r.wTranDate)) ? 1 : 0);
                }

                if (_dict.ContainsKey(_r.wCurrCode)) {
                    _dict[_r.wCurrCode].Add(_r);
                } else {
                    _dict.Add(_r.wCurrCode, new List<GetRptMarkerTranResult>() { _r });
                }
            }



            try {
                //if (pCompanies.IndexOf(',') >= 0) {
                //    //pCompaniesStr = _info.GetRptFnCompaniesStrByLang(pLocation, String.Empty, pCompanies, pLangCode);
                //    pCompaniesStr = _info.GetCompNameList_ByCompNoList(
                //        new RequestModels.Report.GetCompNameList_ByCompNoListRt {
                //            pCompNo = pCompanies,
                //            pLang = pLangCode
                //        }).FirstOrDefault().CompName;
                //} else {
                //    if (string.IsNullOrEmpty(pCompanies.Trim())) {
                //        pCompaniesStr = string.Empty;
                //    } else {
                //        pCompaniesStr = _info.GetLookUpLang("TT_COMPANY", pCompanies, pLangCode).FirstOrDefault().wTitle;
                //        //int.TryParse(pCompanies, out pCompNo);
                //        ////if (__wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Any()) {
                //        ////    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                //        ////}
                //        //pCompaniesStr = _info.GetRptFnCompaniesStrByCompNoByLang(pLineGrp, String.Empty, pCompNo, pLangCode);
                //    }
                //}

                if (pCages.IndexOf(',') >= 0) {

                    pCompaniesStr = _info.GetCageNameList_ByCageNoList(
                        new RequestModels.Report.GetCageNameList_ByCageNoListRt {
                            pCageCodeIn = pCages,
                            pLang = pLangCode
                        }).FirstOrDefault().CageName;
                } else {
                    if (string.IsNullOrEmpty(pCages.Trim())) {
                        pCompaniesStr = string.Empty;
                    } else {
                        pCompaniesStr = _info.GetCageNameList_ByCageNoList(
                        new RequestModels.Report.GetCageNameList_ByCageNoListRt {
                            pCageCodeIn = pCages,
                            pLang = pLangCode
                        }).FirstOrDefault().CageName;
                        //pCompaniesStr = _info.GetLookUpLang("TT_COMPANY", pCompanies, pLangCode).FirstOrDefault().wTitle;
                        //int.TryParse(pCompanies, out pCompNo);
                        ////if (__wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Any()) {
                        ////    pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wStatus == "A" && (q.wCompNo == pCompNo || pCompNo == 0) && (pLocation == "" || q.wLocation == pLocation)).Select(q => q.wCName).ToArray<string>());
                        ////}
                        //pCompaniesStr = _info.GetRptFnCompaniesStrByCompNoByLang(pLineGrp, String.Empty, pCompNo, pLangCode);
                    }
                }

                if (_markerDataLst.Any()) {

                    var _Currlst = from q in _markerDataLst
                                   group q.wCurrCode
                                   by new { q.wCurrCode };

                    AtRptMarkerTran rptMarkerTranFinal = new AtRptMarkerTran();
                    foreach (var _Curr in _Currlst) {
                        string _currCode = _Curr.Key.wCurrCode;
                        List<GetRptMarkerTranResult> _source = _markerDataLst.Where(x => x.wCurrCode.Equals(_currCode)).Where(x => x.wRptType.Equals("D") || x.wRptType.Equals("S")).ToList();
                        AtRptMarkerTran rptMarkerTran = new AtRptMarkerTran();

                        try {
                            //rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pCompGroupName", Value = (pLangCode == "en-GB" ? __compGroupEName : __compGroupName) + langDict["txtTitle"], PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pCompGroupName", Value = (_lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").FirstOrDefault().wTitle ?? __compGroupName) + " " + langDict["txtTitle"], PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtAgentCode", Value = langDict["txtAgent"] + ":", PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtVisible", Value = langDict["txtVisible"] + ":", PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtIOUTranType", Value = langDict["txtIOUTranType"] + ":", PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtLocation", Value = langDict["txtLocation"] + ":", PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtCurrCode", Value = langDict["txtCurrCode"] + ":", PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtPrintDate", Value = langDict["txtPrintDate"] + ":", PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtDate", Value = langDict["txtDate"] + ":", PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtPrintLocation", Value = langDict["txtPrintLocation"] + ":", PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtCompany", Value = langDict["txtCompany"] + ":", PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pLocation", Value = (string.IsNullOrEmpty(pLocation.Trim())) ? langDict["txtSelectAll"] : _info.GetLookUpLang("TT_COUNTRY", pLocation, pLangCode).FirstOrDefault().wTitle ?? pLocationName, PromptUser = false });

                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pAgentCode", Value = (pAgentCode_Display == "") ? langDict["txtAll"] : (pAgentCode_Display + "(" + pAgentCName + ")"), PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pIOUType", Value = (pIOUType == "S") ? langDict["txtIOUTranType_S"] : (pIOUType == "I") ? langDict["txtIOUTranType_I"] : (pIOUType == "CI") ? langDict["txtIOUTranType_CI"] : (pIOUType == "") ? langDict["txtAll"] : "", PromptUser = false });

                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pDateRange", Value = langDict["txtFrom"] + " " + ((pFDate == null) ? langDict["txtPreliminary"] : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + langDict["txtTo"] + " " + ((pTDate == null) ? langDict["txtLatest"] : pTDate.Value.ToString(ConstantString.STR_DATE)), PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pCompanies", Value = pCompaniesStr, PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATETIME), PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pShowSubLevel", Value = (pShowSubLevel == "Y") ? langDict["txtUnderAgent"] : langDict["txtOwn"], PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pPrtSiteCName", Value = _info.GetLookUpLang("TT_COMPANY", pCompMainNo.ToString(), pLangCode).FirstOrDefault().wTitle, PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtRefNo", Value = langDict["txtRefNo"], PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtRefNo_Rtn", Value = langDict["txtRefNo_Rtn"], PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtMarkerAmount", Value = string.Concat(langDict["txtAmount"], langDict["txtSuffix10K"]), PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtOutstanding", Value = string.Concat(langDict["txtTotSetAmt"], langDict["txtSuffix10K"]), PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtRemark", Value = string.Concat(langDict["txtAccAmount"], langDict["txtSuffix10K"]), PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtPrevious", Value = langDict["txtBFAmount"], PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "pCurrCode", Value = _info.GetLookUpLang("TT_CURRENCY", _dict.FirstOrDefault().Key, pLangCode).FirstOrDefault().wTitle, PromptUser = false });
                            rptMarkerTran.Parameters.Add(new DataDynamics.ActiveReports.Parameter { Key = "txtAccAmount10K", Value = langDict["txtAccAmount"] + langDict["txtSuffix10K"], PromptUser = false });
                        } catch (Exception ex) {
                            //SysUtil.WriteEvtLog("error", "ActiveReport-rMarkerReport add Param", ex);
                            AcsUtils.WriteEvtLog(ex.Message, ex);
                        }

                        rptMarkerTran.SetParam(_markerDataLst.Where(x => x.wCurrCode.Equals(_currCode)).ToList(), langDict, pLangCode);
                        rptMarkerTran.DataSource = _source;


                        rptMarkerTran.Run(false);
                        rptMarkerTranFinal.Document.Pages.AddRange(rptMarkerTran.Document.Pages);
                    }
                    return ExportPDF(rptMarkerTranFinal.Document);
                }
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
                // Response.Write(ex.Message);
            }

            return EmptyPDFDocument;
        }
    }
}