using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.Infos.Report.Rolling {

    /// <summary>
    /// 信貸監控標籤報表 (rpt link)
    /// RCREDITCONTROLLABELRPT
    /// </summary>
    public class ExRptCreditControlLabel : BaseExcelReport, IExcelReport {

        public ExRptCreditControlLabel(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public string DateTimeToStr(DateTime? dt) {
            DateTime _dt = dt ?? new DateTime(1900, 1, 1, 0, 0, 0);
            if (_dt.Equals(new DateTime(1900, 1, 1, 0, 0, 0)))
                return string.Empty;
            return _dt.ToString(ConstantString.STR_DATE);
        }

        public byte[] ExportExcelReport() {
            string pAgentID = "";

            if (__valCollect["pLangCode"] is string) pLangCode = __valCollect["pLangCode"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pLabels"] is string) pLabels = __valCollect["pLabels"].ToString();
            //For display
            if (__valCollect["pAgentID"] is string) pAgentID = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();


            string _template4Path = __currDirectory + "ExcelTemplate\\RptCreditControlLabel.xlsx";
            ReportInfo _info = new ReportInfo();

            langDict = new Dictionary<string, string>();
            List<GetRptLangResult> _langLst = _info.GetRptLang(pLangCode, "rCreditControlLabel");


            AddLangDict("STOPM", _info.GetRptTranslatedCode(_langLst, pLangCode, "STOPM", Lang.txtCreditTypeStopM, "rCreditControlLabel"));                                       //停M
            AddLangDict("REOWEM", _info.GetRptTranslatedCode(_langLst, pLangCode, "REOWEM", Lang.wStopMRecover, "rCreditControlLabel"));                                          //復M
            AddLangDict("30RETURNROLLING", _info.GetRptTranslatedCode(_langLst, pLangCode, "30RETURNROLLING", Lang.txt30ReturnRolling, "rCreditControlLabel"));                   //欠M+有轉碼且30天有回數
            AddLangDict("30NORETURNROLLING", _info.GetRptTranslatedCode(_langLst, pLangCode, "30NORETURNROLLING", Lang.txt30NoReturnRolling, "rCreditControlLabel"));             //欠M+有轉碼且30天無回數
            AddLangDict("30NORETURNNOROLLING", _info.GetRptTranslatedCode(_langLst, pLangCode, "30NORETURNNOROLLING", Lang.txt30NoReturnNoRolling, "rCreditControlLabel"));       //欠M+無轉碼且30天無回數
            AddLangDict("30RETURNNOROLLING", _info.GetRptTranslatedCode(_langLst, pLangCode, "30RETURNNOROLLING", Lang.txt30ReturnNoRolling, "rCreditControlLabel"));             //欠M+無轉碼且30天有回數
            AddLangDict("REDUCEM", _info.GetRptTranslatedCode(_langLst, pLangCode, "REDUCEM", Lang.txtReduceM, "rCreditControlLabel"));                                           //減M
            AddLangDict("BADDEBT", _info.GetRptTranslatedCode(_langLst, pLangCode, "BADDEBT", Lang.txtBadDebt, "rCreditControlLabel"));                                           //壞帳
            AddLangDict("NEWCREDITEXPIRED", _info.GetRptTranslatedCode(_langLst, pLangCode, "NEWCREDITEXPIRED", Lang.txtNewCreditExpired, "rCreditControlLabel"));                //新批額過期
            AddLangDict("60NORETURN", _info.GetRptTranslatedCode(_langLst, pLangCode, "60NORETURN", Lang.txt60NoReturn, "rCreditControlLabel"));                                  //欠M60天無回數
            AddLangDict("IOU_OVER100DAYS", _info.GetRptTranslatedCode(_langLst, pLangCode, "IOU_OVER100DAYS", Lang.txt100NoReturn, "rCreditControlLabel"));                       //欠M100天或以上

            AddLangDict("HOLDGIFT", _info.GetRptTranslatedCode(_langLst, pLangCode, "HOLDGIFT", Lang.txtHoldGift, "rCreditControlLabel"));                                        //凍結禮遇
            AddLangDict("HOLDSERVICE", _info.GetRptTranslatedCode(_langLst, pLangCode, "HOLDSERVICE", Lang.txtHoldService, "rCreditControlLabel"));                               //凍結服務

            AddLangDict("txtAgent", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtAgent", Lang.global_txtAgent, "rCreditControlLabel"));                                  //戶口          
            AddLangDict("txtName", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtName", Lang.global_txtName, "rCreditControlLabel"));                                     //姓名
            AddLangDict("wCreditLimt", _info.GetRptTranslatedCode(_langLst, pLangCode, "wCreditLimt", Lang.wCreditLimt, "rCreditControlLabel"));                                //額度
            AddLangDict("wExpiredIOU", _info.GetRptTranslatedCode(_langLst, pLangCode, "wExpiredIOU", Lang.wExpiredIOU, "rCreditControlLabel"));                                //過面
            AddLangDict("wExpiredOperate", _info.GetRptTranslatedCode(_langLst, pLangCode, "wExpiredOperate", Lang.wExpiredOperate, "rCreditControlLabel"));                    //過營
            AddLangDict("wExpiredForeign", _info.GetRptTranslatedCode(_langLst, pLangCode, "wExpiredForeign", Lang.wExpiredForeign, "rCreditControlLabel"));                    //過海
            AddLangDict("txtFreezeAmt", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFreezeAmt", Lang.txtFreezeAmt, "rCreditControlLabel"));                             //凍結數
            AddLangDict("txtNetAmtNotFreeze", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNetAmtNotFreeze", Lang.txtNetAmtNotFreeze, "rCreditControlLabel"));           //總欠(扣除凍結數)
            AddLangDict("wLstOverDueDay", _info.GetRptTranslatedCode(_langLst, pLangCode, "wLstOverDueDay", Lang.wLstOverDueDay, "rCreditControlLabel"));                       //最長天期
            AddLangDict("wSolution", _info.GetRptTranslatedCode(_langLst, pLangCode, "wSolution", Lang.wSolution, "rCreditControlLabel"));                                      //方案
            AddLangDict("txtFollowDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtFollowDate", Lang.txtFollowDate, "rCreditControlLabel"));                          //跟進日期
            AddLangDict("wResponse", _info.GetRptTranslatedCode(_langLst, pLangCode, "wResponse", Lang.wResponse, "rCreditControlLabel"));                                      //回應
            AddLangDict("global_txtRemark", _info.GetRptTranslatedCode(_langLst, pLangCode, "global_txtRemark", Lang.global_txtRemark, "rCreditControlLabel"));                 //備註
            AddLangDict("wStopMRecoverCount", _info.GetRptTranslatedCode(_langLst, pLangCode, "wStopMRecoverCount", Lang.wStopMRecoverCount, "rCreditControlLabel"));           //復M次數
            AddLangDict("wRollingLast3Mths", _info.GetRptTranslatedCode(_langLst, pLangCode, "wRollingLast3Mths", Lang.wRollingLast3Mths, "rCreditControlLabel"));              //3個月內Rolling(月份-R)
            AddLangDict("txtCashVsCredit", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtCashVsCredit", Lang.txtCashVsCredit, "rCreditControlLabel"));                    //現金%/批額%
            AddLangDict("txtOldCredit", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtOldCredit", Lang.txtOldCredit, "rCreditControlLabel"));                             //原額度
            AddLangDict("txtNewCredit", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNewCredit", Lang.txtNewCredit, "rCreditControlLabel"));                             //現額度
            AddLangDict("wCreditDate", _info.GetRptTranslatedCode(_langLst, pLangCode, "wCreditDate", Lang.wCreditDate, "rCreditControlLabel"));                                //批額日期

            AddLangDict("txtNoRecord", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtNoRecord", Lang.txtMsgNoRecord));                                                    // 沒有記錄
            AddLangDict("txtPrintTime", _info.GetRptTranslatedCode(_langLst, pLangCode, "txtPrintTime", Lang.txtPrintTime));                                                    // 列印時間
            AddLangDict("wLabel", _info.GetRptTranslatedCode(_langLst, pLangCode, "wLabel", Lang.wLabel));                                                                      // 標籤



            try {

                int _tenkBase = 10000;

                List<GetRptCreditControlLabelResult> _allLst = _info.GetRptCreditControlLabel(pAgentCodeIn, pLabels, pLineGrp).ToList();
                Dictionary<string, List<GetRptCreditControlLabelResult>> _dict = new Dictionary<string, List<GetRptCreditControlLabelResult>>();

                __excel.LoadXlsx(_template4Path, XlsxOptions.None);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];
                List<string> _labelList = pLabels.Split(',').ToList();

                string _pLabelsLang = pLabels;

                if (!string.IsNullOrEmpty(_pLabelsLang)) {
                    foreach (var item in pLabels.Split(',')) {
                        _pLabelsLang = _pLabelsLang.Replace(item, langDict[item]);
                    }
                } else {
                    _tempWS.Cells["A4"].Value = langDict["txtNoRecord"];
                }

                _tempWS.Cells["A2"].Value = langDict["txtAgent"] + " : ";
                _tempWS.Cells["A3"].Value = langDict["txtPrintTime"] + " : ";
                _tempWS.Cells["D3"].Value = langDict["wLabel"] + " : ";

                _tempWS.Cells["B2"].Value = (pAgentID == "") ? Lang.global_txtAll : (pAgentID + "(" + pAgentCName + ")");
                _tempWS.Cells["B3"].Value += __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["E3"].Value += _pLabelsLang;

                int _tempCurrentRow = 4;

                #region STOPM

                if (_labelList.Contains("STOPM")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["STOPM"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["L" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["M" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _stopMList = _allLst.Where(x => x.wType.Equals("STOPM")).ToList();

                    if (_stopMList.Count() > 0) {
                        for (int i = 0; i < _stopMList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _stopMList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _stopMList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _stopMList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _stopMList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _stopMList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _stopMList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _stopMList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _stopMList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _stopMList[i].wDayPassed;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _stopMList[i].wSolution;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = DateTimeToStr(_stopMList[i].wFollowDateTime);
                            _tempWS.Cells["M" + _tempCurrentRow].Value = _stopMList[i].wResponse;
                            _tempWS.Cells["N" + _tempCurrentRow].Value = _stopMList[i].wRemark;


                            _tempWS.Cells["D" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region REOWEM

                if (_labelList.Contains("REOWEM")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["REOWEM"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wStopMRecoverCount"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["L" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["M" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["O" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _reoweMList = _allLst.Where(x => x.wType.Equals("REOWEM")).ToList();

                    if (_reoweMList.Count() > 0) {
                        for (int i = 0; i < _reoweMList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _reoweMList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _reoweMList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _reoweMList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _reoweMList[i].wStopMRecoverCount;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _reoweMList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _reoweMList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _reoweMList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _reoweMList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _reoweMList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _reoweMList[i].wDayPassed;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = _reoweMList[i].wSolution;
                            _tempWS.Cells["M" + _tempCurrentRow].Value = DateTimeToStr(_reoweMList[i].wFollowDateTime);
                            _tempWS.Cells["N" + _tempCurrentRow].Value = _reoweMList[i].wResponse;
                            _tempWS.Cells["O" + _tempCurrentRow].Value = _reoweMList[i].wRemark;

                            _tempWS.Cells["D" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["J" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region 30RETURNROLLING

                if (_labelList.Contains("30RETURNROLLING")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["30RETURNROLLING"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.AddMonths(-2).Month);
                    _tempWS.Cells["L" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.AddMonths(-1).Month);
                    _tempWS.Cells["M" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.Month);
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["txtCashVsCredit"];
                    _tempWS.Cells["O" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["P" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["Q" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["R" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _30ReturnRollingList = _allLst.Where(x => x.wType.Equals("30RETURNROLLING")).ToList();

                    if (_30ReturnRollingList.Count() > 0) {
                        for (int i = 0; i < _30ReturnRollingList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _30ReturnRollingList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _30ReturnRollingList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _30ReturnRollingList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _30ReturnRollingList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _30ReturnRollingList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _30ReturnRollingList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _30ReturnRollingList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _30ReturnRollingList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _30ReturnRollingList[i].wDayPassed;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _30ReturnRollingList[i].wRolling2MthB4HKD / _tenkBase;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = _30ReturnRollingList[i].wRolling1MthB4HKD / _tenkBase;
                            _tempWS.Cells["M" + _tempCurrentRow].Value = _30ReturnRollingList[i].wRollingThisMthHKD / _tenkBase;
                            _tempWS.Cells["N" + _tempCurrentRow].Value = string.Concat(_30ReturnRollingList[i].wCashPercentage, "%/ ", _30ReturnRollingList[i].wCreditPercentage, "%");
                            _tempWS.Cells["O" + _tempCurrentRow].Value = _30ReturnRollingList[i].wSolution;
                            _tempWS.Cells["P" + _tempCurrentRow].Value = DateTimeToStr(_30ReturnRollingList[i].wFollowDateTime);
                            _tempWS.Cells["Q" + _tempCurrentRow].Value = _30ReturnRollingList[i].wResponse;
                            _tempWS.Cells["R" + _tempCurrentRow].Value = _30ReturnRollingList[i].wRemark;

                            _tempWS.Cells["D" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["K" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["L" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["M" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region 30NORETURNROLLING

                if (_labelList.Contains("30NORETURNROLLING")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["30NORETURNROLLING"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.AddMonths(-2).Month);
                    _tempWS.Cells["L" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.AddMonths(-1).Month);
                    _tempWS.Cells["M" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.Month);
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["txtCashVsCredit"];
                    _tempWS.Cells["O" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["P" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["Q" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["R" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _30NoReturnRollingList = _allLst.Where(x => x.wType.Equals("30NORETURNROLLING")).ToList();

                    if (_30NoReturnRollingList.Count() > 0) {
                        for (int i = 0; i < _30NoReturnRollingList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wDayPassed;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wRolling2MthB4HKD / _tenkBase;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wRolling1MthB4HKD / _tenkBase;
                            _tempWS.Cells["M" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wRollingThisMthHKD / _tenkBase;
                            _tempWS.Cells["N" + _tempCurrentRow].Value = string.Concat(_30NoReturnRollingList[i].wCashPercentage, "%/ ", _30NoReturnRollingList[i].wCreditPercentage, "%");
                            _tempWS.Cells["O" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wSolution;
                            _tempWS.Cells["P" + _tempCurrentRow].Value = DateTimeToStr(_30NoReturnRollingList[i].wFollowDateTime);
                            _tempWS.Cells["Q" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wResponse;
                            _tempWS.Cells["R" + _tempCurrentRow].Value = _30NoReturnRollingList[i].wRemark;

                            _tempWS.Cells["D" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["K" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["L" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["M" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region 30NORETURNNOROLLING

                if (_labelList.Contains("30NORETURNNOROLLING")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["30NORETURNNOROLLING"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.AddMonths(-2).Month);
                    _tempWS.Cells["L" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.AddMonths(-1).Month);
                    _tempWS.Cells["M" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.Month);
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["txtCashVsCredit"];
                    _tempWS.Cells["O" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["P" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["Q" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["R" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _30NoReturnNoRollingList = _allLst.Where(x => x.wType.Equals("30NORETURNNOROLLING")).ToList();

                    if (_30NoReturnNoRollingList.Count() > 0) {
                        for (int i = 0; i < _30NoReturnNoRollingList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wDayPassed;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wRolling2MthB4HKD / _tenkBase;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wRolling1MthB4HKD / _tenkBase;
                            _tempWS.Cells["M" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wRollingThisMthHKD / _tenkBase;
                            _tempWS.Cells["N" + _tempCurrentRow].Value = string.Concat(_30NoReturnNoRollingList[i].wCashPercentage, "%/ ", _30NoReturnNoRollingList[i].wCreditPercentage, "%");
                            _tempWS.Cells["O" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wSolution;
                            _tempWS.Cells["P" + _tempCurrentRow].Value = DateTimeToStr(_30NoReturnNoRollingList[i].wFollowDateTime);
                            _tempWS.Cells["Q" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wResponse;
                            _tempWS.Cells["R" + _tempCurrentRow].Value = _30NoReturnNoRollingList[i].wRemark;

                            _tempWS.Cells["D" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["K" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["L" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["M" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region 30RETURNNOROLLING

                if (_labelList.Contains("30RETURNNOROLLING")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["30RETURNNOROLLING"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.AddMonths(-2).Month);
                    _tempWS.Cells["L" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.AddMonths(-1).Month);
                    _tempWS.Cells["M" + _tempCurrentRow].Value = string.Format(langDict["wRollingLast3Mths"], DateTime.UtcNow.Month);
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["txtCashVsCredit"];
                    _tempWS.Cells["O" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["P" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["Q" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["R" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _30ReturnNoRollingList = _allLst.Where(x => x.wType.Equals("30RETURNNOROLLING")).ToList();

                    if (_30ReturnNoRollingList.Count() > 0) {
                        for (int i = 0; i < _30ReturnNoRollingList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wDayPassed;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wRolling2MthB4HKD / _tenkBase;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wRolling1MthB4HKD / _tenkBase;
                            _tempWS.Cells["M" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wRollingThisMthHKD / _tenkBase;
                            _tempWS.Cells["N" + _tempCurrentRow].Value = string.Concat(_30ReturnNoRollingList[i].wCashPercentage, "%/ ", _30ReturnNoRollingList[i].wCreditPercentage, "%");
                            _tempWS.Cells["O" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wSolution;
                            _tempWS.Cells["P" + _tempCurrentRow].Value = DateTimeToStr(_30ReturnNoRollingList[i].wFollowDateTime);
                            _tempWS.Cells["Q" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wResponse;
                            _tempWS.Cells["R" + _tempCurrentRow].Value = _30ReturnNoRollingList[i].wRemark;

                            _tempWS.Cells["D" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["K" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["L" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["M" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region REDUCEM                               

                if (_labelList.Contains("REDUCEM")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["REDUCEM"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["txtOldCredit"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["txtNewCredit"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["L" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["M" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["O" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _reduceMList = _allLst.Where(x => x.wType.Equals("REDUCEM")).ToList();

                    if (_reduceMList.Count() > 0) {
                        for (int i = 0; i < _reduceMList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _reduceMList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _reduceMList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _reduceMList[i].wOldCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _reduceMList[i].wNewCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _reduceMList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _reduceMList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _reduceMList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _reduceMList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _reduceMList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _reduceMList[i].wDayPassed;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = _reduceMList[i].wSolution;
                            _tempWS.Cells["M" + _tempCurrentRow].Value = DateTimeToStr(_reduceMList[i].wFollowDateTime);
                            _tempWS.Cells["N" + _tempCurrentRow].Value = _reduceMList[i].wResponse;
                            _tempWS.Cells["O" + _tempCurrentRow].Value = _reduceMList[i].wRemark;

                            _tempWS.Cells["D" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["J" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region BADDEBT

                if (_labelList.Contains("BADDEBT")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["BADDEBT"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["L" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["M" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _badDebtList = _allLst.Where(x => x.wType.Equals("BADDEBT")).ToList();

                    if (_badDebtList.Count() > 0) {
                        for (int i = 0; i < _badDebtList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _badDebtList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _badDebtList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _badDebtList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _badDebtList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _badDebtList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _badDebtList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _badDebtList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _badDebtList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _badDebtList[i].wDayPassed;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _badDebtList[i].wSolution;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = DateTimeToStr(_badDebtList[i].wFollowDateTime);
                            _tempWS.Cells["M" + _tempCurrentRow].Value = _badDebtList[i].wResponse;
                            _tempWS.Cells["N" + _tempCurrentRow].Value = _badDebtList[i].wRemark;

                            _tempWS.Cells["D" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region NEWCREDITEXPIRED

                if (_labelList.Contains("NEWCREDITEXPIRED")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["NEWCREDITEXPIRED"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditDate"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["L" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["M" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["O" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _NewCreditExpiredList = _allLst.Where(x => x.wType.Equals("NEWCREDITEXPIRED")).ToList();

                    if (_NewCreditExpiredList.Count() > 0) {
                        for (int i = 0; i < _NewCreditExpiredList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = DateTimeToStr(_NewCreditExpiredList[i].wCreditDate);
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wDayPassed;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wSolution;
                            _tempWS.Cells["M" + _tempCurrentRow].Value = DateTimeToStr(_NewCreditExpiredList[i].wFollowDateTime);
                            _tempWS.Cells["N" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wResponse;
                            _tempWS.Cells["O" + _tempCurrentRow].Value = _NewCreditExpiredList[i].wRemark;

                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["J" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region 60NORETURN

                if (_labelList.Contains("60NORETURN")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["60NORETURN"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["L" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["M" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _60ReturnList = _allLst.Where(x => x.wType.Equals("60NORETURN")).ToList();
                    if (_60ReturnList.Count() > 0) {
                        for (int i = 0; i < _60ReturnList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _60ReturnList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _60ReturnList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _60ReturnList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _60ReturnList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _60ReturnList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _60ReturnList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _60ReturnList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _60ReturnList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _60ReturnList[i].wDayPassed;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _60ReturnList[i].wSolution;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = DateTimeToStr(_60ReturnList[i].wFollowDateTime);
                            _tempWS.Cells["M" + _tempCurrentRow].Value = _60ReturnList[i].wResponse;
                            _tempWS.Cells["N" + _tempCurrentRow].Value = _60ReturnList[i].wRemark;

                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["J" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }


                }

                #endregion

                #region IOU_OVER100DAYS

                if (_labelList.Contains("IOU_OVER100DAYS")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["IOU_OVER100DAYS"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["L" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["M" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _100ReturnList = _allLst.Where(x => x.wType.Equals("IOU_OVER100DAYS")).ToList();

                    if (_100ReturnList.Count() > 0) {
                        for (int i = 0; i < _100ReturnList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _100ReturnList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _100ReturnList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _100ReturnList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _100ReturnList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _100ReturnList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _100ReturnList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _100ReturnList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _100ReturnList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _100ReturnList[i].wDayPassed;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _100ReturnList[i].wSolution;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = DateTimeToStr(_100ReturnList[i].wFollowDateTime);
                            _tempWS.Cells["M" + _tempCurrentRow].Value = _100ReturnList[i].wResponse;
                            _tempWS.Cells["N" + _tempCurrentRow].Value = _100ReturnList[i].wRemark;

                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["J" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region HOLDGIFT

                if (_labelList.Contains("HOLDGIFT")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["HOLDGIFT"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["L" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["M" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _HoldGiftList = _allLst.Where(x => x.wType.Equals("HOLDGIFT")).ToList();

                    if (_HoldGiftList.Count() > 0) {
                        for (int i = 0; i < _HoldGiftList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _HoldGiftList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _HoldGiftList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _HoldGiftList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _HoldGiftList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _HoldGiftList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _HoldGiftList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _HoldGiftList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _HoldGiftList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _HoldGiftList[i].wDayPassed;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _HoldGiftList[i].wSolution;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = DateTimeToStr(_HoldGiftList[i].wFollowDateTime);
                            _tempWS.Cells["M" + _tempCurrentRow].Value = _HoldGiftList[i].wResponse;
                            _tempWS.Cells["N" + _tempCurrentRow].Value = _HoldGiftList[i].wRemark;

                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["J" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                #region HOLDSERVICE

                if (_labelList.Contains("HOLDSERVICE")) {

                    _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["HOLDSERVICE"];

                    _tempWS.Cells["B" + _tempCurrentRow].Value = langDict["txtAgent"];
                    _tempWS.Cells["C" + _tempCurrentRow].Value = langDict["txtName"];
                    _tempWS.Cells["D" + _tempCurrentRow].Value = langDict["wCreditLimt"];
                    _tempWS.Cells["E" + _tempCurrentRow].Value = langDict["wExpiredIOU"];
                    _tempWS.Cells["F" + _tempCurrentRow].Value = langDict["wExpiredOperate"];
                    _tempWS.Cells["G" + _tempCurrentRow].Value = langDict["wExpiredForeign"];
                    _tempWS.Cells["H" + _tempCurrentRow].Value = langDict["txtFreezeAmt"];
                    _tempWS.Cells["I" + _tempCurrentRow].Value = langDict["txtNetAmtNotFreeze"];
                    _tempWS.Cells["J" + _tempCurrentRow].Value = langDict["wLstOverDueDay"];
                    _tempWS.Cells["K" + _tempCurrentRow].Value = langDict["wSolution"];
                    _tempWS.Cells["L" + _tempCurrentRow].Value = langDict["txtFollowDate"];
                    _tempWS.Cells["M" + _tempCurrentRow].Value = langDict["wResponse"];
                    _tempWS.Cells["N" + _tempCurrentRow].Value = langDict["global_txtRemark"];

                    foreach (ExcelCell cell in _tempWS.Rows[_tempCurrentRow - 1].Cells)
                        if (cell.Value != null)
                            cell.Style.FillPattern.SetSolid(Color.FromArgb(216, 216, 216));

                    _tempCurrentRow++;

                    List<GetRptCreditControlLabelResult> _HoldServiceList = _allLst.Where(x => x.wType.Equals("HOLDSERVICE")).ToList();

                    if (_HoldServiceList.Count() > 0) {
                        for (int i = 0; i < _HoldServiceList.Count(); i++) {
                            _tempWS.Cells["B" + _tempCurrentRow].Value = _HoldServiceList[i].wAgentCode_Display;
                            _tempWS.Cells["C" + _tempCurrentRow].Value = _HoldServiceList[i].wCName;
                            _tempWS.Cells["D" + _tempCurrentRow].Value = _HoldServiceList[i].wCreditAmtHKD / _tenkBase;
                            _tempWS.Cells["E" + _tempCurrentRow].Value = _HoldServiceList[i].wIOUAmtHKD / _tenkBase;
                            _tempWS.Cells["F" + _tempCurrentRow].Value = _HoldServiceList[i].wOperateAmtHKD / _tenkBase;
                            _tempWS.Cells["G" + _tempCurrentRow].Value = _HoldServiceList[i].wForeignAmtHKD / _tenkBase;
                            _tempWS.Cells["H" + _tempCurrentRow].Value = _HoldServiceList[i].wFreezeAmtHKD / _tenkBase;
                            _tempWS.Cells["I" + _tempCurrentRow].Value = _HoldServiceList[i].wNetAmtHKD / _tenkBase;
                            _tempWS.Cells["J" + _tempCurrentRow].Value = _HoldServiceList[i].wDayPassed;
                            _tempWS.Cells["K" + _tempCurrentRow].Value = _HoldServiceList[i].wSolution;
                            _tempWS.Cells["L" + _tempCurrentRow].Value = DateTimeToStr(_HoldServiceList[i].wFollowDateTime);
                            _tempWS.Cells["M" + _tempCurrentRow].Value = _HoldServiceList[i].wResponse;
                            _tempWS.Cells["N" + _tempCurrentRow].Value = _HoldServiceList[i].wRemark;

                            _tempWS.Cells["E" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["F" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["G" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["H" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["I" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";
                            _tempWS.Cells["J" + _tempCurrentRow].Style.NumberFormat = "#,##0.0000;-#,##0.0000";

                            _tempCurrentRow++;
                        }
                    } else {
                        _tempWS.Cells["A" + _tempCurrentRow].Value = langDict["txtNoRecord"];
                        _tempCurrentRow++;
                    }

                }

                #endregion

                int columnCount = 10;
                for (int i = 0; i < columnCount; i++)
                    _tempWS.Columns[i].AutoFit(1, _tempWS.Rows[1], _tempWS.Rows[_tempWS.Rows.Count - 1]);
                columnCount = 18;
                for (int i = 11; i < columnCount; i++)
                    _tempWS.Columns[i].Style.WrapText = true;

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            if (pKioskType == "Y")
                return ExportPDF(__excel);
            else {
                return ExportExcelStream(__excel);
            }

        }
    }
}