using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.SUNERP.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    /// <summary>
    /// 報表->巨額報表->巨額交易資料報表
    /// </summary>
    class ExRptRoveTranDetail : BaseExcelReport, IExcelReport {

        public ExRptRoveTranDetail(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            string pLocationName = "";
            if (__valCollect["pAgentID"] is string) pAgentCode = __valCollect["pAgentID"].ToString();
            if (__valCollect["pAgentCodeIn"] is string) pAgentCodeIn = __valCollect["pAgentCodeIn"].ToString();
            if (__valCollect["pCompanies"] is string) int.TryParse(__valCollect["pCompanies"].ToString(), out pCompNo);
            if (__valCollect["pLocation"] is string) pLocation = __valCollect["pLocation"].ToString();
            if (__valCollect["pLocationName"] is string) pLocationName = __valCollect["pLocationName"].ToString();
            if (__valCollect["pLocationGrp"] is string) pLocationGrp = __valCollect["pLocationGrp"].ToString();
            if (__valCollect["pCageCodeIn"] is string) pCageCodeIn = __valCollect["pCageCodeIn"].ToString();
            if (__valCollect["pFDate"] is string) pFDate = Utils.StringToDateTime(__valCollect["pFDate"].ToString());
            if (__valCollect["pTDate"] is string) pTDate = Utils.StringToDateTime(__valCollect["pTDate"].ToString());


            string _templatePath = __currDirectory + "ExcelTemplate\\RptRoveTranDetail.xlsx";

            try {
                //wcf start
                var rptInfo = new ReportInfo();
                List<GetRptRoveTranDetailResult> _allLst = rptInfo.GetRptRoveTranDetail(pAgentCodeIn, pCompNo, pCageCodeIn, pFDate, pTDate);

                if (pCompNo == 0)
                    pCompaniesStr = Lang.typeCompAll;
                else {
                    pCompaniesStr = rptInfo.GetRptFnCompaniesStr(pLocation, String.Empty, pCompNo);
                }

                Dictionary<string, string> dicLogTransferType = new Dictionary<string, string>();


                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _tempWS = __excel.Worksheets[0];

                _tempWS.Cells["B2"].Value = (pAgentCode != "") ? pAgentCode : Lang.global_txtAll;
                _tempWS.Cells["G2"].Value = pLocationName;
                _tempWS.Cells["M2"].Value = pCompaniesStr;
                _tempWS.Cells["U2"].Value = (pFDate == null && pTDate == null) ? Lang.global_txtAll : pFDate.Value.ToString(ConstantString.STR_DATEMINUTE) + " " + Lang.global_txtTo + " " + pTDate.Value.ToString(ConstantString.STR_DATEMINUTE);
                _tempWS.Cells["AN2"].Value = __localDateTimeNow.ToString(ConstantString.STR_DATEMINUTE);


                if (_allLst == null || _allLst.Count == 0) {
                    _tempWS.Cells["A4"].Value = Lang.txtMsgNoRecord;
                } else {
                    string _rowNumStr = "4";
                    int _rowNum = 4;
                    foreach (var item in _allLst) {
                        _tempWS.Cells["A" + _rowNumStr].Value = (item.TranDate == null) ? "" : item.TranDate.Value.ToString(ConstantString.STR_PartYear_DATEMINUTE); //交易時間
                        _tempWS.Cells["B" + _rowNumStr].Value = string.IsNullOrWhiteSpace(item.TranType) ? "" : RoveTranTypeOptLst.Options.Where(w => w.Key == item.TranType).FirstOrDefault()?.Title;//交易類型
                        _tempWS.Cells["C" + _rowNumStr].Value = item.CurrCode;//交易貨幣
                        _tempWS.Cells["D" + _rowNumStr].Value = item.CompCName;//場館
                        _tempWS.Cells["E" + _rowNumStr].Value = item.AgentCode_Display;//戶口編號
                        _tempWS.Cells["F" + _rowNumStr].Value = item.AgentCName;//戶口名稱
                        _tempWS.Cells["G" + _rowNumStr].Value = item.AgentIDNo;//證件編號
                        _tempWS.Cells["H" + _rowNumStr].Value = item.CustName;//客人
                        _tempWS.Cells["I" + _rowNumStr].Value = item.CusIDNo;//證件編號
                        _tempWS.Cells["J" + _rowNumStr].Value = item.VIPCardNo;//客人VPI考號
                        _tempWS.Cells["K" + _rowNumStr].Value = (item.CapitalAmtM == null || item.CapitalAmtM == 0) ? null : ((decimal)item.CapitalAmtM / 10000).ToString(ConstantString.STR_AMT_FORMAT);//本金（M）
                        _tempWS.Cells["L" + _rowNumStr].Value = item.PitIOURefNo;//借款單編號
                        _tempWS.Cells["M" + _rowNumStr].Value = (item.CapitalAmtCC == null || item.CapitalAmtCC == 0) ? null : ((decimal)item.CapitalAmtCC / 10000).ToString(ConstantString.STR_AMT_FORMAT);//本金（卡C）
                        _tempWS.Cells["N" + _rowNumStr].Value = (item.CapitalAmtC == null || item.CapitalAmtC == 0) ? null : ((decimal)item.CapitalAmtC / 10000).ToString(ConstantString.STR_AMT_FORMAT); //本金（C）
                        _tempWS.Cells["O" + _rowNumStr].Value = (item.CapitalAmtWC == null || item.CapitalAmtWC == 0) ? null : ((decimal)item.CapitalAmtWC / 10000).ToString(ConstantString.STR_AMT_FORMAT); //本金(WC)
                        _tempWS.Cells["P" + _rowNumStr].Value = (item.CapitalAmtCA == null || item.CapitalAmtCA == 0) ? null : ((decimal)item.CapitalAmtCA / 10000).ToString(ConstantString.STR_AMT_FORMAT); //本金（現碼）
                        _tempWS.Cells["Q" + _rowNumStr].Value = (item.CapitalAmtSM == null || item.CapitalAmtSM == 0) ? null : ((decimal)item.CapitalAmtSM / 10000).ToString(ConstantString.STR_AMT_FORMAT); //本金（存M）
                        _tempWS.Cells["R" + _rowNumStr].Value = (item.CapitalAmtCH == null || item.CapitalAmtCH == 0) ? null : ((decimal)item.CapitalAmtCH / 10000).ToString(ConstantString.STR_AMT_FORMAT); //本金（泥）
                        _tempWS.Cells["S" + _rowNumStr].Value = (item.CapitalAmtCCRD == null || item.CapitalAmtCCRD == 0) ? null : ((decimal)item.CapitalAmtCCRD / 10000).ToString(ConstantString.STR_AMT_FORMAT); //本金（碌卡）
                        _tempWS.Cells["T" + _rowNumStr].Value = (item.CapitalAmtWKM == null || item.CapitalAmtWKM == 0) ? null : ((decimal)item.CapitalAmtWKM / 10000).ToString(ConstantString.STR_AMT_FORMAT); //本金（工作碼M）
                        _tempWS.Cells["U" + _rowNumStr].Value = (item.CapitalAmtWKC == null || item.CapitalAmtWKC == 0) ? null : ((decimal)item.CapitalAmtWKC / 10000).ToString(ConstantString.STR_AMT_FORMAT); //本金（工作碼卡C）
                        _tempWS.Cells["V" + _rowNumStr].Value = (item.CapitalAmtPM == null || item.CapitalAmtPM == 0) ? null : ((decimal)item.CapitalAmtPM / 10000).ToString(ConstantString.STR_AMT_FORMAT); //本金（Poker碼M）
                        _tempWS.Cells["W" + _rowNumStr].Value = (item.CapitalAmtPC == null || item.CapitalAmtPC == 0) ? null : ((decimal)item.CapitalAmtPC / 10000).ToString(ConstantString.STR_AMT_FORMAT); //本金（Poker碼卡C）
                        _tempWS.Cells["X" + _rowNumStr].Value = item.CapitalAmtSum == null ? 0.ToString(ConstantString.STR_AMT_FORMAT) : ((decimal)item.CapitalAmtSum / 10000).ToString(ConstantString.STR_AMT_FORMAT);//總本金
                        _tempWS.Cells["Y" + _rowNumStr].Value = (item.WinLossAmt == null || item.WinLossAmt == 0) ? null : ((decimal)item.WinLossAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT); //輸贏數
                        _tempWS.Cells["Z" + _rowNumStr].Value = (item.LeaveAmtR == null || item.LeaveAmtR == 0) ? null : ((decimal)item.LeaveAmtR / 10000).ToString(ConstantString.STR_AMT_FORMAT);//離枱(回M)
                        _tempWS.Cells["AA" + _rowNumStr].Value = (item.LeaveAmtD == null || item.LeaveAmtD == 0) ? null : ((decimal)item.LeaveAmtD / 10000).ToString(ConstantString.STR_AMT_FORMAT);//離枱(存)
                        _tempWS.Cells["AB" + _rowNumStr].Value = (item.LeaveAmtT == null || item.LeaveAmtT == 0) ? null : ((decimal)item.LeaveAmtT / 10000).ToString(ConstantString.STR_AMT_FORMAT);//離枱(袋)
                        _tempWS.Cells["AC" + _rowNumStr].Value = (item.LeaveAmtTIP == null || item.LeaveAmtTIP == 0) ? null : ((decimal)item.LeaveAmtTIP / 10000).ToString(ConstantString.STR_AMT_FORMAT);//離枱(小費)
                        _tempWS.Cells["AD" + _rowNumStr].Value = (item.LeaveAmtK == null || item.LeaveAmtK == 0) ? null : ((decimal)item.LeaveAmtK / 10000).ToString(ConstantString.STR_AMT_FORMAT);//離枱(取現)
                        _tempWS.Cells["AE" + _rowNumStr].Value = (item.LeaveAmtS == null || item.LeaveAmtS == 0) ? null : ((decimal)item.LeaveAmtS / 10000).ToString(ConstantString.STR_AMT_FORMAT);//離枱(轉)
                        _tempWS.Cells["AF" + _rowNumStr].Value = (item.IOUAmount == null || item.IOUAmount == 0) ? null : ((decimal)item.IOUAmount / 10000).ToString(ConstantString.STR_AMT_FORMAT);//借款
                        _tempWS.Cells["AG" + _rowNumStr].Value = (item.IOUSetAmount == null || item.IOUSetAmount == 0) ? null : ((decimal)item.IOUSetAmount / 10000).ToString(ConstantString.STR_AMT_FORMAT);//還款 
                        _tempWS.Cells["AH" + _rowNumStr].Value = item.IOURefNo;//借款單編號 
                        _tempWS.Cells["AI" + _rowNumStr].Value = item.RoveRefNo;//巨額報告書編號 
                        _tempWS.Cells["AJ" + _rowNumStr].Value = string.IsNullOrWhiteSpace(item.StoreType) ? "" : RoveStoreTypeOptLst.Options.Where(w => w.Key == item.StoreType).FirstOrDefault()?.Title;//存取類型 
                        _tempWS.Cells["AK" + _rowNumStr].Value = item.StoreCurrCode;//存取貨幣
                        _tempWS.Cells["AL" + _rowNumStr].Value = string.IsNullOrWhiteSpace(item.StoreTranType) ? "" : PropsChipTranTypeLst.Options.Where(w => w.Key == item.StoreTranType).FirstOrDefault()?.Title;//類別
                        _tempWS.Cells["AM" + _rowNumStr].Value = (item.StoreAmt == null || item.StoreAmt == 0) ? null : ((decimal)item.StoreAmt / 10000).ToString(ConstantString.STR_AMT_FORMAT); //存取金額
                        _tempWS.Cells["AN" + _rowNumStr].Value = item.Remark;//備註

                        _rowNum++;
                        _rowNumStr = _rowNum.ToString();
                    }
                }

                return ExportExcelStream(__excel);
            } catch (Exception ex) {
                //  Response.Write(ex.Message);
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }

            return __streamArr;
        }
    }
}
