using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report
{

    /// <summary>
    /// 50.食津累數跟進報表
    /// Export50RptBFControl
    /// </summary>
    public class ExRptDrinkBFControl : BaseExcelReport, IExcelReport
    {

        public ExRptDrinkBFControl(NameValueCollection valCollect)
        {
            __valCollect = valCollect;
        }

        public byte[] ExportExcelReport()
        {
            //int _sBase = 10000;
            decimal? _BFDrinkShareTotal = 0;
            decimal? _BFDrinkNonShareTotal = 0;
            decimal? _BFDrinkShareCurrTotal = 0;
            decimal? _BFDrinkNonShareCurrTotal = 0;
            if (__valCollect["pCompNo"] is string) int.TryParse(__valCollect["pCompNo"].ToString(), out pCompNo);
            if (__valCollect["pAgentCodeIn"] is string) pAgentCode = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pAgentCName"] is string) pAgentCName = __valCollect["pAgentCName"].ToString();
            if (__valCollect["pResponse"] is string) pResponse = __valCollect["pResponse"].ToString();
            if (__valCollect["pRemark"] is string) pIsSummary = __valCollect["pRemark"].ToString();
            if (__valCollect["pItemGrp"] is string) pType = __valCollect["pItemGrp"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());
            ReportInfo _info = new ReportInfo();

            string _templatePath = __currDirectory + "ExcelTemplate\\RptBFControl.xlsx"; //  Server.MapPath("~/ExcelTemplate/RptBFControl.xlsx");

            try
            {
                //*wcf start
                List<GetBFControlLstResult> _lst = new List<GetBFControlLstResult>();

                _lst = _info.GetBFControlLst(pAgentCodeIn, pType, pCompNo, 'Y', 'H').Where(q => (string.IsNullOrEmpty(pAgentCName) || (q.wAgentCName ?? "").Contains(pAgentCName))
                                                                           && (pResponse == "*" || q.wResponse == pResponse)
                                                                           && (string.IsNullOrEmpty(pIsSummary) || (q.wRemark ?? "").Contains(pIsSummary))
                                                                           && (string.IsNullOrEmpty(pAgentCode) || q.wAgentCodeIn == pAgentCode))
                                                                           .ToList<GetBFControlLstResult>();

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else
                {
                    string _companiesStr = _info.GetRptFnCompaniesStr(String.Empty, String.Empty, pCompNo, StatusType.ALL);
                    if (_companiesStr != null)
                    {
                        pCompaniesStr = _companiesStr;
                    }
                } //if (__wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Any())
                //  pCompaniesStr = string.Join(",", __wcf.GetMCompany().Where(q => q.wCompNo == pCompNo).Select(q => q.wCName).ToArray<string>());
                if (pAgentCodeIn != "" && pAgentCName == "")
                {
                    string _agentCName = _info.GetRptFnAgentCName(pAgentCodeIn);
                    if (_agentCName != null)
                    {
                        pAgentCName = _agentCName;
                    }
                }

                /*if (pAgentCodeIn != "" && pAgentCName == "" && __wcf.GetMAgent().Where(q => q.wAgentCodeIn == pAgentCodeIn).Any()) {
                    mAgent ag = __wcf.GetMAgent().Where(q => q.wAgentCodeIn == pAgentCodeIn).FirstOrDefault();
                    pAgentCName = ag.wAgentCode_Display + "" + ag.wCName;
                }
                 * */

                char[] _ALChars = "CDE".ToCharArray();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //累數跟進   食津 / 其他(expandable)
                if (pType == "DRINK")
                    _ws.Cells["A1"].Value = __compGroupName + Lang.txtEDrinkBFControlLst + Lang.txtReport;
                _ws.Cells["B2"].Value += pCompaniesStr;
                _ws.Cells["B3"].Value += pAgentCName == "" ? Lang.global_txtAll : pAgentCName;
                _ws.Cells["K2"].Value += __localDateTimeNow.ToString("yyyy-MM-dd HH:mm ");
                _ws.Cells["K3"].Value += __compMainName;

                int _startRow = 5;
                if (_lst.Count > 0)
                {
                    int _rowNum = _startRow;
                    string _rowNumStr = _rowNum.ToString();

                    foreach (var item in _lst)
                    {
                        _ws.Cells["A" + _rowNumStr].Value = item.wAgentCode_Display;
                        _ws.Cells["B" + _rowNumStr].Value = item.wAgentCName;
                        _ws.Cells["C" + _rowNumStr].Value = item.wTelSMS;
                        _ws.Cells["D" + _rowNumStr].Value = (item.wBonusPoints == 0) ? 0 : item.wBonusPoints;
                        _ws.Cells["D" + _rowNumStr].Style.NumberFormat = "#,##0;-#,##0";
                        _ws.Cells["E" + _rowNumStr].Value = (item.wBFDrinkOutstand_S == 0) ? 0 : item.wBFDrinkOutstand_S;
                        _ws.Cells["E" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["F" + _rowNumStr].Value = (item.wBFDrinkOutstand_NS == 0) ? 0 : item.wBFDrinkOutstand_NS;
                        _ws.Cells["F" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["G" + _rowNumStr].Value = (item.wDrinkBal_S == 0) ? 0 : item.wDrinkBal_S;
                        _ws.Cells["G" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["H" + _rowNumStr].Value = (item.wDrinkBal_NS == 0) ? 0 : item.wDrinkBal_NS;
                        _ws.Cells["H" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                        _ws.Cells["I" + _rowNumStr].Value = item.wAssignedCompCName;

                        if (item.wResponse == "NoMoreContact")
                        {
                            _ws.Cells["J" + _rowNumStr].Value = Lang.txtBFControl_NoMoreContact;
                        }
                        else if (item.wResponse == "Purchased")
                        {
                            _ws.Cells["J" + _rowNumStr].Value = Lang.txtBFControl_Purchased;
                        }
                        else if (item.wResponse == "ContactAgain")
                        {
                            _ws.Cells["J" + _rowNumStr].Value = Lang.txtBFControl_ContactAgain;
                        }
                        else if (item.wResponse == "CannotContact")
                        {
                            _ws.Cells["J" + _rowNumStr].Value = Lang.txtBFControl_CannotContact;
                        }
                        else if (item.wResponse == "Others")
                        {
                            _ws.Cells["J" + _rowNumStr].Value = Lang.txtOther;
                        }
                        else
                        {
                            _ws.Cells["J" + _rowNumStr].Value = "";
                        }

                        _ws.Cells["K" + _rowNumStr].Value = item.wRemark;
                        _ws.Cells["L" + _rowNumStr].Value = item.wUpdCName;

                        _BFDrinkShareTotal += item.wBFDrinkOutstand_S;
                        _BFDrinkNonShareTotal += item.wBFDrinkOutstand_NS;
                        _BFDrinkShareCurrTotal += item.wDrinkBal_S;
                        _BFDrinkNonShareCurrTotal += item.wDrinkBal_NS;
                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }

                    // Total
                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                    _ws.Cells["B" + _rowNumStr].Value = Lang.txtFDShare + Lang.txtTotalNum;
                    _ws.Cells["C" + _rowNumStr].Value = _BFDrinkShareTotal;
                    _ws.Cells["C" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                    _ws.Cells["B" + _rowNumStr].Value = Lang.txtFDNonShare + Lang.txtTotalNum;
                    _ws.Cells["C" + _rowNumStr].Value = _BFDrinkNonShareTotal;
                    _ws.Cells["C" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                    _ws.Cells["B" + _rowNumStr].Value = Lang.txtFDShareThisMonth + Lang.txtTotalNum;
                    _ws.Cells["C" + _rowNumStr].Value = _BFDrinkShareCurrTotal;
                    _ws.Cells["C" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                    _rowNum++;
                    _rowNumStr = _rowNum.ToString();
                    _ws.Cells["B" + _rowNumStr].Value = Lang.txtFDNonShareThisMonth + Lang.txtTotalNum;
                    _ws.Cells["C" + _rowNumStr].Value = _BFDrinkNonShareCurrTotal;
                    _ws.Cells["C" + _rowNumStr].Style.NumberFormat = "#,##0.0###;-#,##0.0###";
                }
                else
                {
                    _ws.Cells["A" + _startRow.ToString()].Value = Lang.txtMsgNoRecord;
                }

                return ExportExcelStream(__excel);

                //end wcf*/
            }
            catch (Exception ex)
            {
                // Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}