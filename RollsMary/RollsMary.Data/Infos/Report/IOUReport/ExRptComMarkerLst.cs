using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 綜合借貸現況列表
    /// </summary>
    public class ExRptComMarkerLst : BaseExcelReport, IExcelReport {
        public ExRptComMarkerLst(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowSubLevel = "";
            string pShowOverDueOnly = "";
            string pLocation = "";
            string pLocationName = "";
            string pShowByCurrCode = "N";
            string pIncludeInactiveAccount = "Y";
            string pIncludeShareS2 = "";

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
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pRollSource"] is string) pRollSource = __valCollect["pRollSource"].ToString();
            if (__valCollect["pShowByCurrCode"] is string) pShowByCurrCode = __valCollect["pShowByCurrCode"].ToString();
            if (__valCollect["pIncludeNonSettle"] is string) pIncludeNonSettle = __valCollect["pIncludeNonSettle"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            if (__valCollect["pIncludeShareS2"] is string) pIncludeShareS2 = __valCollect["pIncludeShareS2"].ToString();


            try {
                ReportInfo _info = new ReportInfo();

                string _templatePath = __currDirectory + "ExcelTemplate\\RptComMarkerLst.xlsx";
                //_lst = _lst.OrderBy(p=> p.wAgentCode).ToList();
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                #region 借貸
                List<GetRptMarkerListResult> _allLst = _info.GetMarkerList(pAgentCodeIn, pSelectedCompany, pCages, pRefNo, pShowSubLevel, pLineGrp, pShowOverDueOnly,
                                                                       pSettleDate, pShowLineGrp, pIncludeOthLineGrp, pType, pRollSource, pLangCode, pIncludeInactiveAccount, pIncludeShareS2);

                langDict = new Dictionary<string, string>();
                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMarkerLstReport");
                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRFORSPECMARKLSTRPT_Report, "rMarkerLstReport"));  //借貸現況列表
                AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea, "rMarkerLstReport"));                  //地區
                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.wCurrCode, "rMarkerLstReport"));                //貨幣
                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate, "rMarkerLstReport"));                            //日期
                AddLangDict("txtCompCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompCName", Lang.global_txtCageCName, "rMarkerLstReport"));    //廳名
                AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", Lang.txtAgentCode, "rMarkerLstReport"));           //戶號
                AddLangDict("txtAgentCName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCName", Lang.txtAgentCName, "rMarkerLstReport"));        //戶口名稱
                AddLangDict("txtBorrower", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBorrower", Lang.wBorrower, "rMarkerLstReport"));                //借款人
                AddLangDict("txtRealCustName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRealCustName", Lang.txtHasRealCustName, "rMarkerLstReport")); //有實名登記客人名稱
                AddLangDict("txtCurDateTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurDateTime", Lang.txtMarkTime, "rMarkerLstReport"));        //貸款時間
                AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wVoucherNo, "rMarkerLstReport"));                     //單編號
                AddLangDict("txtOutstanding", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOutstanding", Lang.txtOutstandingAmt, "rMarkerLstReport"));  //尚欠金額
                AddLangDict("txtUplvlAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUplvlAgent", Lang.txtUpperAgent, "rMarkerLstReport"));        //上線
                AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", Lang.wTranType, "rMarkerLstReport"));                        //類型
                AddLangDict("txtIOUSource", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUSource", Lang.wRollSource, "rMarkerLstReport"));              //借貸來源
                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.wRemark, "rMarkerLstReport"));                      //備註
                AddLangDict("txtDays", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDays", Lang.txtRollingPeriod_DAY, "rMarkerLstReport"));             //日數
                AddLangDict("txtDeadline", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDeadline", Lang.wExpirePeriod, "rMarkerLstReport"));            //限期
                AddLangDict("txtOverdue", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverdue", Lang.global_txtTtlExpireOutstanding, "rMarkerLstReport"));//過期           
                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord, "rMarkerLstReport"));           //沒有記錄
                AddLangDict("txtGrandTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrandTotal", Lang.txtTotal, "rMarkerLstReport"));             //總計
                AddLangDict("txtSubTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSubTotal", Lang.txtSubTotal, "rMarkerLstReport"));            //小計
                AddLangDict("txt10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txt10K", Lang.global_txtTenk, "rMarkerLstReport"));                     //萬
                AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rMarkerLstReport"));
                AddLangDict("txtOverdueMarkerM", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOverdueMarkerM", Lang.global_optMarker_M, "rMarkerLstReport"));  //過期M
                AddLangDict("txtAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAll", Lang.txtAll, "rMarkerLstReport"));  //All
                AddLangDict("txtFreezeAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFreezeAmt", Lang.txtRptFreezeAmt, "rMarkerLstReport"));  //All
                AddLangDict("txtFreezeOutstanding", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFreezeOutstanding", Lang.txtFreezeOutstanding, "rMarkerLstReport"));  //All


                foreach (RollSourceModel iou in RollSource.Options_RollSource_All)
                    AddLangDict(iou.Key, _info.GetRptTranslatedCode(_langLst, pLangCode, iou.Key, iou.Title, "rMarkerLstReport"));

                Dictionary<string, List<GetRptMarkerListResult>> _dict = new Dictionary<string, List<GetRptMarkerListResult>>();

                foreach (GetRptMarkerListResult _rec in _allLst) {
                    if (!__isMacauTime && _rec.wCurDateTime != null) {
                        _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                        ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                    }

                    if (_dict.ContainsKey(_rec.wCurrCode)) {
                        _dict[_rec.wCurrCode].Add(_rec);
                    } else {
                        _dict.Add(_rec.wCurrCode, new List<GetRptMarkerListResult>() { _rec });
                    }
                }

                if (pLangCode == "en-GB") {
                    if (pLocation == "")   // Select All
                        pLocationName = langDict["txtSelectAll"];
                    else {
                        pLocationName = _info.GetRptLookUpList(pShowLineGrp, "COUNTRY", pLocation, "Y").FirstOrDefault().wDescr ?? pLocationName;
                    }
                }

                _tempWS.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _tempWS.Cells["D2"].Value = langDict["txtCurrCode"] + ":";
                _tempWS.Cells["A3"].Value = langDict["txtDate"] + ":";
                _tempWS.Cells["A4"].Value = langDict["txtType"] + ":";
                int __startRow = 6;
                string headerRowStr = (__startRow - 1).ToString();
                _tempWS.Cells["A" + headerRowStr].Value = langDict["txtCompCName"];
                _tempWS.Cells["C" + headerRowStr].Value = langDict["txtAgentCode"];
                _tempWS.Cells["D" + headerRowStr].Value = langDict["txtAgentCName"];
                _tempWS.Cells["E" + headerRowStr].Value = langDict["txtBorrower"];
                _tempWS.Cells["F" + headerRowStr].Value = langDict["txtRealCustName"];
                _tempWS.Cells["G" + headerRowStr].Value = langDict["txtCurDateTime"];
                _tempWS.Cells["H" + headerRowStr].Value = langDict["txtRefNo"];
                _tempWS.Cells["I" + headerRowStr].Value = langDict["txtOutstanding"];
                _tempWS.Cells["J" + headerRowStr].Value = langDict["txtFreezeAmt"];
                _tempWS.Cells["K" + headerRowStr].Value = langDict["txtFreezeOutstanding"];
                _tempWS.Cells["L" + headerRowStr].Value = langDict["txtUplvlAgent"];
                _tempWS.Cells["M" + headerRowStr].Value = langDict["txtType"];
                _tempWS.Cells["N" + headerRowStr].Value = langDict["txtIOUSource"];
                _tempWS.Cells["O" + headerRowStr].Value = langDict["txtRemark"];
                _tempWS.Cells["P" + headerRowStr].Value = langDict["txtDays"];
                _tempWS.Cells["Q" + headerRowStr].Value = langDict["txtDeadline"];
                _tempWS.Cells["R" + headerRowStr].Value = langDict["txtOverdue"];

                _tempWS.Cells["A1"].Value = (pLangCode == "en-GB" ? __compGroupEName : __compGroupName) + " " + langDict["txtTitle"];
                //_tempWS.Cells["E2"].Value = __wcf.GetCurrCode(pLocation);
                _tempWS.Cells["B2"].Value = pLocationName;
                _tempWS.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["E4"].Value = pLangCode == "en-GB" ? __compMainEName : __compMainName;
                _tempWS.Cells["B4"].Value = (pShowOverDueOnly == "Y") ? langDict["txtOverdueMarkerM"] : langDict["txtAll"];
                int _startRow = 6;
                foreach (KeyValuePair<string, List<GetRptMarkerListResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_tempWS.Name + "-" + _itemLst.Key, _tempWS);
                    int startRow = _startRow;
                    _ws.Cells["E2"].Value = _itemLst.Key;
                    List<GetRptMarkerListResult> _lst = _itemLst.Value;
                    List<string> agentCodes = (from p in _lst
                                               select p.wAgentCode).Distinct().ToList();

                    foreach (var agentCode in agentCodes) {
                        DateTime startTime = __localDateTimeNow;
                        var items = _lst.Where(q => q.wAgentCode == agentCode).OrderByDescending(p => p.wCurDateTime);

                        foreach (var item in items) {
                            TimeSpan span = __localDateTimeNow - startTime;
                            string _rowId = startRow.ToString();
                            //_ws.Cells["A" + _rowId].Value = item.wCName;
                            _ws.Cells["A" + _rowId].Value = item.wCageCName;
                            _ws.Cells["B" + _rowId].Value = item.wShareCode;
                            _ws.Cells["C" + _rowId].Value = item.wAgentCode_Display;
                            _ws.Cells["D" + _rowId].Value = item.wAgentCName;
                            _ws.Cells["E" + _rowId].Value = item.wBorrower;
                            _ws.Cells["F" + _rowId].Value = item.wRealCustName;
                            _ws.Cells["G" + _rowId].Value = item.wCurDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                            _ws.Cells["H" + _rowId].Value = item.wRefNo;
                            _ws.Cells["I" + _rowId].Value = item.wOutstanding / 10000;
                            _ws.Cells["J" + _rowId].Value = item.wFreezeAmt / 10000;
                            _ws.Cells["K" + _rowId].Value = (item.wOutstanding - item.wFreezeAmt) / 10000;
                            _ws.Cells["L" + _rowId].Value = item.wParentAgent;
                            _ws.Cells["M" + _rowId].Value = item.wTranTypeDesc;
                            _ws.Cells["N" + _rowId].Value = (!string.IsNullOrEmpty(item.wRollSource)) ? ((langDict.ContainsKey(item.wRollSource)) ? langDict[item.wRollSource] : item.wRollSource) : string.Empty;
                            _ws.Cells["O" + _rowId].Value = item.wRemark;
                            _ws.Cells["P" + _rowId].Value = item.wPassDays;
                            _ws.Cells["Q" + _rowId].Value = item.wCreditDay;
                            _ws.Cells["R" + _rowId].Value = item.wOverDueDays;
                            _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 18, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            for (int i = 0; i < 18; i++) {
                                ExcelCell _cell = _ws.Cells[startRow - 1, i];
                                _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                            }
                            startRow++;

                        }

                        // Total of each agent
                        _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 18, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        for (int i = 0; i < 18; i++) {
                            ExcelCell _cell = _ws.Cells[startRow - 1, i];
                            _cell.Style.FillPattern.SetSolid(Color.LightGray);
                            _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        }

                        var agentTotal = items.Sum(p => p.wOutstanding) / 10000;
                        var FreezeTotal = items.Sum(p => p.wFreezeAmt) / 10000;
                        var FreezeOutStanding = agentTotal - FreezeTotal;

                        _ws.Cells["H" + startRow.ToString()].Value = langDict["txtSubTotal"];
                        _ws.Cells["I" + startRow.ToString()].Value = ((int)agentTotal).ToString() + langDict["txt10K"];
                        _ws.Cells["J" + startRow.ToString()].Value = ((int)FreezeTotal).ToString() + langDict["txt10K"];
                        _ws.Cells["K" + startRow.ToString()].Value = ((int)FreezeOutStanding).ToString() + langDict["txt10K"];
                        startRow++;
                    }
                    var Total = _lst.Sum(p => p.wOutstanding) / 10000;
                    string paddingStr = "***";
                    _ws.Cells["A" + startRow.ToString()].Value = paddingStr;
                    _ws.Cells["B" + startRow.ToString()].Value = paddingStr;
                    _ws.Cells["C" + startRow.ToString()].Value = paddingStr;
                    _ws.Cells["D" + startRow.ToString()].Value = paddingStr;
                    _ws.Cells["E" + startRow.ToString()].Value = paddingStr;
                    _ws.Cells["F" + startRow.ToString()].Value = paddingStr;
                    _ws.Cells["G" + startRow.ToString()].Value = paddingStr;
                    _ws.Cells["H" + startRow.ToString()].Value = langDict["txtGrandTotal"];
                    _ws.Cells["I" + startRow.ToString()].Value = Lang.txtAltogether + ((int)Total).ToString() + langDict["txt10K"];
                    _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 18, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    for (int i = 0; i < 18; i++) {
                        ExcelCell _cell = _ws.Cells[startRow - 1, i];
                        _cell.Style.FillPattern.SetSolid(Color.LightGray);
                        _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    }

                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + _startRow.ToString()].Value = langDict["txtNoRecord"];
                    var wsNew = __excel.Worksheets.AddCopy(_tempWS.Name + "1", _tempWS);
                    __excel.Worksheets[0].Delete();
                    wsNew.Name = wsNew.Name.Substring(0, wsNew.Name.Length - 1);
                } else {
                    __excel.Worksheets[0].Delete();
                }
                #endregion

                //2019-08-19 IsTelB時隱藏營運和海外
                if (!base.__IsTelB) {
                    #region 營運&海外
                    string[] pTypes = new string[] { "Y", "F" };
                    foreach (var _pType in pTypes) {
                        List<GetRptSpecialMarkerLstResult> _lst = _info.GetSpecialMarkerList(pAgentCodeIn, pSelectedCompany, pCages, pRefNo, pShowSubLevel, pLineGrp, pShowOverDueOnly,
                                                                         pSettleDate, pShowLineGrp, pIncludeOthLineGrp, _pType, pLangCode, pShowByCurrCode, pIncludeNonSettle).Where(x => x.wOutstanding != 0).ToList();
                        if (!__isMacauTime && _lst.Count() > 0) {
                            foreach (GetRptSpecialMarkerLstResult _rec in _lst) {
                                if (_rec.wLoanDateTime != null) {
                                    _rec.wLoanDateTime = ((DateTime)_rec.wLoanDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                    ((DateTime)_rec.wLoanDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wLoanDateTime)) ? 1 : 0);
                                }
                                if (_rec.wCheckOutDateTime != null) {
                                    _rec.wCheckOutDateTime = ((DateTime)_rec.wCheckOutDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                                    ((DateTime)_rec.wCheckOutDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCheckOutDateTime)) ? 1 : 0);
                                }
                            }
                        }

                        List<string> currCodes = (from p in _lst
                                                  select p.wCurrCode).Distinct().ToList();


                        //__excel = ExcelFile.Load(_templatePath);

                        _tempWS = __excel.Worksheets[0];
                        if (pShowByCurrCode == "Y") {
                            for (int i = 0; i < currCodes.Count; i++) {
                                ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_tempWS.Name + "-" + currCodes[i], _tempWS);
                                SetWorkSheet(_ws, _lst.Where(x => x.wCurrCode.Equals(currCodes[i])).ToList(), currCodes[i], pLocationName, pShowOverDueOnly, _pType);
                            }
                        } else {
                            ExcelWorksheet _ws = __excel.Worksheets.AddCopy(_tempWS.Name + "-HKD", _tempWS);
                            SetWorkSheet(_ws, _lst, "HKD", pLocationName, pShowOverDueOnly, _pType);
                        }
                        __excel.Worksheets[0].Delete();
                    }

                    #endregion
                } else {
                    __excel.Worksheets[0].Delete();
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }


        private ExcelWorksheet SetWorkSheet(ExcelWorksheet pWS, List<GetRptSpecialMarkerLstResult> pLst, string pCurrCode, string pLocationName, string pShowOverDueOnly, string _pType) {

            //pWS.Name = pCurrCode;

            List<string> agentCodes = (from p in pLst
                                       select p.wAgentCode).Distinct().ToList();

            if (_pType == "C")
                pWS.Cells["A1"].Value = __compGroupName + Lang.txtRptSpecialMarkerLst_C;

            if (_pType == "Y") {
                pWS.Cells["A1"].Value = __compGroupName + Lang.txtRptSpecialMarkerLst_Y;
                pWS.Cells["B5"].Value = Lang.txtSPIOURefNo;
            }

            if (_pType == "F")
                pWS.Cells["A1"].Value = __compGroupName + Lang.txtRptSpecialMarkerLst_F;

            pWS.Cells["E2"].Value = pCurrCode;
            pWS.Cells["B2"].Value = pLocationName;
            pWS.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
            pWS.Cells["B4"].Value = (pShowOverDueOnly == "Y") ? Lang.global_optMarker_M : Lang.txtAll;
            pWS.Cells["E4"].Value = __compMainName;
            pWS.Cells["G2"].Value = ((pIncludeNonSettle == "Y" && _pType == "F") ? Lang.txtIncludeNonSettle : "");
            int startRow = 6;

            HeaderCellFormat(pWS);


            if (pLst.Count() > 0) {
                foreach (var agentCode in agentCodes) {
                    DateTime startTime = __localDateTimeNow;
                    var items = pLst.Where(q => q.wAgentCode == agentCode).OrderByDescending(p => p.wCurDateTime);

                    foreach (var item in items) {
                        TimeSpan span = __localDateTimeNow - startTime;
                        string _rowId = startRow.ToString();
                        pWS.Cells["A" + _rowId].Value = item.wCageCName;
                        if (_pType == "Y") {
                            pWS.Cells["B" + _rowId].Value = item.wOperateRefNo;
                        }
                        pWS.Cells["C" + _rowId].Value = item.wAgentCode_Display;
                        pWS.Cells["D" + _rowId].Value = item.wAgentCName;
                        pWS.Cells["E" + _rowId].Value = item.wBorrower;
                        pWS.Cells["F" + _rowId].Value = item.wLoanDateTime.Value.ToString("yy-MM-dd");
                        pWS.Cells["G" + _rowId].Value = item.wCheckOutDateTime.HasValue ? item.wCheckOutDateTime.Value.ToString("yy-MM-dd") : "";
                        pWS.Cells["H" + _rowId].Value = item.wRefNo;
                        pWS.Cells["I" + _rowId].Value = item.wOutstanding / 10000;
                        if (item.wType == "F") {
                            pWS.Cells["J" + _rowId].Value = item.wSiteCName ?? "";
                        } else {
                            pWS.Cells["J" + _rowId].Value = item.wBetLocation;
                        }
                        pWS.Cells["K" + _rowId].Value = item.wParentAgent;
                        pWS.Cells["L" + _rowId].Value = item.wTranTypeDesc;
                        pWS.Cells["M" + _rowId].Value = item.wRemark;
                        pWS.Cells["N" + _rowId].Value = item.wPassDays;
                        pWS.Cells["O" + _rowId].Value = item.wCreditDay;
                        pWS.Cells["P" + _rowId].Value = item.wOverDueDays;
                        pWS.Cells.GetSubrangeRelative(startRow - 1, 0, 16, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        for (int i = 0; i < 16; i++) {
                            ExcelCell _cell = pWS.Cells[startRow - 1, i];
                            _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        }

                        DetailCellFormat(pWS, startRow - 1);
                        startRow++;
                    }

                    // Total of each agent
                    TotalCellFormat(pWS, startRow - 1);
                    var agentTotal = items.Sum(p => p.wOutstanding) / 10000;
                    pWS.Cells["H" + startRow.ToString()].Value = Lang.txtSubTotal;
                    pWS.Cells["I" + startRow.ToString()].Value = ((int)agentTotal).ToString() + Lang.global_txtTenk;
                    startRow++;

                }
                var Total = pLst.Sum(p => p.wOutstanding) / 10000;
                string paddingStr = "***";
                pWS.Cells["A" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["B" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["C" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["D" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["E" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["F" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["G" + startRow.ToString()].Value = paddingStr;
                pWS.Cells["H" + startRow.ToString()].Value = Lang.txtTotal;
                pWS.Cells["I" + startRow.ToString()].Value = Lang.txtAltogether + ((int)Total).ToString() + Lang.global_txtTenk;

                TotalCellFormat(pWS, startRow - 1);

                //Hide column for non-F report
                if (_pType != "F")
                    pWS.Cells["J4"].Value = Lang.txtSite;
                //    _ws.Columns["I"].Hidden = true;

                if (_pType == "C") {
                    pWS.Columns["F"].Delete();
                }
            } else {
                pWS.Cells["A" + startRow.ToString()].Value = Lang.txtMsgNoRecord;
            }

            pWS.Panes = new WorksheetPanes(PanesState.Frozen, 15, 5, "P6", PanePosition.BottomRight);

            return pWS;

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

            pWS.Cells["A2"].Value = Lang.txtArea + ":";
            pWS.Cells["A3"].Value = Lang.wDate + ":";
            pWS.Cells["A4"].Value = Lang.wType + ":";
            pWS.Cells["D2"].Value = Lang.wCurrCode + ":";
            pWS.Cells["D4"].Value = Lang.txtRptPrintLocation + ":";
            //Column Name
            pWS.Cells["A5"].Value = Lang.txtRptPrintLocation;
            pWS.Cells["C5"].Value = Lang.txtAgentNum;
            pWS.Cells["D5"].Value = Lang.txtAgentCName;
            pWS.Cells["E5"].Value = Lang.global_txtBorrower;
            pWS.Cells["F5"].Value = Lang.txtIOUTime;
            pWS.Cells["G5"].Value = Lang.txtSettlementTime;
            pWS.Cells["H5"].Value = Lang.wVoucherNo;
            pWS.Cells["I5"].Value = Lang.txtOutstandingAmt;
            pWS.Cells["J5"].Value = Lang.wCountry;
            pWS.Cells["K5"].Value = Lang.global_txtUpperAgent;
            pWS.Cells["L5"].Value = Lang.global_txtTypeCode;
            pWS.Cells["M5"].Value = Lang.wRemark;
            pWS.Cells["N5"].Value = Lang.txtRollingPeriod_DAY;
            pWS.Cells["O5"].Value = Lang.wExpirePeriod;
            pWS.Cells["P5"].Value = Lang.global_txtTtlExpireOutstanding;

            pWS.Cells.GetSubrangeAbsolute(0, 0, 0, 15).Merged = true;
            pWS.Cells["A1"].Style = _style1;
            pWS.Cells.GetSubrangeAbsolute(1, 0, 3, 8).Style = _style2;
            pWS.Cells["J4"].Style = _style3;
            pWS.Cells.GetSubrangeAbsolute(4, 0, 4, 15).Style = _style4;
            pWS.Cells["G2"].Style = _style3;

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


            pWS.Cells.GetSubrangeAbsolute(pRowNum, 0, pRowNum, 11).Style = _style1;
            pWS.Cells[pRowNum, 12].Style = _style2;
            pWS.Cells.GetSubrangeAbsolute(pRowNum, 13, pRowNum, 15).Style = _style1;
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

            pWS.Cells.GetSubrangeAbsolute(pRowNum, 0, pRowNum, 15).Style = _style4;
        }
    }
}
