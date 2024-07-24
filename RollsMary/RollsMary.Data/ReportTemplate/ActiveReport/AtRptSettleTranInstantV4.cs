using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSettleTranInstant.
    /// </summary>
    public partial class AtRptSettleTranInstantV4 : DataDynamics.ActiveReports.ActiveReport {//*wcf start
        private List<SetSettleInstantResult> __SubDataList;
        private List<SetSettleInstantV3Result> __SubDataListV3;
        private List<SetSettleInstantV3Result> __SubDataDtlListV3;
        private List<GetSettleInstantPrintOutV3Result> __SubRptDataListV3;
        private List<GetSettleInstantPrintOutV3Result> __SubRptDataDtlListV3;
        private List<GetRptLangResult> __LangList;
        private List<GetLookUpLangResult> __LookUpLangList;
        private string __LangCode = "zh-TW";
        private string __sType = "";
        private string __compGrpName = "";
        private string __YearMth = "";

        public class GetDtlTableColor {
            public Color wColumnHeaderColor { get; set; }
            public Color wRowColor { get; set; }
            public Color wAnnualColor { get; set; }
            public int wStarColumn { get; set; }
            public int wEndColumn { get; set; }
        }

        public AtRptSettleTranInstantV4() {
            //
            // Required for Windows Form Designer support
            //

            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.2");
            float _top = float.Parse("0.1");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);

        }

        public void SetParam(List<SetSettleInstantResult> _SubDatalst) {
            __SubDataList = _SubDatalst;
            __sType = "PREVIEW";
        }

        public void SetMasterDataParam(string pAgentCode, string pAgentCName, string pCompCName, string pUpdByCName, string pCurDateTime, string pPrtDateTime, string pPrtSiteCName) {
            this.pAgentCode.Text = pAgentCode;
            this.pAgentCName.Text = pAgentCName;
            this.textBox46.Text = pCompCName;
            this.textBox47.Text = pUpdByCName;
            this.textBox9.Text = pCurDateTime;
            this.txtPrtDateTime.Text = pPrtDateTime;
            this.txtPrintedSite.Text = pPrtSiteCName;
        }

        public void SetParam(List<SetSettleInstantV3Result> _SubDatalstV2, List<SetSettleInstantV3Result> _SubDataDtllstV2, List<GetRptLangResult> _LangList, string pLangCode, List<GetLookUpLangResult> _LookUpLangList, string pCompGrpName, string pYearMth) {
            __SubDataListV3 = _SubDatalstV2;
            __SubDataDtlListV3 = _SubDataDtllstV2;
            __sType = "PREVIEWV3";
            __LangList = _LangList;
            __LangCode = pLangCode;
            __LookUpLangList = _LookUpLangList;
            __compGrpName = pCompGrpName;
            __YearMth = pYearMth;
            BindingLangList();
        }
        public void SetRptParam(List<GetSettleInstantPrintOutV3Result> _SubRptDatalstV3, List<GetSettleInstantPrintOutV3Result> _SubRptDataDtllstV3, List<GetRptLangResult> _LangList, string pLangCode, List<GetLookUpLangResult> _LookUpLangList, string pCompGrpName, string pYearMth) {
            __SubRptDataListV3 = _SubRptDatalstV3;
            __SubRptDataDtlListV3 = _SubRptDataDtllstV3;
            __sType = "REPORT";
            __LangList = _LangList;
            __LangCode = pLangCode;
            __LookUpLangList = _LookUpLangList;
            __compGrpName = pCompGrpName;
            __YearMth = pYearMth;
            BindingLangList();
        }
        private void BindingLangList() {
            txtTitle.Text = __compGrpName + (__LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? "");
            txtTitle.Text = txtTitle.Text.Replace("<YYYY>", __YearMth.Substring(0, 4));
            txtTitle.Text = txtTitle.Text.Replace("<MM>", __YearMth.Substring(4, 2));

            //Heading
            txtAgentCode.Text = (__LangList.Where(w => w.wFieldName == "txtAgentCode").Select(s => s.wValue).FirstOrDefault() ?? "") + ":";
            txtAgentName.Text = (__LangList.Where(w => w.wFieldName == "txtAgentName").Select(s => s.wValue).FirstOrDefault() ?? "") + ":";
            lblClubName.Text = (__LangList.Where(w => w.wFieldName == "txtClubName").Select(s => s.wValue).FirstOrDefault() ?? "") + ":";
            lblUpdBy.Text = (__LangList.Where(w => w.wFieldName == "txtUpdBy").Select(s => s.wValue).FirstOrDefault() ?? "") + ":";
            lblCurDateTime.Text = (__LangList.Where(w => w.wFieldName == "txtInstantDateTime").Select(s => s.wValue).FirstOrDefault() ?? "") + ":";
            lblPrtDateTime.Text = (__LangList.Where(w => w.wFieldName == "txtPrintDate").Select(s => s.wValue).FirstOrDefault() ?? "") + ":";
            lblPrintedSite.Text = (__LangList.Where(w => w.wFieldName == "txtPrintLocation").Select(s => s.wValue).FirstOrDefault() ?? "") + ":";

            //Detail
            lblCurrCode.Text = __LangList.Where(w => w.wFieldName == "txtCurrCode").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblC_Roll.Text = __LangList.Where(w => w.wFieldName == "txtC_Roll").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblC_Comm.Text = __LangList.Where(w => w.wFieldName == "txtC_Comm").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblS_Roll.Text = __LangList.Where(w => w.wFieldName == "txtS_Roll").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblS_Comm.Text = __LangList.Where(w => w.wFieldName == "txtS_Comm").Select(s => s.wValue).FirstOrDefault() ?? "";
            //lblI_Roll.Text = __LangList.Where(w => w.wFieldName == "txtI_Roll").Select(s => s.wValue).FirstOrDefault() ?? "";
            //lblI_Comm.Text = __LangList.Where(w => w.wFieldName == "txtI_Comm").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblCI_Roll.Text = __LangList.Where(w => w.wFieldName == "txtCI_Roll").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblCI_Comm.Text = __LangList.Where(w => w.wFieldName == "txtCI_Comm").Select(s => s.wValue).FirstOrDefault() ?? "";
            //lblMI_Roll.Text = __LangList.Where(w => w.wFieldName == "txtMI_Roll").Select(s => s.wValue).FirstOrDefault() ?? "";
            //lblMI_Comm.Text = __LangList.Where(w => w.wFieldName == "txtMI_Comm").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblTotalRoll.Text = __LangList.Where(w => w.wFieldName == "txtTotalRoll").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblTotalComm.Text = __LangList.Where(w => w.wFieldName == "txtTotalComm").Select(s => s.wValue).FirstOrDefault() ?? "";

            //Footer
            //txtMacau.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "macau").Select(s => s.wTitle).FirstOrDefault() ?? "";
            //txtPhilippines.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "philippines").Select(s => s.wTitle).FirstOrDefault() ?? "";
            //txtAustralia.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "australia").Select(s => s.wTitle).FirstOrDefault() ?? "";
            //txtKorea.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "korea").Select(s => s.wTitle).FirstOrDefault() ?? "";
            txtVietnam.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "vietnam").Select(s => s.wTitle).FirstOrDefault() ?? "";
            //txtMacau_Share_HKD.Text = __LangList.Where(w => w.wFieldName == "txtShare").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtMacau_Share_CNY.Text = __LangList.Where(w => w.wFieldName == "txtShare").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtMacau_WynnShare_HKD.Text = __LangList.Where(w => w.wFieldName == "txtWynnShare").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtMacau_WynnShare_CNY.Text = __LangList.Where(w => w.wFieldName == "txtWynnShare").Select(s => s.wValue).FirstOrDefault() ?? "";            
            //txtMacau_NonShare.Text = __LangList.Where(w => w.wFieldName == "txtNonShare").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtBFDrinkTeleBetPoint.Text = __LangList.Where(w => w.wFieldName == "txtBFDrinkTeleBetPoint").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBFDrinkMthIntPoint.Text = __LangList.Where(w => w.wFieldName == "txtBFDrinkMthIntPoint").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBFDrink.Text = __LangList.Where(w => w.wFieldName == "txtBFDrink").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCurDrink.Text = __LangList.Where(w => w.wFieldName == "txtCurDrink").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBFExp.Text = __LangList.Where(w => w.wFieldName == "txtBFExp").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtBFExpCard.Text = __LangList.Where(w => w.wFieldName == "txtBFExpCard").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExp.Text = __LangList.Where(w => w.wFieldName == "txtExp").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtExpCard.Text = __LangList.Where(w => w.wFieldName == "txtExpCard").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtPointTransfer.Text = __LangList.Where(w => w.wFieldName == "txtPointTransfer").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExpRemain.Text = __LangList.Where(w => w.wFieldName == "txtExpRemain").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtExpRemainDedByComm.Text = __LangList.Where(w => w.wFieldName == "txtExpRemainDedByComm").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtRemark.Text = __LangList.Where(w => w.wFieldName == "txtRemark_Instant").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCustomerSign.Text = __LangList.Where(w => w.wFieldName == "txtCustomerSignature").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCommissionCutOff.Text = __LangList.Where(w => w.wFieldName == "txtCommissionCutOff").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCurrRateList.Text = __LangList.Where(w => w.wFieldName == "txtCurrRateList").Select(s => s.wValue).FirstOrDefault() ?? "";

        }

        private void detail_Format(object sender, EventArgs e) {
            wCompCName.Text = __LookUpLangList.Where(w => w.wType == "TT_CAGE" && w.wCode == wCageCodeIn.Text).Select(s => s.wTitle).FirstOrDefault();
            CheckField(wC_Roll);
            //CheckField(wMI_Roll);
            CheckField(wCI_Roll);
            //CheckField(wI_Roll);
            CheckField(wS_Roll);
            CheckField(wC_Comm);
            //CheckField(wMI_Comm);
            CheckField(wCI_Comm);
            //CheckField(wI_Comm);
            CheckField(wS_Comm);
            CheckField(w_TotalRoll);
            CheckField(wCommission);

            if (wC_Roll.Text != "")
                wC_Roll.Text = wC_Roll.Text + __LangList.Where(w => w.wFieldName == "txt10K").Select(s => s.wValue).FirstOrDefault() ?? "";
            //if (wMI_Roll.Text != "")
            //    wMI_Roll.Text = wMI_Roll.Text + __LangList.Where(w => w.wFieldName == "txt10K").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (wCI_Roll.Text != "")
                wCI_Roll.Text = wCI_Roll.Text + __LangList.Where(w => w.wFieldName == "txt10K").Select(s => s.wValue).FirstOrDefault() ?? "";
            //if (wI_Roll.Text != "")
            //    wI_Roll.Text = wI_Roll.Text + __LangList.Where(w => w.wFieldName == "txt10K").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (wS_Roll.Text != "")
                wS_Roll.Text = wS_Roll.Text + __LangList.Where(w => w.wFieldName == "txt10K").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (w_TotalRoll.Text != "")
                w_TotalRoll.Text = w_TotalRoll.Text + __LangList.Where(w => w.wFieldName == "txt10K").Select(s => s.wValue).FirstOrDefault() ?? "";

            CheckField(wC_Roll);
            //CheckField(wMI_Roll);
            CheckField(wCI_Roll);
            //CheckField(wI_Roll);
            CheckField(wS_Roll);
            CheckField(wC_Comm);
            //CheckField(wMI_Comm);
            CheckField(wCI_Comm);
            //CheckField(wI_Comm);
            CheckField(wS_Comm);
            CheckField(w_TotalRoll);
            CheckField(wCommission);
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            string _expRemark = "*包含卡消費";
            string _expRemark_1 = "1. 卡消費:積分需以8折找卡消費.";
            string _expRemark_2 = "2. 調配佣金: 在消費額大於積分時, 以佣金扣減餘下之消費.";
            string _expRemark_3 = "3. 調配積分: 在消費額大於積分時, 以其他通用幣值積分扣減餘下之消費.";

            if (__sType == "PREVIEWV3") {
                foreach (var item in __SubDataListV3) {
                    /*
                    gwBFExp.Value = item.wBFExp;
                    gwBFExpDeduct.Value = item.wBFExpDeduct;
                    gwCommissionCutoff.Value = item.wCommissionCutoff;
                    gwDrinkToCash.Value = item.wDrinkToCash;
                    gwExpRemain.Value = item.wExpRemain;
                    gwBFPenalty.Value = item.wBFPenalty;
                    gwPenaltyDeduct.Value = item.wPenaltyDeduct;
                    gwC_Comm.Value = item.wC_Comm;
                    */
                    txtCommDtl_Display.Value = item.wCommDtl_Display;
                    txtCurrRateList_Display.Value = item.wCurrRateLst_Display;
                    if (string.IsNullOrEmpty(item.wCurrRateLst_Display)) {
                        txtCurrRateList.Visible = false;
                        txtCurrRateList_Display.Visible = false;
                        txtExpRemark.Visible = false;
                        txtExpRemark_1.Visible = false;
                        txtExpRemark_1.Visible = false;
                        txtExpRemark_1.Visible = false;
                        txtExpRemark.Text = "";
                        txtExpRemark_1.Text = "";
                        txtExpRemark_2.Text = "";
                        txtExpRemark_3.Text = "";
                    } else {
                        txtCurrRateList_Display.Text = item.wCurrRateLst_Display;
                        txtExpRemark.Text = __LangList.Where(w => w.wFieldName == "txtExpRemark").Select(s => s.wValue).FirstOrDefault() ?? _expRemark;
                        txtExpRemark_1.Text = __LangList.Where(w => w.wFieldName == "txtExpRemark_1").Select(s => s.wValue).FirstOrDefault() ?? _expRemark_1;
                        txtExpRemark_2.Text = __LangList.Where(w => w.wFieldName == "txtExpRemark_2").Select(s => s.wValue).FirstOrDefault() ?? _expRemark_2;
                        txtExpRemark_3.Text = __LangList.Where(w => w.wFieldName == "txtExpRemark_3").Select(s => s.wValue).FirstOrDefault() ?? _expRemark_3;

                    }

                }

            } else {
                foreach (var item in __SubRptDataListV3) {
                    /*gwBFExp.Value = item.wBFExp;
                    gwBFExpDeduct.Value = item.wBFExpDeduct;
                    gwCommissionCutoff.Value = item.wCommissionCutoff;
                    gwDrinkToCash.Value = item.wDrinkToCash;
                    gwExpRemain.Value = item.wExpRemain;
                    gwBFPenalty.Value = item.wBFPenalty;
                    gwPenaltyDeduct.Value = item.wPenaltyDeduct;
                    gwC_Comm.Value = item.wC_Comm;
                    */
                    //txtRollDtl_Display.Value = item.wRollDtl_Display;
                    txtCommDtl_Display.Value = item.wCommDtl_Display;
                    if (string.IsNullOrEmpty(item.wCurrRateLst_Display)) {
                        txtCurrRateList.Visible = false;
                        txtCurrRateList_Display.Visible = false;
                        txtExpRemark.Visible = false;
                        txtExpRemark_1.Visible = false;
                        txtExpRemark_1.Visible = false;
                        txtExpRemark_1.Visible = false;
                        txtExpRemark.Text = "";
                        txtExpRemark_1.Text = "";
                        txtExpRemark_2.Text = "";
                        txtExpRemark_3.Text = "";
                    } else {
                        txtCurrRateList_Display.Text = item.wCurrRateLst_Display;
                        txtExpRemark.Text = __LangList.Where(w => w.wFieldName == "txtExpRemark").Select(s => s.wValue).FirstOrDefault() ?? _expRemark;
                        txtExpRemark_1.Text = __LangList.Where(w => w.wFieldName == "txtExpRemark_1").Select(s => s.wValue).FirstOrDefault() ?? _expRemark_1;
                        txtExpRemark_2.Text = __LangList.Where(w => w.wFieldName == "txtExpRemark_2").Select(s => s.wValue).FirstOrDefault() ?? _expRemark_2;
                        txtExpRemark_3.Text = __LangList.Where(w => w.wFieldName == "txtExpRemark_3").Select(s => s.wValue).FirstOrDefault() ?? _expRemark_3;

                    }
                }
            }
            //CheckField(gwBFExp);
            //CheckField(gwBFExpDeduct);
            //CheckField(gwBFPenalty);
            //CheckField(gwCommissionCutoff);
            //CheckField(gwDrinkToCash);
            //CheckField(gwExpRemain);
            //CheckField(gwPenaltyDeduct);
            //CheckField(gwC_Comm);
        }
        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
                txb.Text = string.Empty;
            } else {
                if (_text.Contains("(")) {
                    txb.ForeColor = Color.Red;
                } else {
                    txb.ForeColor = Color.Black;
                }
            }
        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            //Sub report 01  - 佣金率List
            AtRptSettleTranInstantV4_DrinkSub _subReport_Comm = new AtRptSettleTranInstantV4_DrinkSub();

            this.subReport1.Report = _subReport_Comm;

            _subReport_Comm.SetParam(__LangCode, __LangList, __LookUpLangList);
            if (__sType == "PREVIEWV3") {
                this.subReport1.Report.DataSource = __SubDataDtlListV3.Where(q => q.wTranType == "RPD").ToList();
                this.subReport1.Visible = __SubDataDtlListV3.Where(q => q.wTranType == "RPD").Select(s => s.wCurTotDrink).FirstOrDefault() > 0 ? true : false;
            } else {
                this.subReport1.Report.DataSource = __SubRptDataDtlListV3.Where(q => q.wTranType == "RPD").ToList();
                this.subReport1.Visible = __SubRptDataDtlListV3.Where(q => q.wTranType == "RPD").Select(s => s.wCurTotDrink).FirstOrDefault() > 0 ? true : false;
            }
            //Sub report 01 - 佣金率List
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
            //積分Detail
            if (__sType == "PREVIEWV3") {
                foreach (var item in __SubDataDtlListV3) {
                    //if (item.wRpt_ItemCode == "BFDrinkTeleBetPoint") {
                    //    txtBFDrinkTeleBetPoint_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                    //    txtBFDrinkTeleBetPoint_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                    //    txtBFDrinkTeleBetPoint_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                    //    txtBFDrinkTeleBetPoint_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                    //    txtBFDrinkTeleBetPoint_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                    //    txtBFDrinkTeleBetPoint_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                    //    txtBFDrinkTeleBetPoint_Philip_PHP.Value = item.wRpt_Philip_PHP;
                    //    txtBFDrinkTeleBetPoint_Philip_HKD.Value = item.wRpt_Philip_HKD;
                    //    txtBFDrinkTeleBetPoint_Philip_CNY.Value = item.wRpt_Philip_CNY;
                    //    txtBFDrinkTeleBetPoint_Philip_TWD.Value = item.wRpt_Philip_TWD;
                    //    txtBFDrinkTeleBetPoint_Aust_AUD.Value = item.wRpt_Aust_AUD;
                    //    txtBFDrinkTeleBetPoint_Aust_HKD.Value = item.wRpt_Aust_HKD;
                    //    txtBFDrinkTeleBetPoint_Aust_CNY.Value = item.wRpt_Aust_CNY;
                    //    txtBFDrinkTeleBetPoint_Korea_KRW.Value = item.wRpt_Korea_KRW;
                    //    txtBFDrinkTeleBetPoint_Korea_CNY.Value = item.wRpt_Korea_CNY;
                    //    txtBFDrinkTeleBetPoint_Viet_HKD.Value = item.wRpt_Viet_HKD;
                    //    txtBFDrinkTeleBetPoint_Viet_CNY.Value = item.wRpt_Viet_CNY;
                    //    txtBFDrinkTeleBetPoint_Camb_HKD.Value = item.wRpt_Camb_HKD;
                    //    txtBFDrinkTeleBetPoint_Camb_CNY.Value = item.wRpt_Camb_CNY;
                    //    txtBFDrinkTeleBetPoint_Camb_USD.Value = item.wRpt_Camb_USD;
                    //} else 
                    if (item.wRpt_ItemCode == "BFDrinkMthIntPoint") {
                        //txtBFDrinkMthIntPoint_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtBFDrinkMthIntPoint_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtBFDrinkMthIntPoint_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtBFDrinkMthIntPoint_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtBFDrinkMthIntPoint_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtBFDrinkMthIntPoint_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtBFDrinkMthIntPoint_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        //txtBFDrinkMthIntPoint_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        //txtBFDrinkMthIntPoint_Philip_UDC.Value = item.wRpt_Philip_CNY;
                        //txtBFDrinkMthIntPoint_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtBFDrinkMthIntPoint_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtBFDrinkMthIntPoint_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtBFDrinkMthIntPoint_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtBFDrinkMthIntPoint_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtBFDrinkMthIntPoint_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 開啟 VND
                        txtBFDrinkMthIntPoint_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFDrinkMthIntPoint_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtBFDrinkMthIntPoint_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 開啟 CNY
                        txtBFDrinkMthIntPoint_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtBFDrinkMthIntPoint_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtBFDrinkMthIntPoint_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtBFDrinkMthIntPoint_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "BFDrink") {
                        //txtBFDrink_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtBFDrink_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtBFDrink_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtBFDrink_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtBFDrink_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtBFDrink_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtBFDrink_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtBFDrink_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtBFDrink_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtBFDrink_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtBFDrink_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtBFDrink_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtBFDrink_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtBFDrink_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtBFDrink_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtBFDrink_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFDrink_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtBFDrink_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 開啟 CNY
                        txtBFDrink_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtBFDrink_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtBFDrink_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtBFDrink_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "CurDrink") {
                        //txtCurDrink_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtCurDrink_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtCurDrink_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtCurDrink_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtCurDrink_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtCurDrink_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtCurDrink_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtCurDrink_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtCurDrink_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtCurDrink_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtCurDrink_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtCurDrink_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtCurDrink_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtCurDrink_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtCurDrink_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtCurDrink_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtCurDrink_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtCurDrink_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 開啟 CNY
                        txtCurDrink_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtCurDrink_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtCurDrink_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtCurDrink_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "BFExp") {
                        //txtBFExp_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtBFExp_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtBFExp_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtBFExp_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtBFExp_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtBFExp_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtBFExp_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtBFExp_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtBFExp_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtBFExp_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtBFExp_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtBFExp_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtBFExp_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtBFExp_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtBFExp_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtBFExp_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFExp_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtBFExp_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 開啟 CNY
                        txtBFExp_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtBFExp_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtBFExp_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtBFExp_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                    //else if (item.wRpt_ItemCode == "BFExpCard") {
                    //    txtBFExpCard_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                    //    txtBFExpCard_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                    //    txtBFExpCard_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                    //    txtBFExpCard_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                    //    txtBFExpCard_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                    //    txtBFExpCard_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                    //    txtBFExpCard_Philip_PHP.Value = item.wRpt_Philip_PHP;
                    //    txtBFExpCard_Philip_HKD.Value = item.wRpt_Philip_HKD;
                    //    txtBFExpCard_Philip_CNY.Value = item.wRpt_Philip_CNY;
                    //    txtBFExpCard_Philip_TWD.Value = item.wRpt_Philip_TWD;
                    //    txtBFExpCard_Aust_AUD.Value = item.wRpt_Aust_AUD;
                    //    txtBFExpCard_Aust_HKD.Value = item.wRpt_Aust_HKD;
                    //    txtBFExpCard_Aust_CNY.Value = item.wRpt_Aust_CNY;
                    //    txtBFExpCard_Korea_KRW.Value = item.wRpt_Korea_KRW;
                    //    txtBFExpCard_Korea_CNY.Value = item.wRpt_Korea_CNY;
                    //    txtBFExpCard_Viet_HKD.Value = item.wRpt_Viet_HKD;
                    //    txtBFExpCard_Viet_CNY.Value = item.wRpt_Viet_CNY;
                    //    txtBFExpCard_Camb_HKD.Value = item.wRpt_Camb_HKD;
                    //    txtBFExpCard_Camb_CNY.Value = item.wRpt_Camb_CNY;
                    //    txtBFExpCard_Camb_USD.Value = item.wRpt_Camb_USD;
                    //} 
                    else if (item.wRpt_ItemCode == "Exp") {
                        //txtExp_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtExp_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtExp_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtExp_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtExp_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtExp_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtExp_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtExp_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtExp_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtExp_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtExp_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtExp_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtExp_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtExp_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtExp_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtExp_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExp_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtExp_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 開啟 CNY
                        txtExp_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtExp_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtExp_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtExp_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                }
            } else {
                foreach (var item in __SubRptDataDtlListV3) {
                    //if (item.wRpt_ItemCode == "BFDrinkTeleBetPoint") {
                    //    txtBFDrinkTeleBetPoint_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                    //    txtBFDrinkTeleBetPoint_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                    //    txtBFDrinkTeleBetPoint_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                    //    txtBFDrinkTeleBetPoint_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                    //    txtBFDrinkTeleBetPoint_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                    //    txtBFDrinkTeleBetPoint_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                    //    txtBFDrinkTeleBetPoint_Philip_PHP.Value = item.wRpt_Philip_PHP;
                    //    txtBFDrinkTeleBetPoint_Philip_HKD.Value = item.wRpt_Philip_HKD;
                    //    txtBFDrinkTeleBetPoint_Philip_CNY.Value = item.wRpt_Philip_CNY;
                    //    txtBFDrinkTeleBetPoint_Philip_TWD.Value = item.wRpt_Philip_TWD;
                    //    txtBFDrinkTeleBetPoint_Aust_AUD.Value = item.wRpt_Aust_AUD;
                    //    txtBFDrinkTeleBetPoint_Aust_HKD.Value = item.wRpt_Aust_HKD;
                    //    txtBFDrinkTeleBetPoint_Aust_CNY.Value = item.wRpt_Aust_CNY;
                    //    txtBFDrinkTeleBetPoint_Korea_KRW.Value = item.wRpt_Korea_KRW;
                    //    txtBFDrinkTeleBetPoint_Korea_CNY.Value = item.wRpt_Korea_CNY;
                    //    txtBFDrinkTeleBetPoint_Viet_HKD.Value = item.wRpt_Viet_HKD;
                    //    txtBFDrinkTeleBetPoint_Viet_CNY.Value = item.wRpt_Viet_CNY;
                    //    txtBFDrinkTeleBetPoint_Camb_HKD.Value = item.wRpt_Camb_HKD;
                    //    txtBFDrinkTeleBetPoint_Camb_CNY.Value = item.wRpt_Camb_CNY;
                    //    txtBFDrinkTeleBetPoint_Camb_USD.Value = item.wRpt_Camb_USD;
                    //} else 
                    if (item.wRpt_ItemCode == "BFDrinkMthIntPoint") {
                        //txtBFDrinkMthIntPoint_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtBFDrinkMthIntPoint_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtBFDrinkMthIntPoint_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtBFDrinkMthIntPoint_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtBFDrinkMthIntPoint_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtBFDrinkMthIntPoint_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtBFDrinkMthIntPoint_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtBFDrinkMthIntPoint_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtBFDrinkMthIntPoint_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtBFDrinkMthIntPoint_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        //txtBFDrinkMthIntPoint_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtBFDrinkMthIntPoint_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtBFDrinkMthIntPoint_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtBFDrinkMthIntPoint_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtBFDrinkMthIntPoint_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtBFDrinkMthIntPoint_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtBFDrinkMthIntPoint_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFDrinkMthIntPoint_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtBFDrinkMthIntPoint_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 開啟 CNY
                        txtBFDrinkMthIntPoint_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtBFDrinkMthIntPoint_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtBFDrinkMthIntPoint_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtBFDrinkMthIntPoint_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                    else if (item.wRpt_ItemCode == "BFDrink") {
                        //txtBFDrink_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtBFDrink_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtBFDrink_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtBFDrink_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtBFDrink_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtBFDrink_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtBFDrink_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtBFDrink_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtBFDrink_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtBFDrink_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtBFDrink_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtBFDrink_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtBFDrink_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtBFDrink_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtBFDrink_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtBFDrink_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFDrink_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtBFDrink_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 開啟 CNY  
                        txtBFDrink_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtBFDrink_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtBFDrink_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtBFDrink_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                    else if (item.wRpt_ItemCode == "CurDrink") {
                        //txtCurDrink_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtCurDrink_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtCurDrink_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtCurDrink_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtCurDrink_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtCurDrink_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtCurDrink_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtCurDrink_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtCurDrink_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtCurDrink_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtCurDrink_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtCurDrink_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtCurDrink_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtCurDrink_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtCurDrink_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtCurDrink_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtCurDrink_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtCurDrink_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 開啟 CNY
                        txtCurDrink_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtCurDrink_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtCurDrink_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtCurDrink_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                    else if (item.wRpt_ItemCode == "BFExp") {
                        //txtBFExp_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtBFExp_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtBFExp_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtBFExp_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtBFExp_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtBFExp_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtBFExp_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtBFExp_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtBFExp_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtBFExp_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtBFExp_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtBFExp_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtBFExp_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtBFExp_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtBFExp_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtBFExp_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFExp_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtBFExp_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 開啟 CNY
                        txtBFExp_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtBFExp_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtBFExp_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtBFExp_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                    //else if (item.wRpt_ItemCode == "BFExpCard") {
                    //    txtBFExpCard_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                    //    txtBFExpCard_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                    //    txtBFExpCard_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                    //    txtBFExpCard_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                    //    txtBFExpCard_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                    //    txtBFExpCard_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                    //    txtBFExpCard_Philip_PHP.Value = item.wRpt_Philip_PHP;
                    //    txtBFExpCard_Philip_HKD.Value = item.wRpt_Philip_HKD;
                    //    txtBFExpCard_Philip_CNY.Value = item.wRpt_Philip_CNY;
                    //    txtBFExpCard_Philip_TWD.Value = item.wRpt_Philip_TWD;
                    //    txtBFExpCard_Aust_AUD.Value = item.wRpt_Aust_AUD;
                    //    txtBFExpCard_Aust_HKD.Value = item.wRpt_Aust_HKD;
                    //    txtBFExpCard_Aust_CNY.Value = item.wRpt_Aust_CNY;
                    //    txtBFExpCard_Korea_KRW.Value = item.wRpt_Korea_KRW;
                    //    txtBFExpCard_Korea_CNY.Value = item.wRpt_Korea_CNY;
                    //    txtBFExpCard_Viet_HKD.Value = item.wRpt_Viet_HKD;
                    //    txtBFExpCard_Viet_CNY.Value = item.wRpt_Viet_CNY;
                    //    txtBFExpCard_Camb_HKD.Value = item.wRpt_Camb_HKD;
                    //    txtBFExpCard_Camb_CNY.Value = item.wRpt_Camb_CNY;
                    //    txtBFExpCard_Camb_USD.Value = item.wRpt_Camb_USD;
                    //} 
                    else if (item.wRpt_ItemCode == "Exp") {
                        //txtExp_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtExp_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtExp_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtExp_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtExp_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtExp_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtExp_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtExp_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtExp_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtExp_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtExp_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtExp_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtExp_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtExp_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtExp_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtExp_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExp_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtExp_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 開啟 CNY
                        txtExp_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtExp_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtExp_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtExp_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                }
                //積分Detail
            }
        }


        private void groupFooter3_Format(object sender, EventArgs e) {
            //卡消費
            //if (__sType == "PREVIEWV3") {
            //    foreach (var item in __SubDataDtlListV3) {
            //        if (item.wRpt_ItemCode == "ExpCard") {
            //            txtExpCard_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
            //            txtExpCard_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
            //            txtExpCard_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
            //            txtExpCard_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
            //            txtExpCard_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
            //            txtExpCard_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
            //            txtExpCard_Philip_PHP.Value = item.wRpt_Philip_PHP;
            //            txtExpCard_Philip_HKD.Value = item.wRpt_Philip_HKD;
            //            txtExpCard_Philip_CNY.Value = item.wRpt_Philip_CNY;
            //            txtExpCard_Philip_TWD.Value = item.wRpt_Philip_TWD;
            //            txtExpCard_Aust_AUD.Value = item.wRpt_Aust_AUD;
            //            txtExpCard_Aust_HKD.Value = item.wRpt_Aust_HKD;
            //            txtExpCard_Aust_CNY.Value = item.wRpt_Aust_CNY;
            //            txtExpCard_Korea_KRW.Value = item.wRpt_Korea_KRW;
            //            txtExpCard_Korea_CNY.Value = item.wRpt_Korea_CNY;
            //            txtExpCard_Viet_HKD.Value = item.wRpt_Viet_HKD;
            //            txtExpCard_Viet_CNY.Value = item.wRpt_Viet_CNY;
            //            txtExpCard_Camb_HKD.Value = item.wRpt_Camb_HKD;
            //            txtExpCard_Camb_CNY.Value = item.wRpt_Camb_CNY;
            //            txtExpCard_Camb_USD.Value = item.wRpt_Camb_USD;
            //        }
            //    }
            //} else {
            //    foreach (var item in __SubRptDataDtlListV3) {
            //        if (item.wRpt_ItemCode == "ExpCard") {
            //            txtExpCard_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
            //            txtExpCard_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
            //            txtExpCard_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
            //            txtExpCard_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
            //            txtExpCard_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
            //            txtExpCard_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
            //            txtExpCard_Philip_PHP.Value = item.wRpt_Philip_PHP;
            //            txtExpCard_Philip_HKD.Value = item.wRpt_Philip_HKD;
            //            txtExpCard_Philip_CNY.Value = item.wRpt_Philip_CNY;
            //            txtExpCard_Philip_TWD.Value = item.wRpt_Philip_TWD;
            //            txtExpCard_Aust_AUD.Value = item.wRpt_Aust_AUD;
            //            txtExpCard_Aust_HKD.Value = item.wRpt_Aust_HKD;
            //            txtExpCard_Aust_CNY.Value = item.wRpt_Aust_CNY;
            //            txtExpCard_Korea_KRW.Value = item.wRpt_Korea_KRW;
            //            txtExpCard_Korea_CNY.Value = item.wRpt_Korea_CNY;
            //            txtExpCard_Viet_HKD.Value = item.wRpt_Viet_HKD;
            //            txtExpCard_Viet_CNY.Value = item.wRpt_Viet_CNY;
            //            txtExpCard_Camb_HKD.Value = item.wRpt_Camb_HKD;
            //            txtExpCard_Camb_CNY.Value = item.wRpt_Camb_CNY;
            //            txtExpCard_Camb_USD.Value = item.wRpt_Camb_USD;
            //        }
            //    }
            //}
            //Sub report 02  - 調配積分
            AtRptSettleTranInstantV4_PointSub _subReport_Comm = new AtRptSettleTranInstantV4_PointSub();

            this.subReport2.Report = _subReport_Comm;

            _subReport_Comm.SetParam(__LangCode, __LangList);

            string[] _rpt_ItemCode = { "ExpRemainDedByComm", "BFExpDeductByComm" };
            if (__sType == "PREVIEWV3") {
                if (__SubDataDtlListV3.Where(l => l.wTranType == "PT" && !_rpt_ItemCode.Contains(l.wRpt_ItemCode)).Any()) {
                    List<SetSettleInstantV3Result> _ptList = new List<SetSettleInstantV3Result>();

                    foreach (SetSettleInstantV3Result s in __SubDataDtlListV3.Where(l => l.wTranType == "PT" && !_rpt_ItemCode.Contains(l.wRpt_ItemCode)).ToList()) {
                        _ptList.Add(new SetSettleInstantV3Result {
                            wPt_CurrCode = s.wPt_CurrCode,
                            wPt_FxRateDaily = s.wPt_FxRateDaily,
                            wPt_SettleCurrCode = s.wPt_SettleCurrCode,
                            wTranType = s.wTranType,
                            wRpt_Macau_Share_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_Share_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_WynnShare_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_WynnShare_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_NonShare_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" ? s.wPt_NonShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_NonShareSettleAmount : 0,
                            wRpt_Macau_NonShare_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" ? s.wPt_NonShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_NonShareSettleAmount : 0,
                            wRpt_Philip_PHP = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "PHP" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "PHP" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_HKD = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_CNY = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_TWD = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "TWD" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "TWD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_AUD = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "AUD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "AUD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_HKD = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_CNY = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Korea_KRW = s.wPt_LocationGrp == "kor01" && s.wPt_CurrCode == "KRW" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "kor01" && s.wPt_SettleCurrCode == "KRW" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Korea_CNY = s.wPt_LocationGrp == "kor01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "kor01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_HKD = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_USD = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "USD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "USD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_CNY = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_HKD=s.wPt_LocationGrp=="Viet01" && s.wPt_SettleCurrCode=="HKD"?s.wPt_ShareSettleAmount:0,
                            wRpt_Viet_USD = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "USD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_VND = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "VND" ? s.wPt_ShareSettleAmount : 0,
                            // 2024-07-10 open CNY
                            wRpt_Viet_CNY= s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0
                        });
                    }

                    this.subReport2.Report.DataSource = _ptList;
                } else {
                    this.subReport2.Report.DataSource = __SubDataDtlListV3.Where(l => l.wTranType == "RPP" && l.wRpt_ItemCode == "PointTransfer").ToList();
                }
            } else {
                if (__SubRptDataDtlListV3.Where(l => l.wTranType == "PT" && !_rpt_ItemCode.Contains(l.wRpt_ItemCode)).Any()) {
                    List<GetSettleInstantPrintOutV3Result> _ptList = new List<GetSettleInstantPrintOutV3Result>();

                    foreach (GetSettleInstantPrintOutV3Result s in __SubRptDataDtlListV3.Where(l => l.wTranType == "PT" && !_rpt_ItemCode.Contains(l.wRpt_ItemCode)).ToList()) {
                        _ptList.Add(new GetSettleInstantPrintOutV3Result {
                            wPt_CurrCode = s.wPt_CurrCode,
                            wPt_FxRateDaily = s.wPt_FxRateDaily,
                            wPt_SettleCurrCode = s.wPt_SettleCurrCode,
                            wTranType = s.wTranType,
                            wRpt_Macau_Share_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_Share_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_WynnShare_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_WynnShare_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_NonShare_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" ? s.wPt_NonShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_NonShareSettleAmount : 0,
                            wRpt_Macau_NonShare_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" ? s.wPt_NonShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_NonShareSettleAmount : 0,
                            wRpt_Philip_PHP = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "PHP" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "PHP" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_HKD = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_CNY = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_TWD = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "TWD" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "TWD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_AUD = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "AUD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "AUD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_HKD = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_CNY = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Korea_KRW = s.wPt_LocationGrp == "kor01" && s.wPt_CurrCode == "KRW" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "kor01" && s.wPt_SettleCurrCode == "KRW" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Korea_CNY = s.wPt_LocationGrp == "kor01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "kor01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_HKD = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_USD = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "USD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "USD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_CNY = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_HKD = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_USD = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "USD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_VND = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "VND" ? s.wPt_ShareSettleAmount : 0,
                            // 2024-07-10 open CNY
                            wRpt_Viet_CNY = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0
                        });
                    }

                    this.subReport2.Report.DataSource = _ptList;
                } else {
                    this.subReport2.Report.DataSource = __SubRptDataDtlListV3.Where(l => l.wTranType == "RPT" && l.wRpt_ItemCode == "PointTransfer").ToList();
                }
            }
            //Sub report 02 - 調配積分
        }

        private void pageFooter_Format(object sender, EventArgs e) {
            //積分超額/餘額
            if (__sType == "PREVIEWV3") {
                foreach (var item in __SubDataDtlListV3) {
                    if (item.wRpt_ItemCode == "ExpRemain") {
                        //txtExpRemain_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtExpRemain_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtExpRemain_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtExpRemain_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtExpRemain_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtExpRemain_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtExpRemain_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtExpRemain_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtExpRemain_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtExpRemain_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtExpRemain_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtExpRemain_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtExpRemain_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtExpRemain_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtExpRemain_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtExpRemain_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExpRemain_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtExpRemain_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 OPEN CNY
                        txtExpRemain_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtExpRemain_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtExpRemain_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtExpRemain_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                }
            } else {
                foreach (var item in __SubRptDataDtlListV3) {
                    if (item.wRpt_ItemCode == "ExpRemain") {
                        //txtExpRemain_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        //txtExpRemain_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        //txtExpRemain_Macau_WynnShare_HKD.Value = item.wRpt_Macau_WynnShare_HKD;
                        //txtExpRemain_Macau_WynnShare_CNY.Value = item.wRpt_Macau_WynnShare_CNY;
                        //txtExpRemain_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        //txtExpRemain_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        //txtExpRemain_Viet_USD.Value = item.wRpt_Philip_PHP;
                        //txtExpRemain_Viet_HKD.Value = item.wRpt_Philip_HKD;
                        //txtExpRemain_Viet_VND.Value = item.wRpt_Philip_CNY;
                        //txtExpRemain_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        //txtExpRemain_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        //txtExpRemain_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        //txtExpRemain_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        //txtExpRemain_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        //txtExpRemain_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        //2023-03-06 OPEN VND
                        txtExpRemain_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExpRemain_Viet_USD.Value = item.wRpt_Viet_USD;
                        txtExpRemain_Viet_VND.Value = item.wRpt_Viet_VND;
                        //2024-07-10 OPEN CNY
                        txtExpRemain_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        //txtExpRemain_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        //txtExpRemain_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        //txtExpRemain_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                }
            }
            //Sub report 03  - 調配佣金
            AtRptSettleTranInstantV4_CommSub _subReport_Comm = new AtRptSettleTranInstantV4_CommSub();

            this.subReport3.Report = _subReport_Comm;

            _subReport_Comm.SetParam(__LangCode, __LangList);

            string[] _rpt_ItemCode = { "ExpRemainDedByComm", "BFExpDeductByComm" };
            if (__sType == "PREVIEWV3") {
                if (__SubDataDtlListV3.Where(l => l.wTranType == "PT" && _rpt_ItemCode.Contains(l.wRpt_ItemCode)).Any()) {
                    List<SetSettleInstantV3Result> _ptList = new List<SetSettleInstantV3Result>();

                    foreach (SetSettleInstantV3Result s in __SubDataDtlListV3.Where(l => l.wTranType == "PT" && _rpt_ItemCode.Contains(l.wRpt_ItemCode)).ToList()) {
                        _ptList.Add(new SetSettleInstantV3Result {
                            wPt_CurrCode = s.wPt_CurrCode,
                            wPt_FxRateDaily = s.wPt_FxRateDaily,
                            wPt_SettleCurrCode = s.wPt_SettleCurrCode,
                            wTranType = s.wTranType,
                            wRpt_Macau_Share_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_Share_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_WynnShare_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_WynnShare_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_NonShare_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" ? s.wPt_NonShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_NonShareSettleAmount : 0,
                            wRpt_Macau_NonShare_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" ? s.wPt_NonShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_NonShareSettleAmount : 0,
                            wRpt_Philip_PHP = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "PHP" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "PHP" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_HKD = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_CNY = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_TWD = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "TWD" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "TWD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_AUD = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "AUD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "AUD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_HKD = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_CNY = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Korea_KRW = s.wPt_LocationGrp == "kor01" && s.wPt_CurrCode == "KRW" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "kor01" && s.wPt_SettleCurrCode == "KRW" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Korea_CNY = s.wPt_LocationGrp == "kor01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "kor01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_HKD = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_USD = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "USD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "USD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_CNY = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_HKD = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_USD = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "USD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_VND = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "VND" ? s.wPt_ShareSettleAmount : 0,
                            //2024-07-10 OPEN CNY
                            wRpt_Viet_CNY = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0
                        });
                    }

                    this.subReport3.Report.DataSource = _ptList;
                } else {
                    this.subReport3.Report.DataSource = __SubDataDtlListV3.Where(l => l.wTranType == "RPP" && _rpt_ItemCode.Contains(l.wRpt_ItemCode)).ToList();
                }
            } else {
                if (__SubRptDataDtlListV3.Where(l => l.wTranType == "PT" && _rpt_ItemCode.Contains(l.wRpt_ItemCode)).Any()) {
                    List<GetSettleInstantPrintOutV3Result> _ptList = new List<GetSettleInstantPrintOutV3Result>();

                    foreach (GetSettleInstantPrintOutV3Result s in __SubRptDataDtlListV3.Where(l => l.wTranType == "PT" && _rpt_ItemCode.Contains(l.wRpt_ItemCode)).ToList()) {
                        _ptList.Add(new GetSettleInstantPrintOutV3Result {
                            wPt_CurrCode = s.wPt_CurrCode,
                            wPt_FxRateDaily = s.wPt_FxRateDaily,
                            wPt_SettleCurrCode = s.wPt_SettleCurrCode,
                            wTranType = s.wTranType,
                            wRpt_Macau_Share_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_Share_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" && s.wPt_IsWynnShare == 'N' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_WynnShare_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_WynnShare_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" && s.wPt_IsWynnShare == 'Y' ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Macau_NonShare_HKD = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "HKD" ? s.wPt_NonShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_NonShareSettleAmount : 0,
                            wRpt_Macau_NonShare_CNY = s.wPt_LocationGrp == "mac01" && s.wPt_CurrCode == "CNY" ? s.wPt_NonShareAmount : s.wPt_SettleLocationGrp == "mac01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_NonShareSettleAmount : 0,
                            wRpt_Philip_PHP = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "PHP" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "PHP" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_HKD = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_CNY = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Philip_TWD = (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_CurrCode == "TWD" ? s.wPt_ShareAmount : (s.wPt_LocationGrp == "philip01" || s.wPt_LocationGrp == "philip02") && s.wPt_SettleCurrCode == "TWD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_AUD = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "AUD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "AUD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_HKD = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Aust_CNY = s.wPt_LocationGrp == "aust01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "aust01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Korea_KRW = s.wPt_LocationGrp == "kor01" && s.wPt_CurrCode == "KRW" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "kor01" && s.wPt_SettleCurrCode == "KRW" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Korea_CNY = s.wPt_LocationGrp == "kor01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "kor01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_HKD = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "HKD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_USD = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "USD" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "USD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Camb_CNY = s.wPt_LocationGrp == "camb01" && s.wPt_CurrCode == "CNY" ? s.wPt_ShareAmount : s.wPt_SettleLocationGrp == "camb01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_HKD = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "HKD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_USD = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "USD" ? s.wPt_ShareSettleAmount : 0,
                            wRpt_Viet_VND = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "VND" ? s.wPt_ShareSettleAmount : 0,
                            //2024-07-10 OPEN CNY
                            wRpt_Viet_CNY = s.wPt_LocationGrp == "Viet01" && s.wPt_SettleCurrCode == "CNY" ? s.wPt_ShareSettleAmount : 0
                        });
                    }

                    this.subReport3.Report.DataSource = _ptList;
                } else {
                    this.subReport3.Report.DataSource = __SubRptDataDtlListV3.Where(l => l.wTranType == "RPT" && _rpt_ItemCode.Contains(l.wRpt_ItemCode)).ToList();
                }
            }
            //Sub report 03 - 調配佣金
        }
        //*//* wcf end*/
    }

    public class AtRptSettleTranInstantV4Dtl {

    }
}
