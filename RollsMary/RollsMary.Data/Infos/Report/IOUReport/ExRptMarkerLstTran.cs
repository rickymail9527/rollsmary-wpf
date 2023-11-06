using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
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
    /// 12.借貸還款列表 (rpt link)
    /// Export12RptMarkerLstTranReport
    /// </summary>
    public class ExRptMarkerLstTran : BaseExcelReport, IExcelReport {

        public ExRptMarkerLstTran(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pShowSubLevel = "";
            string pLocation = "";
            string pLocationName = "";
            bool pShowUsrId = true;
            string pIncludeInactiveAccount = "";

            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) pSelectedCompany = __valCollect["pCompanies"].ToString();
            if (__valCollect["pCages"] is string) pCages = __valCollect["pCages"].ToString();
            if (__valCollect["pShowSubLevel"] is string) pShowSubLevel = __valCollect["pShowSubLevel"].ToString();
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pType"] is string) pType = __valCollect["pType"].ToString();
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pRollSource"] is string) pRollSource = __valCollect["pRollSource"].ToString();
            if (__valCollect["pShowUsrId"] is string) pShowUsrId = __valCollect["pShowUsrId"].ToString() == "Y" ? true : false;
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();

            DateTime startTime = __localDateTimeNow;

            //*wcf start
            ReportInfo _info = new ReportInfo();
            List<GetRptMarkerListTranResult> _allLst = _info.GetMakrerListTran2(pAgentCodeIn, pSelectedCompany, pCages, pFDate, pTDate, pRefNo, pShowSubLevel, pLineGrp, pType, pRollSource, pLangCode, pIncludeInactiveAccount);

            langDict = new Dictionary<string, string>();
            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rMarkerLstTran");
            AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeRMARKERLSTTRANRPT_Report, "rMarkerLstTran"));   //借貸還款列表
            AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea, "rMarkerLstTran"));                  //地區
            AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.wCurrCode, "rMarkerLstTran"));                //貨幣
            AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation, "rMarkerLstTran")); //列印地點
            AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate, "rMarkerLstTran"));                              //日期
            AddLangDict("txtHallName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtHallName", Lang.global_txtCageCName, "rMarkerLstTran"));        //廳名
            AddLangDict("txtAccount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccount", Lang.mAgent, "rMarkerLstTran"));                      //戶口
            AddLangDict("txtAccName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccName", Lang.txtAgentCName, "rMarkerLstTran"));                //戶口名稱
            AddLangDict("txtBorrower", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBorrower", Lang.wRptBorrower, "rMarkerLstTran"));                //貸款人
            AddLangDict("txtRealCustName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRealCustName", Lang.txtHasRealCustName, "rMarkerLstTran")); //有實名登記客人名稱
            AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.wVoucherNo, "rMarkerLstTran"));                //單編號
            AddLangDict("txtCurDateTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurDateTime", Lang.txtBorrowerDate, "rMarkerLstTran"));                //貸款日期
            AddLangDict("txtAmount", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAmount", Lang.txtBorrowerAmt, "rMarkerLstTran"));                //貸款金額
            AddLangDict("txtTotSetAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotSetAmt", Lang.txtTotSetAmt, "rMarkerLstTran"));                //還款金額
            AddLangDict("txtGrpBalAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrpBalAmt", Lang.txtChipTranCompanyTotalAmount, "rMarkerLstTran"));                //集團結存
            AddLangDict("txtUplvlAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUplvlAgent", Lang.txtAgentCName, "rMarkerLstTran"));                //擔保戶口
            AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", Lang.wTranType, "rMarkerLstTran"));                //類型
            AddLangDict("txtIOUSource", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUSource", Lang.wRollSource, "rMarkerLstTran"));        //借貸來源
            AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.wRemark, "rMarkerLstTran"));                //備註
            AddLangDict("txtAddTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAddTime", Lang.txtAddTime, "rMarkerLstTran"));                //新增時間
            AddLangDict("txtUpdBy", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtUpdBy", Lang.wUpdBy, "rMarkerLstTran"));                //經手人
            AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord, "rMarkerLstTran"));             //沒有記錄
            AddLangDict("txtGrandTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtGrandTotal", Lang.txtTotal, "rMarkerLstTran"));               //總計            
            AddLangDict("txt10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txt10K", Lang.global_txt10k, "rMarkerLstTran"));                        //萬
            AddLangDict("txtIOUSource", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtIOUSource", Lang.wRollSource, "rMarkerLstTran"));
            AddLangDict("txtSelectAll", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtSelectAll", Lang.global_txtSelectAll, "rMarkerLstTran"));

            foreach (RollSourceModel iou in RollSource.Options_RollSource_All)
                AddLangDict(iou.Key, _info.GetRptTranslatedCode(_langLst, pLangCode, iou.Key, iou.Title, "rMarkerLstTran"));

            Dictionary<string, List<GetRptMarkerListTranResult>> _dict = new Dictionary<string, List<GetRptMarkerListTranResult>>();
            string _curCode = "";
            foreach (GetRptMarkerListTranResult _rec in _allLst) {
                if (!__isMacauTime && _rec.wCurDateTime != null) {
                    _rec.wCurDateTime = ((DateTime)_rec.wCurDateTime).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)_rec.wCurDateTime).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wCurDateTime)) ? 1 : 0);
                }
                if (!__isMacauTime && _rec.wLastSettleDate != null) {
                    _rec.wLastSettleDate = ((DateTime)_rec.wLastSettleDate).AddHours(-8).AddHours(__timeZoneDiff);
                    ((DateTime)_rec.wLastSettleDate).AddHours((TimeZoneInfo.FindSystemTimeZoneById(__timeZoneId).IsDaylightSavingTime((DateTime)_rec.wLastSettleDate)) ? 1 : 0);
                }
                _curCode = string.IsNullOrWhiteSpace(_rec.wCurrCode) ? "" : _rec.wCurrCode;
                if (_dict.ContainsKey(_curCode)) {
                    _dict[_curCode].Add(_rec);
                } else {
                    _dict.Add(_curCode, new List<GetRptMarkerListTranResult>() { _rec });
                }
            }

            if (pLangCode == "en-GB") {
                if (pLocation == "")   // Select All
                    pLocationName = langDict["txtSelectAll"];
                else {
                    pLocationName = _info.GetRptLookUpList(pLineGrp, "COUNTRY", pLocation, "Y").FirstOrDefault().wDescr ?? pLocationName;
                }
            }

            string _templatePath = __currDirectory + "ExcelTemplate\\AtRptMarkerLstTranTemp.xlsx";

            try {
                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                //借貸還款列表

                _tempWS.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _tempWS.Cells["D2"].Value = langDict["txtCurrCode"] + ":";
                _tempWS.Cells["A3"].Value = langDict["txtDate"] + ":";
                _tempWS.Cells["N2"].Value = langDict["txtPrintLocation"] + ":";

                _tempWS.Cells["A1"].Value = (pLangCode == "en-GB" ? __compGroupEName : __compGroupName) + " " + langDict["txtTitle"];

                //_tempWS.Cells["E2"].Value = __wcf.GetCurrCode(pLocation);
                _tempWS.Cells["B2"].Value = pLocationName;
                _tempWS.Cells["B3"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["O2"].Value = pLangCode == "en-GB" ? __compMainEName : __compMainName;
                char[] _ALChars = "HIJ".ToCharArray();

                int _startRow = 5;
                string _headerRowStr = (_startRow - 1).ToString();
                _tempWS.Cells["A" + _headerRowStr].Value = langDict["txtHallName"];
                _tempWS.Cells["B" + _headerRowStr].Value = langDict["txtAccount"];
                _tempWS.Cells["C" + _headerRowStr].Value = langDict["txtAccName"];
                _tempWS.Cells["D" + _headerRowStr].Value = langDict["txtBorrower"];
                _tempWS.Cells["E" + _headerRowStr].Value = langDict["txtRealCustName"];
                _tempWS.Cells["F" + _headerRowStr].Value = langDict["txtRefNo"];
                _tempWS.Cells["G" + _headerRowStr].Value = langDict["txtCurDateTime"];
                _tempWS.Cells["H" + _headerRowStr].Value = langDict["txtAmount"];
                _tempWS.Cells["I" + _headerRowStr].Value = langDict["txtTotSetAmt"];
                _tempWS.Cells["J" + _headerRowStr].Value = langDict["txtGrpBalAmt"];
                _tempWS.Cells["K" + _headerRowStr].Value = langDict["txtUplvlAgent"];
                _tempWS.Cells["L" + _headerRowStr].Value = langDict["txtType"];
                _tempWS.Cells["M" + _headerRowStr].Value = langDict["txtIOUSource"];
                _tempWS.Cells["N" + _headerRowStr].Value = langDict["txtRemark"];
                _tempWS.Cells["O" + _headerRowStr].Value = langDict["txtAddTime"];
                _tempWS.Cells["P" + _headerRowStr].Value = langDict["txtUpdBy"];

                foreach (KeyValuePair<string, List<GetRptMarkerListTranResult>> _itemLst in _dict) {
                    ExcelWorksheet _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_itemLst.Key) ? "NIL" : _itemLst.Key, _tempWS);
                    int startRow = _startRow;

                    _ws.Cells["E2"].Value = _itemLst.Key;

                    string _rowId = startRow.ToString();

                    List<GetRptMarkerListTranResult> _lst = _itemLst.Value;
                    foreach (var item in _lst) {
                        _rowId = startRow.ToString();
                        //_ws.Cells["A" + _rowId].Value = item.wCName;
                        _ws.Cells["A" + _rowId].Value = item.wCageCName;
                        _ws.Cells["B" + _rowId].Value = item.wAgentCode_Display;
                        _ws.Cells["C" + _rowId].Value = item.wAgentCName;
                        _ws.Cells["D" + _rowId].Value = item.wBorrower;
                        _ws.Cells["E" + _rowId].Value = item.wRealCustName;
                        _ws.Cells["F" + _rowId].Value = item.wRefNo;
                        _ws.Cells["G" + _rowId].Value = item.wCurDateTime.Value.ToString(ConstantString.STR_DATEMINUTE);
                        _ws.Cells["H" + _rowId].Value = pLangCode != "ENG" ? (((item.wAmount ?? 0) / 10000).ToString("#,##0;-#,##0") + langDict["txt10K"]) : (item.wAmount ?? 0).ToString("#,##0;-#,##0");
                        _ws.Cells["I" + _rowId].Style.Font.Color = Color.Red;
                        _ws.Cells["I" + _rowId].Value = pLangCode != "ENG" ? (((item.wTotSetAmt ?? 0) / 10000).ToString("#,##0;-#,##0") + langDict["txt10K"]) : (item.wTotSetAmt ?? 0).ToString("#,##0;-#,##0");
                        _ws.Cells["J" + _rowId].Value = pLangCode != "ENG" ? (((item.wOutstanding ?? 0) / 10000).ToString("#,##0;-#,##0") + langDict["txt10K"]) : (item.wOutstanding ?? 0).ToString("#,##0;-#,##0");
                        _ws.Cells["K" + _rowId].Value = item.wParentAgent;
                        _ws.Cells["L" + _rowId].Value = item.wTranTypeDesc;
                        _ws.Cells["M" + _rowId].Value = (!string.IsNullOrEmpty(item.wRollSource)) ? ((langDict.ContainsKey(item.wRollSource)) ? langDict[item.wRollSource] : item.wRollSource) : string.Empty;
                        _ws.Cells["N" + _rowId].Value = item.wRemark;
                        _ws.Cells["O" + _rowId].Value = item.wLastSettleDate.HasValue ? item.wLastSettleDate.Value.ToString(ConstantString.STR_DATEMINUTE) : "";
                        //_ws.Cells["O" + _rowId].Value = item.wGuarantor;
                        _ws.Cells["P" + _rowId].Value = pShowUsrId ? item.wUsrId : item.wGuarantor;


                        _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 16, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                        for (int i = 0; i < 16; i++) {
                            ExcelCell _cell = _ws.Cells[startRow - 1, i];
                            _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                        }
                        startRow++;
                    }
                    _rowId = startRow.ToString();
                    var Total = (from p in _lst
                                 group p by 1 into x
                                 select new {
                                     wAmount = x.Sum(p => p.wAmount),
                                     wTotSetAmt = x.Sum(p => p.wTotSetAmt),
                                     wOutstanding = x.Sum(p => p.wOutstanding)
                                 }).FirstOrDefault();

                    _ws.Cells.GetSubrangeRelative(startRow - 1, 0, 16, 1).SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                    for (int i = 0; i < 16; i++) {
                        ExcelCell _cell = _ws.Cells[startRow - 1, i];
                        _cell.Style.FillPattern.SetSolid(Color.LightGray);
                        _cell.SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Thin);
                    }

                    //_ws.Cells["G" + _rowId].Style.NumberFormat = "#,##0;-#,##0";
                    //_ws.Cells["H" + _rowId].Style.NumberFormat = "#,##0;-#,##0";
                    //_ws.Cells["I" + _rowId].Style.NumberFormat = "#,##0;-#,##0";
                    _ws.Cells["G" + _rowId].Value = langDict["txtGrandTotal"];
                    _ws.Cells["H" + _rowId].Value = pLangCode != "ENG" ? (((Total.wAmount ?? 0) / 10000).ToString("#,##0;-#,##0") + langDict["txt10K"]) : (Total.wAmount ?? 0).ToString("#,##0;-#,##0");
                    _ws.Cells["I" + _rowId].Value = pLangCode != "ENG" ? (((Total.wAmount ?? 0) / 10000).ToString("#,##0;-#,##0") + langDict["txt10K"]) : (Total.wTotSetAmt ?? 0).ToString("#,##0;-#,##0");

                    //_ws.Cells["I" + _rowId].Value = Total.wOutstanding / 10000 + Lang.global_txtTenk;
                }

                if (_allLst.Count == 0) {
                    _tempWS.Cells["A" + _startRow.ToString()].Value = langDict["txtNoRecord"];
                } else {
                    __excel.Worksheets[0].Delete();
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
