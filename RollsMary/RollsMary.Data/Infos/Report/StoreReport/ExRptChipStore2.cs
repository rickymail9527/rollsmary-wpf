using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report.Store {

    /// <summary>
    ///  19.存碼現況總數列表 (rpt link)
    ///  Export19ChipStore2
    /// </summary>
    public class ExRptChipStore2 : BaseExcelReport, IExcelReport {

        public ExRptChipStore2(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string _pIsInternal = "N";// 已經無用
            string _pSubAgentChecked = "N";
            string _pHaveInterestAcctOnly = "N";
            string _pDayIssueInterest = "";
            string pLocation = "";
            string pLocationName = "";
            int pCustomerRid = 0;
            string pShowPJHold = "N";
            string pShowStoreHoldM = "N";
            pType = "SUM";
            if (__valCollect["pIsInternal"] is string) _pIsInternal = __valCollect["pIsInternal"].ToString();
            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            if (__valCollect["pSearchType"] is string) pSearchType = __valCollect["pSearchType"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();
            if (__valCollect["pDayIssueInterest"] is string) _pDayIssueInterest = __valCollect["pDayIssueInterest"].ToString();
            if (__valCollect["pSubAgentChecked"] is string) _pSubAgentChecked = __valCollect["pSubAgentChecked"].ToString();
            if (__valCollect["pHaveInterestAcctOnly"] is string) _pHaveInterestAcctOnly = __valCollect["pHaveInterestAcctOnly"].ToString();
            if (__valCollect["pCustomerRid"] is string) int.TryParse(__valCollect["pCustomerRid"].ToString(), out pCustomerRid);
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pIsShowComp_F"] is string) pIsShowComp_F = __valCollect["pIsShowComp_F"].ToString();
            if (__valCollect["pIncludeInactiveAccount"] is string) pIncludeInactiveAccount = __valCollect["pIncludeInactiveAccount"].ToString();
            pIsShowComp_F = pIsShowComp_F == "Y" ? "N" : "Y";
            if (__valCollect["pShowPJHold"] is string) pShowPJHold = __valCollect["pShowPJHold"].ToString();
            if (__valCollect["pShowStoreHoldM"] is string) pShowStoreHoldM = __valCollect["pShowStoreHoldM"].ToString();

            string _templatePath = string.Empty;
            string headerColumn = "D";
            /*if (pSearchType == "M") {
                _templatePath = __currDirectory + "ExcelTemplate\\RptChipStore2_M.xlsx";
                headerColumn = "I";
            }*/
            switch (pSearchType) {
                case "M":
                    headerColumn = "I";
                    _templatePath = __currDirectory + "\\ExcelTemplate\\RptChipStore2_M.xlsx";
                    break;

                case "TB":
                    headerColumn = "E";
                    _templatePath = __currDirectory + "\\ExcelTemplate\\RptChipStore2_TB.xlsx";
                    break;

                default:
                    headerColumn = "D";
                    _templatePath = __currDirectory + "\\ExcelTemplate\\RptChipStore2.xlsx";
                    break;
            }
            var _info = new ReportInfo();
            try {
                string _langType = "rChipStore2";
                List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, _langType);
                langDict = new Dictionary<string, string>();
                AddLangDict("txtTitle", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTitle", Lang.typeCHIPSTORE2RPT_Report, _langType));                      // 存碼現況總數表
                AddLangDict("txtLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLocation", Lang.txtArea));                                           // 地區
                AddLangDict("txtCurrCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCurrCode", Lang.global_txtCurrency));                                // 貨幣
                AddLangDict("txtPrintLocation", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintLocation", Lang.txtRptPrintLocation));                     // 列印地點
                AddLangDict("txtDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDate", Lang.wDate));                                                      // 日期
                AddLangDict("txtPrintDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintDate", Lang.txtPrintDate));                                    // 列印日期
                AddLangDict("txtCompany", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompany", Lang.txtCompany));                                          // 公司
                AddLangDict("txtType", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtType", Lang.wTranType));                                                   // 類型
                AddLangDict("txtAccWithInterest", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAccWithInterest", Lang.txtHaveInterestAcctOnly, _langType));  // 只顯示收息戶口
                AddLangDict("txtAgentCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentCode", Lang.global_txtAgentCode));                                    // 代理號碼
                AddLangDict("txtAgentName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgentName", Lang.txtAgentName));                                    // 代理名稱
                AddLangDict("txtCompanyName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCompanyName", Lang.txtCompName));                                   // 公司名稱
                AddLangDict("txtTotalDeposite10k", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTotalDeposite10k", Lang.txtTotalDeposite10k));               // 總存碼(萬)
                AddLangDict("txtChipTotal", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtChipTotal", Lang.txtChipTotal));                                    // 存碼總和
                AddLangDict("GrpChip", _info.GetRptTranslatedCode(_langLst, pLangCode, "GrpChip", Lang.txtGrpChip));                                                   // 存單
                AddLangDict("GrpChipB", _info.GetRptTranslatedCode(_langLst, pLangCode, "GrpChipB", Lang.type_CS));                                                // 存卡
                AddLangDict("CapitalTranMDtl", _info.GetRptTranslatedCode(_langLst, pLangCode, "CapitalTranMDtl", Lang.typeCAPITALDTL_Core));                          // 月息存單
                AddLangDict("CapitalTranTypeY", _info.GetRptTranslatedCode(_langLst, pLangCode, "CapitalTranTypeY", Lang.txtCapitalTranTypeY));                        // 食貨存卡
                AddLangDict("CapitalTranTypeS", _info.GetRptTranslatedCode(_langLst, pLangCode, "CapitalTranTypeS", Lang.txtHSCard));                        // 股本存卡
                AddLangDict("txtCHSCard", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCHSCard", Lang.txtCHSCard));
                AddLangDict("CapitalTranTypeH", _info.GetRptTranslatedCode(_langLst, pLangCode, "CapitalTranTypeH", Lang.txtFDeSlip));                        // 凍結存款單
                AddLangDict("CapitalTranTypeO", _info.GetRptTranslatedCode(_langLst, pLangCode, "CapitalTranTypeO", Lang.txtCapitalTranO));                        // 營運卡
                AddLangDict("CustChipTranTypeTB", _info.GetRptTranslatedCode(_langLst, pLangCode, "CustChipTranTypeTB", Lang.txtCustChipTranTypeTB));                  // 電投客人存卡
                AddLangDict("CapitalTranTypeF", _info.GetRptTranslatedCode(_langLst, pLangCode, "CapitalTranTypeF", Lang.txtFMSCard));                        // 凍M存卡
                AddLangDict("CapitalTranTypeG", _info.GetRptTranslatedCode(_langLst, pLangCode, "CapitalTranTypeG", Lang.txtGMCard));                    // 團M存卡
                AddLangDict("txtTo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtTo", Lang.txtTo));                                                         // 至
                AddLangDict("txtLatest", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtLatest", Lang.txtLatest));                                             // 最新
                AddLangDict("txtBefore", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtBefore", Lang.txtBefore));                                             // 之前
                AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));                                       // 沒有記錄
                AddLangDict("txtCustomerCode", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCustomerCode", Lang.txtCustomerCode));                           // 客人號碼
                AddLangDict("txtCustName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCustName", Lang.wCustName));                                         // 客人名稱
                AddLangDict("txtDepositeDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtDepositeDate", Lang.txtDepositeDate));                           // 存款日期
                AddLangDict("txtRefNo", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRefNo", Lang.txtRefNo, _langType));                                     // 存單編號
                AddLangDict("txtMonthlyTranDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtMonthlyTranDate", Lang.txtMonthlyTranDate, _langType));       // 每月過數日期
                AddLangDict("txtInterestRate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtInterestRate", Lang.wInterestRate));                             // 利率
                AddLangDict("txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtRemark", Lang.wRemark));                                             // 備註
                AddLangDict("txt10K", _info.GetRptTranslatedCode(_langLst, pLangCode, "txt10K", Lang.global_txtTenk));            // 10K
                //string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo);

                //if (pCompNo == 0)
                //    pCompaniesStr = Lang.typeCompAll;
                //else if (_companiesStr != null)
                //    pCompaniesStr = _companiesStr;

                List<GetLookUpLangResult> _lookupLangList = _info.GetLookUpLang("", "", pLangCode).Where(q => q.wType == "TT_COMPANY" ||
                                                                                                                q.wType == "TT_CAGE" ||
                                                                                                                q.wType == "TT_LOCATION" ||
                                                                                                                q.wType == "TT_LINEGRP" ||
                                                                                                                q.wType == "TT_COMPANY_GRP" ||
                                                                                                                q.wType == "TT_TRAN_TYPE" ||
                                                                                                                q.wType == "TT_ROLLSOURCE" ||
                                                                                                                q.wType == "GLOBAL").ToList();


                var _rt = new RequestModels.Report.GetCageNameList_ByCageNoListRt();
                _rt.pCageCodeIn = pCageCodeIn;
                _rt.pLang = pLangCode;

                pCompaniesStr = _info.GetCageNameList_ByCageNoList(_rt).FirstOrDefault().CageName;

                //string _mainCompanyStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, __compMainNo);
                string _mainCompanyStr = _info.GetRptFnCompaniesStrByCompNoByLang(String.Empty, String.Empty, __compMainNo, pLangCode);

                List<GetRptChipTranSumResult> _lstMain = _info.GetRptChipTranSum(pCompNo, pCageCodeIn, pAgentCodeIn, pFDate, pSearchType, pLineGrp, _pDayIssueInterest, _pIsInternal,
                    _pSubAgentChecked, _pHaveInterestAcctOnly, pCustomerRid, pLocation, pLocationGrp, Convert.ToChar(pIsShowComp_F), pIncludeInactiveAccount, pShowPJHold, pShowStoreHoldM).ToList();

                //OP#1190 如果選擇集團，會將越南會安與會安中央資料做Group
                if ((pCompNo == 0) && (pCageCodeIn == "")) {

                    foreach (var item in _lstMain) {
                        item.wCompName = "集團";
                        item.wCageCName = "集團";
                    }

                    _lstMain = _lstMain.GroupBy(x => new { x.wAgentCodeIn, x.wCurrCode, x.wCageCName, x.wCompName })
                                        .Select(group => new GetRptChipTranSumResult {
                                            wAgentCodeIn = group.Key.wAgentCodeIn,
                                            wType = group.First().wType,
                                            wTranAmt = group.Sum(x => x.wTranAmt),
                                            wAgentCode = group.First().wAgentCode,
                                            wAgentCode_Display = group.First().wAgentCode_Display,
                                            wAgentName = group.First().wAgentName,
                                            wCompName = group.Key.wCompName,
                                            wCageCName = group.Key.wCageCName,
                                            wRate = group.First().wRate,
                                            wSaveDate = group.First().wSaveDate,
                                            wDayIssueInterest = group.First().wDayIssueInterest,
                                            wRemark = group.First().wRemark,
                                            wRefNo = group.First().wRefNo,
                                            wIOURefNo = group.First().wIOURefNo,
                                            wIOUAgentCode = group.First().wIOUAgentCode,
                                            wIOUAgentCode_Display = group.First().wIOUAgentCode_Display,
                                            wIOUAgentName = group.First().wIOUAgentName,
                                            wCurrCode = group.Key.wCurrCode,
                                            wTelbCustomerID = group.First().wTelbCustomerID,
                                            wCustCName = group.First().wCustCName
                                        }).ToList();
                };

                foreach (GetRptChipTranSumResult _r in _lstMain) {
                    _r.wType = _r.wType == "I" ? langDict["GrpChip"] :
                            (_r.wType == "B" ? langDict["GrpChipB"] :
                            (_r.wType == "M" ? langDict["CapitalTranMDtl"] :
                            (_r.wType == "Y" ? langDict["CapitalTranTypeY"] :
                            (_r.wType == "S" ? langDict["CapitalTranTypeS"] :
                            (_r.wType == "C" ? langDict["txtCHSCard"] :
                            (_r.wType == "H" ? langDict["CapitalTranTypeH"] :
                            (_r.wType == "O" ? langDict["CapitalTranTypeO"] :
                            (_r.wType == "TB" ? langDict["CustChipTranTypeTB"] :
                            (_r.wType == "G" ? langDict["CapitalTranTypeG"] : langDict["CapitalTranTypeF"])))))))));
                }                

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //存碼現況總數表

                //MuliLang
                _ws.Cells["A2"].Value = langDict["txtLocation"] + ":";
                _ws.Cells["A3"].Value = langDict["txtCompany"] + ":";
                _ws.Cells["A4"].Value = langDict["txtDate"] + ":";
                _ws.Cells["A5"].Value = langDict["txtType"] + ":";
                _ws.Cells["D2"].Value = langDict["txtCurrCode"] + ":";
                _ws.Cells[headerColumn + "2"].Value = langDict["txtCurrCode"] + ":";
                _ws.Cells[headerColumn + "3"].Value = langDict["txtAccWithInterest"] + ":";
                _ws.Cells[headerColumn + "4"].Value = langDict["txtPrintLocation"] + ":";
                _ws.Cells[headerColumn + "5"].Value = langDict["txtPrintDate"] + ":";

                __compGroupName = _lookupLangList.Where(q => q.wType == "TT_COMPANY_GRP").Select(s => s.wTitle).FirstOrDefault() ?? __compGroupName;
                _ws.Cells["A1"].Value = __compGroupName + langDict["txtTitle"];
                switch (pSearchType) {
                    case "TB":
                        _ws.Cells["A6"].Value = langDict["txtCustomerCode"];
                        _ws.Cells["B6"].Value = langDict["txtCustName"];
                        _ws.Cells["C6"].Value = langDict["txtAgentCode"];
                        _ws.Cells["D6"].Value = langDict["txtAgentName"];
                        _ws.Cells["E6"].Value = langDict["txtType"];
                        _ws.Cells["F6"].Value = langDict["txtTotalDeposite10k"];
                        break;

                    default:
                        _ws.Cells["A6"].Value = langDict["txtAgentCode"];
                        _ws.Cells["B6"].Value = langDict["txtAgentName"];
                        _ws.Cells["C6"].Value = langDict["txtCompanyName"];
                        _ws.Cells["D6"].Value = langDict["txtType"];
                        _ws.Cells["E6"].Value = langDict["txtTotalDeposite10k"];

                        if (pSearchType == "M") {
                            _ws.Cells["F6"].Value = langDict["txtDepositeDate"];
                            _ws.Cells["G6"].Value = langDict["txtRefNo"];
                            _ws.Cells["H6"].Value = langDict["txtMonthlyTranDate"];
                            _ws.Cells["I6"].Value = langDict["txtInterestRate"];
                            _ws.Cells["J6"].Value = langDict["txtRemark"];
                        }
                        break;
                }

                if (String.IsNullOrEmpty(pCompaniesStr)) {
                    _ws.Cells.GetSubrange("B2", "E2").Merged = true;
                    // _ws.Cells["B3"].Value = this.GetAllCompanyName();
                    _ws.Cells["B3"].Value = _info.GetAllCompanyName();
                } else
                    _ws.Cells["B3"].Value = pCompaniesStr;
                if (pFDate != null)
                    //_ws.Cells["B4"].Value = pFDate.Value.ToString(ConstantString.STR_DATE); //保持跟舊版一樣，帶中文
                    _ws.Cells["B4"].Value = langDict["txtTo"] + " " + ((pFDate == null) ? langDict["txtLatest"] : pFDate.Value.ToString(ConstantString.STR_DATE)) + " " + langDict["txtBefore"];
                else
                    _ws.Cells["B4"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                //_ws.Cells["B4"].Value = pSearchType == "B" ? "存卡" : "存單";
                _ws.Cells["B5"].Value =
                              pSearchType == "I" ? langDict["GrpChip"] :
                             (pSearchType == "B" ? langDict["GrpChipB"] :
                             (pSearchType == "M" ? langDict["CapitalTranMDtl"] :
                             (pSearchType == "Y" ? langDict["CapitalTranTypeY"] :
                             (pSearchType == "S" ? langDict["CapitalTranTypeS"] :
                             (pSearchType == "C" ? langDict["txtCHSCard"] :
                             (pSearchType == "H" ? langDict["CapitalTranTypeH"] :
                             (pSearchType == "O" ? langDict["CapitalTranTypeO"] :
                             (pSearchType == "TB" ? langDict["CustChipTranTypeTB"] :
                             (pSearchType == "G" ? langDict["CapitalTranTypeG"] : langDict["CapitalTranTypeF"])))))))));
                if (pSearchType == "M") {
                    _ws.Cells["J5"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    //_ws.Cells["J4"].Value = __compMainName;
                    _ws.Cells["J4"].Value = _mainCompanyStr;
                    _ws.Cells["J3"].Value = _pHaveInterestAcctOnly;
                } else {
                    _ws.Cells["E5"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                    //_ws.Cells["E4"].Value = __compMainName;
                    _ws.Cells["E4"].Value = _mainCompanyStr;
                    _ws.Cells["E3"].Value = _pHaveInterestAcctOnly;
                }
                //_ws.Cells["B2"].Value = pLocationName;
                _ws.Cells["B2"].Value = _info.GetLookUpLang("TT_LOCATION", pLocation, pLangCode).FirstOrDefault().wTitle;

                if (_lstMain.Count == 0) {
                    _ws.Cells["A7"].Value = langDict["txtNoRecord"];
                }

                var _Currlst = from q in _lstMain
                               group q.wCurrCode
                               by new { q.wCurrCode };

                int _CurWorksheets = 0;

                //loop for add sheets
                foreach (var _Curr in _Currlst) {
                    _ws = __excel.Worksheets[0];
                    if (_CurWorksheets > 0) {
                        _ws = __excel.Worksheets.AddCopy(string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode, _ws);
                    } else {
                        _ws.Name = string.IsNullOrWhiteSpace(_Curr.Key.wCurrCode) ? "NIL" : _Curr.Key.wCurrCode;
                    }

                    _ws.Cells["E2"].Value = _Curr.Key.wCurrCode;// __wcf.GetCurrCode(pLocation);

                    _CurWorksheets++;
                }

                //reset sheet
                _CurWorksheets = 0;
                foreach (var _Curr in _Currlst) {
                    int startRow = 7;

                    _ws = __excel.Worksheets[_CurWorksheets];

                    List<GetRptChipTranSumResult> _lst = _lstMain.Where(q => q.wCurrCode == _Curr.Key.wCurrCode).ToList();

                    if (_lst.Count() > 0) {
                        string _rowId;
                        if (pSearchType != "M") {
                            char[] _ALChars = "ABCDE".ToCharArray();
                            foreach (var item in _lst) {
                                _rowId = startRow.ToString();
                                _ws.Cells["A" + _rowId].Value = item.wAgentCode_Display;
                                //_ws.Cells["A" + _rowId].Value = item.wAgentCode;
                                _ws.Cells["B" + _rowId].Value = item.wAgentName;
                                //_ws.Cells["C" + _rowId].Value = item.wCompName;
                                _ws.Cells["C" + _rowId].Value = (_lookupLangList.Where(q => q.wType == "TT_CAGE" && q.wCode == item.wCageCodeIn).Select(s => s.wTitle).FirstOrDefault() ?? item.wCageCName);
                                _ws.Cells["D" + _rowId].Value = item.wType;
                                _ws.Cells["E" + _rowId].Value = item.wTranAmt;
                                foreach (var row in _ALChars) {
                                    _rowId = startRow.ToString();
                                    _ws.Cells[row + _rowId].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                    //_ws.Cells[row + _rowId].SetBorders(MultipleBorders.Bottom, Color.Black, LineStyle.Medium);
                                    //_ws.Cells[row + _rowId].SetBorders(MultipleBorders.Left, Color.Black, LineStyle.Medium);
                                    //_ws.Cells[row + _rowId].SetBorders(MultipleBorders.Right, Color.Black, LineStyle.Medium);
                                }
                                startRow++;
                            }

                            for (int i = 0; i < 5; i++) {
                                _ws.Cells[startRow - 1, i].Style.FillPattern.SetSolid(Color.LightGray);
                                _ws.Cells[startRow - 1, i].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            }
                            decimal Total = _lst.Sum(q => q.wTranAmt);
                            _ws.Cells["D" + startRow.ToString()].Value = langDict["txtChipTotal"];
                            _ws.Cells["E" + startRow.ToString()].Value = String.Format("{0:0.####}", Total) + langDict["txt10K"];
                        } else {
                            string _tmpAgentCodeIn = "";
                            string _tmpAgentCode = "";
                            decimal _subTotal = 0;
                            char[] _ALChars = "ABCDEFGHIJ".ToCharArray();
                            foreach (var item in _lst) {
                                if (_tmpAgentCodeIn != "" && _tmpAgentCodeIn != item.wAgentCodeIn) {
                                    _rowId = startRow.ToString();
                                    _ws.Cells["B" + _rowId].Value = _tmpAgentCode;
                                    _ws.Cells["E" + _rowId].Value = _subTotal;
                                    foreach (var row in _ALChars) {
                                        _rowId = startRow.ToString();
                                        _ws.Cells[row + _rowId].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                    }
                                    startRow++;
                                    _subTotal = 0;
                                }
                                DateTime _tmpDate = item.wSaveDate;
                                _tmpAgentCodeIn = item.wAgentCodeIn;
                                _tmpAgentCode = item.wAgentCode;
                                _rowId = startRow.ToString();
                                _ws.Cells["A" + _rowId].Value = item.wAgentCode_Display;
                                //_ws.Cells["A" + _rowId].Value = item.wAgentCode;
                                _ws.Cells["B" + _rowId].Value = item.wAgentName;
                                //_ws.Cells["C" + _rowId].Value = item.wCompName;
                                //_ws.Cells["C" + _rowId].Value = item.wCageCName;
                                _ws.Cells["C" + _rowId].Value = (_lookupLangList.Where(q => q.wType == "TT_CAGE" && q.wCode == item.wCageCodeIn).Select(s => s.wTitle).FirstOrDefault() ?? item.wCageCName);
                                _ws.Cells["D" + _rowId].Value = item.wType;
                                _ws.Cells["E" + _rowId].Value = item.wTranAmt;
                                _ws.Cells["F" + _rowId].Value = _tmpDate.ToString(ConstantString.STR_DATE);
                                _ws.Cells["G" + _rowId].Value = item.wRefNo;
                                _ws.Cells["H" + _rowId].Value = item.wDayIssueInterest;
                                _ws.Cells["I" + _rowId].Value = item.wRate;
                                _ws.Cells["J" + _rowId].Value = item.wRemark;
                                _subTotal = _subTotal + item.wTranAmt;
                                foreach (var row in _ALChars) {
                                    _rowId = startRow.ToString();
                                    _ws.Cells[row + _rowId].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                                }
                                startRow++;
                            }

                            _rowId = startRow.ToString();
                            _ws.Cells["B" + _rowId].Value = _tmpAgentCode;
                            _ws.Cells["E" + _rowId].Value = _subTotal;
                            foreach (var row in _ALChars) {
                                _rowId = startRow.ToString();
                                _ws.Cells[row + _rowId].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            }
                            startRow++;
                            _subTotal = 0;

                            for (int i = 0; i < 10; i++) {
                                _ws.Cells[startRow - 1, i].Style.FillPattern.SetSolid(Color.LightGray);
                                _ws.Cells[startRow - 1, i].SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
                            }
                            decimal Total = _lst.Sum(q => q.wTranAmt);
                            _ws.Cells["D" + startRow.ToString()].Value = langDict["txtChipTotal"];
                            _ws.Cells["E" + startRow.ToString()].Value = String.Format("{0:0.####}", Total) + langDict["txt10K"];
                        }
                    }

                    _CurWorksheets++;
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
