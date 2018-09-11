using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using RollsMary.Share;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using DataDynamics.ActiveReports;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.Infos.Report {

    /// <summary>
    /// 即出碼佣糧單
    /// ExportAtRptSettleTranInstant
    /// </summary>
    public class AtRptSettleTranInstantV2Report : BaseActiveReport, IActiveReport {
        private List<GetRptLangResult> __langList;
        private List<GetLookUpLangResult> __lookuplangList;
        private string __langCode;

        public AtRptSettleTranInstantV2Report(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            string pPaidAtMacau = "";
            decimal pCommToHKDFxRate = 0;
            string pCurrLst = "";
            string pInstantCardCodeInBPlay = "";
            //   string pPlayTypeCardLst = "";
            string pIsConfirm = "N";
            string pCompCurrencyLst = "";
            string _compGrpName = "";
            //  string pCommRateMILst = "";
            string pAuthBy = "";
            string pCageCodeIn = "";
            string pCounter = "";

            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pShift"] is string) pShift = __valCollect["pShift"].ToString();
            if (__valCollect["pYearMth"] is string) pYearMth = __valCollect["pYearMth"].ToString();
            if (__valCollect["pAgentCodeIns"] is string) pAgentCodeIns = __valCollect["pAgentCodeIns"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            //  if (__valCollect["pCompLst"] is string) pCompLst = __valCollect["pCompLst"].ToString();
            //  if (__valCollect["pCommRateLst"] is string) pCommRateLst = __valCollect["pCommRateLst"].ToString();
            if (__valCollect["pMode"] is string) pMode = __valCollect["pMode"].ToString();
            if (__valCollect["pSettleTranNo"] is string) pSettleTranNo = __valCollect["pSettleTranNo"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pDeductExpOpt"] is string) int.TryParse(__valCollect["pDeductExpOpt"].ToString(), out pDeductExpOpt);
            if (__valCollect["pInstantCardCodeIn"] is string) pInstantCardCodeIn = __valCollect["pInstantCardCodeIn"].ToString();
            if (__valCollect["pWatermark"] is string) pWatermark = __valCollect["pWatermark"].ToString();
            if (__valCollect["pPaidAtMacau"] is string) pPaidAtMacau = __valCollect["pPaidAtMacau"].ToString();
            if (__valCollect["pCommToHKDFxRate"] is string) Decimal.TryParse(__valCollect["pCommToHKDFxRate"].ToString(), out pCommToHKDFxRate);
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pCurrLst"] is string) pCurrLst = __valCollect["pCurrLst"].ToString();
            if (__valCollect["pGlobalPointFxRate"] is string) Decimal.TryParse(__valCollect["pGlobalPointFxRate"].ToString(), out pGlobalPointFxRate);
            if (__valCollect["pSettleType"] is string) pSettleType = __valCollect["pSettleType"].ToString();
            //if (__valCollect["pDrinkRateLst"] is string) pDrinkRateLst = __valCollect["pDrinkRateLst"].ToString();
            if (__valCollect["pInstantCardCodeInBPlay"] is string) pInstantCardCodeInBPlay = __valCollect["pInstantCardCodeInBPlay"].ToString();
            // if (__valCollect["pPlayTypeCardLst"] is string) pPlayTypeCardLst = __valCollect["pPlayTypeCardLst"].ToString();
            if (__valCollect["pCompCurrencyLst"] is string) pCompCurrencyLst = __valCollect["pCompCurrencyLst"].ToString();
            if (__valCollect["pIsConfirm"] is string) pIsConfirm = __valCollect["pIsConfirm"].ToString();
            // if (__valCollect["pCommRateMILst"] is string) pCommRateMILst = __valCollect["pCommRateMILst"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pAuthBy"] is string) pAuthBy = __valCollect["pAuthBy"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pCounter"] is string) pCounter = __valCollect["pCounter"].ToString();

            //pCompNo = 10;
            //pYearMth = "201206";
            //pAgentCodeIns = "1000000158";

            //pSettleTranNo = "10_20130206_000093";
            var _info = new ReportInfo();
            SetSettleInstantResult _item = new SetSettleInstantResult();
            //mCompany _comp = _wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).FirstOrDefault();
            var _comp = _info.GetCompany(pCompNo);
            //mUsr _usr = _wcf.GetMUsrByRowID(Convert.ToInt64(pUpdBy)).FirstOrDefault();
            var _usr = _info.GetMUsrById(Convert.ToInt64(pUpdBy));
            string pCurrCode = "";
            string pCurrCodeName = "";
            string _SettleLocationGrp = "";

            if (string.IsNullOrEmpty(pLangCode))
                __langCode = "zh-TW";
            else
                __langCode = pLangCode;

            // Get lang list record
            __langList = _info.GetRptLang(__langCode, "AtRptSettleTranInstantV2");

            if (pMode == "P" && pCompNo > 0)
                _SettleLocationGrp = _info.GetLocationGrpByCompNo(pCompNo);
            else
                _SettleLocationGrp = pLocationGrp;


            pCurrCode = _info.GetCurrCodeLocationGrp(_SettleLocationGrp);
            pCurrCodeName = _info.GetCurrencyCName(pCurrCode);

            __lookuplangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" || q.wType == "TT_LOCATION" || q.wType == "TT_LINEGRP" || q.wType == "TT_CAGE").ToList();
            _compGrpName = __lookuplangList.Where(q => q.wType == "TT_LINEGRP" && q.wCode == (pLineGrp ?? "")).FirstOrDefault().wTitle ?? "";

            int sCompNo = 0;

            string _tmpStr = "";

            if (pMode == "P" && pCompNo > 0)
                sCompNo = pCompNo;

            if (pIsConfirm != "Y") {
                List<SetSettleInstantV2Result> _instantLst = _info.GetSettleInstantRptHeaderV2(sCompNo, pFDate, pShift, pYearMth, pAgentCodeIns, pLineGrp, pMode, pSettleTranNo, pUpdBy,
                                                                                pDeductExpOpt, pInstantCardCodeIn, pPaidAtMacau, pCommToHKDFxRate, pLocationGrp, pGlobalPointFxRate, pCurrLst, 0, string.Empty,
                                                                                pSettleType, pInstantCardCodeInBPlay, pCompCurrencyLst, pAuthBy, pCageCodeIn, pCounter).Where(q => q.wCompNo != 30 && q.wCompNo != 35).ToList();
                List<SetSettleInstantV2Result> _instantDtlLst = _info.GetSettleInstantRptDetailV2(sCompNo, pFDate, pShift, pYearMth, pAgentCodeIns, pLineGrp, pMode, pSettleTranNo, pUpdBy,
                                                                                pDeductExpOpt, pInstantCardCodeIn, pPaidAtMacau, pCommToHKDFxRate, pLocationGrp, pGlobalPointFxRate, pCurrLst, 0, string.Empty,
                                                                                pSettleType, pInstantCardCodeInBPlay, pCompCurrencyLst, pAuthBy, pCageCodeIn, pCounter).OrderBy(q => q.wCompNo).ToList();
                if (_instantLst.Count() > 0 || _instantDtlLst.Count() > 0) {
                    if (!__isMacauTime) {
                        foreach (SetSettleInstantV2Result _rec in _instantLst) {
                            if (_rec.wCurDateTime != null) {
                                _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                            }
                        }
                        foreach (SetSettleInstantV2Result _rec in _instantDtlLst) {
                            if (_rec.wCurDateTime != null) {
                                _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                            }
                        }
                    }
                    ActiveReport rptSettleTranInstant = null;
                    if (_instantDtlLst.Count() == 1 && _instantDtlLst.FirstOrDefault().wCompNo == 0) {
                        //Response.Write(_instantDtlLst.FirstOrDefault().wRtnStatus.ToString());
                        //throw new Exception(_instantDtlLst.FirstOrDefault().wRtnStatus.ToString());

                        //use simple active report to display reponse
                        rptSettleTranInstant = new AtRptResponse();

                        rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pResponse", Value = _instantDtlLst.FirstOrDefault().wRtnStatus.ToString(), PromptUser = false });
                        rptSettleTranInstant.Run(false);
                        return ExportPDF(rptSettleTranInstant.Document);
                    }
                    rptSettleTranInstant = new AtRptSettleTranInstantV2();
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSeqNo", Value = pSeqNo, PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _instantDtlLst.FirstOrDefault().wAgentCode, PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _instantDtlLst.FirstOrDefault().wAgentCName, PromptUser = false });


                    if (pMode == "P") {
                        _tmpStr = (__lookuplangList.Where(q => q.wType == "TT_COMPANY" && q.wCode == (_instantLst.FirstOrDefault().wCompNo.ToString())).FirstOrDefault().wTitle) ?? "";
                        rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = _tmpStr, PromptUser = false });
                        //rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = _instantLst.FirstOrDefault().wCompCName, PromptUser = false });
                    } else {
                        _tmpStr = _comp != null ? _comp.wCompNo.ToString() : "";
                        _tmpStr = (__lookuplangList.Where(q => q.wType == "TT_COMPANY" && q.wCode == _tmpStr).FirstOrDefault().wTitle) ?? "";
                        rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = _tmpStr, PromptUser = false });
                        //rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = (_comp != null ? _comp.wCName : ""), PromptUser = false });
                    }

                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = (_usr != null ? _usr.wCName : ""), PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                    var dateStr = Utils.DateTimeToString(_instantDtlLst.FirstOrDefault().wCurDateTime);
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurDateTime", Value = dateStr.Length >= 16 ? dateStr.Substring(0, 16) : "", PromptUser = false });
                    _tmpStr = (__lookuplangList.Where(q => q.wType == "TT_COMPANY" && q.wCode == pCompMainNo.ToString()).FirstOrDefault().wTitle) ?? "";

                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = _tmpStr, PromptUser = false });
                    //rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCodeName", Value = pCurrCodeName, PromptUser = false });

                    if (_instantDtlLst.Count() > 0) {
                        foreach (var item in _instantDtlLst) {
                            item.w_TotalRoll = item.w_TotalRoll == 0 ? null : item.w_TotalRoll / 10000;
                            item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                            item.wMI_Roll = item.wMI_Roll == 0 ? null : item.wMI_Roll / 10000;
                            item.wCurTotExp = item.wCurTotExp == 0 ? null : -1 * item.wCurTotExp;
                            item.wCurTotExp_Card = item.wCurTotExp_Card == 0 ? null : -1 * item.wCurTotExp_Card;
                            item.wExpRemain = item.wExpRemain == 0 ? null : -1 * item.wExpRemain;
                            item.wPenaltyDeduct = item.wPenaltyDeduct == 0 ? null : -1 * item.wPenaltyDeduct;
                        }
                    }

                    //if (_instantLst.Count() > 0)
                    //{
                    //    foreach (var item in _instantLst)
                    //    {
                    //        item.wCommissionCutoff = item.wCommissionCutoff == 0 ? null : item.wCommissionCutoff / 10000;
                    //    }
                    //}

                    ((AtRptSettleTranInstantV2)rptSettleTranInstant).SetParam(_instantLst, _instantDtlLst, __langList, __langCode, __lookuplangList, _compGrpName, pYearMth);
                    // rptSettleTranInstant.DataSource = _instantLst;
                    rptSettleTranInstant.DataSource = _instantDtlLst.Where(q => q.wTranType == "RPD").ToList();

                    //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = "AA1", PromptUser = false });
                    //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = "周生", PromptUser = false });
                    Bitmap _watermark = new Bitmap(1000, 800);
                    Graphics _g = Graphics.FromImage(_watermark);
                    StringFormat _strFormat = new StringFormat();
                    _strFormat.Alignment = StringAlignment.Center;
                    _strFormat.LineAlignment = StringAlignment.Center;
                    _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormat);
                    rotateImage(_watermark, 45);

                    if (!string.IsNullOrEmpty(pWatermark)) rptSettleTranInstant.Watermark = _watermark;
                    rptSettleTranInstant.Run(false);

                    return ExportPDF(rptSettleTranInstant.Document);
                } else {
                    PrintNotRecord();
                    return EmptyPDFDocument;
                }
            } else {
                List<GetSettleInstantPrintOutV2Result> _instantLst = _info.GetSettleInstantRptV2(pYearMth, pLineGrp, "H", pSettleTranNo, pLocationGrp).ToList();
                List<GetSettleInstantPrintOutV2Result> _instantDtlLst = _info.GetSettleInstantRptV2(pYearMth, pLineGrp, "D", pSettleTranNo, pLocationGrp).OrderBy(q => q.wCompNo).ToList();
                if (_instantLst.Count() > 0 || _instantDtlLst.Count() > 0) {
                    if (!__isMacauTime) {
                        foreach (GetSettleInstantPrintOutV2Result _rec in _instantLst) {
                            if (_rec.wCurDateTime != null) {
                                _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                            }
                        }
                        foreach (GetSettleInstantPrintOutV2Result _rec in _instantDtlLst) {
                            if (_rec.wCurDateTime != null) {
                                _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                            }
                        }
                    }
                    ActiveReport rptSettleTranInstant = null;
                    if (_instantDtlLst.Count() == 1 && _instantDtlLst.FirstOrDefault().wCompNo == 0) {
                        //Response.Write(_instantDtlLst.FirstOrDefault().wRtnStatus.ToString());
                        //throw new Exception(_instantDtlLst.FirstOrDefault().wRtnStatus.ToString());

                        //use simple active report to display reponse
                        rptSettleTranInstant = new AtRptResponse();

                        rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pResponse", Value = _instantDtlLst.FirstOrDefault().wRtnStatus.ToString(), PromptUser = false });
                        rptSettleTranInstant.Run(false);
                        return ExportPDF(rptSettleTranInstant.Document);
                    }
                    rptSettleTranInstant = new AtRptSettleTranInstantV2();
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pYear", Value = pYearMth.Substring(0, 4), PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pMonth", Value = pYearMth.Substring(4, 2), PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pSeqNo", Value = pSeqNo, PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = _instantDtlLst.FirstOrDefault().wAgentCode, PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = _instantDtlLst.FirstOrDefault().wAgentCName, PromptUser = false });

                    _tmpStr = (__lookuplangList.Where(q => q.wType == "TT_COMPANY" && q.wCode == (_instantLst.FirstOrDefault().wCompNo.ToString())).FirstOrDefault().wTitle) ?? "";

                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = _tmpStr, PromptUser = false });
                    //rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompCName", Value = _instantLst.FirstOrDefault().wCompCName, PromptUser = false });

                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pUpdByCName", Value = (_usr != null ? _usr.wCName : ""), PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCompGroupName", Value = __compGroupName, PromptUser = false });
                    var dateStr = Utils.DateTimeToString(_instantDtlLst.FirstOrDefault().wCurDateTime);
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurDateTime", Value = dateStr.Length >= 16 ? dateStr.Substring(0, 16) : "", PromptUser = false });

                    _tmpStr = (__lookuplangList.Where(q => q.wType == "TT_COMPANY" && q.wCode == pCompMainNo.ToString()).FirstOrDefault().wTitle) ?? "";
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = _tmpStr, PromptUser = false });
                    //rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtSiteCName", Value = __compMainShortName, PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pPrtDateTime", Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE), PromptUser = false });
                    rptSettleTranInstant.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pCurrCodeName", Value = pCurrCodeName, PromptUser = false });

                    if (_instantDtlLst.Count() > 0) {
                        foreach (var item in _instantDtlLst) {
                            item.w_TotalRoll = item.w_TotalRoll == 0 ? null : item.w_TotalRoll / 10000;
                            item.wC_Roll = item.wC_Roll == 0 ? null : item.wC_Roll / 10000;
                            item.wMI_Roll = item.wMI_Roll == 0 ? null : item.wMI_Roll / 10000;
                            item.wCurTotExp = item.wCurTotExp == 0 ? null : -1 * item.wCurTotExp;
                            item.wCurTotExp_Card = item.wCurTotExp_Card == 0 ? null : -1 * item.wCurTotExp_Card;
                            item.wExpRemain = item.wExpRemain == 0 ? null : -1 * item.wExpRemain;
                            item.wPenaltyDeduct = item.wPenaltyDeduct == 0 ? null : -1 * item.wPenaltyDeduct;
                        }
                    }

                    //if (_instantLst.Count() > 0)
                    //{
                    //    foreach (var item in _instantLst)
                    //    {
                    //        item.wCommissionCutoff = item.wCommissionCutoff == 0 ? null : item.wCommissionCutoff / 10000;
                    //    }
                    //}

                    ((AtRptSettleTranInstantV2)rptSettleTranInstant).SetRptParam(_instantLst, _instantDtlLst, __langList, __langCode, __lookuplangList, _compGrpName, pYearMth);
                    // rptSettleTranInstant.DataSource = _instantLst;
                    rptSettleTranInstant.DataSource = _instantDtlLst.Where(q => q.wTranType == "RPD").ToList();

                    //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCode", Value = "AA1", PromptUser = false });
                    //rptSalarySummary.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pAgentCName", Value = "周生", PromptUser = false });
                    Bitmap _watermark = new Bitmap(1000, 800);
                    Graphics _g = Graphics.FromImage(_watermark);
                    StringFormat _strFormat = new StringFormat();
                    _strFormat.Alignment = StringAlignment.Center;
                    _strFormat.LineAlignment = StringAlignment.Center;
                    _g.DrawString(pWatermark, new Font("Tahoma", 120), Brushes.LightGray, new RectangleF(0, 0, 1000, 800), _strFormat);
                    rotateImage(_watermark, 45);

                    if (!string.IsNullOrEmpty(pWatermark)) rptSettleTranInstant.Watermark = _watermark;
                    rptSettleTranInstant.Run(false);

                    return ExportPDF(rptSettleTranInstant.Document);
                } else {
                    PrintNotRecord();
                    return EmptyPDFDocument;
                }
            }
        }
    }
}