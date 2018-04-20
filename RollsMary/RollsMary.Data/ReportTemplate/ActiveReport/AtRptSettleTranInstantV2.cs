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
    public partial class AtRptSettleTranInstantV2 : DataDynamics.ActiveReports.ActiveReport {//*wcf start
        private List<SetSettleInstantResult> __SubDataList;
        private List<SetSettleInstantV2Result> __SubDataListV2;
        private List<SetSettleInstantV2Result> __SubDataDtlListV2;
        private List<GetSettleInstantPrintOutV2Result> __SubRptDataListV2;
        private List<GetSettleInstantPrintOutV2Result> __SubRptDataDtlListV2;
        private List<GetRptLangResult> __LangList;
        private List<GetLookUpLangResult> __LookUpLangList;
        private string __LangCode = "zh-TW";
        private string __sType = "";
        private string __compGrpName = "";
        private string __YearMth = "";

        public AtRptSettleTranInstantV2() {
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
        public void SetParam(List<SetSettleInstantV2Result> _SubDatalstV2, List<SetSettleInstantV2Result> _SubDataDtllstV2, List<GetRptLangResult> _LangList, string pLangCode, List<GetLookUpLangResult> _LookUpLangList, string pCompGrpName, string pYearMth) {
            __SubDataListV2 = _SubDatalstV2;
            __SubDataDtlListV2 = _SubDataDtllstV2;
            __sType = "PREVIEWV2";
            __LangList = _LangList;
            __LangCode = pLangCode;
            __LookUpLangList = _LookUpLangList;
            __compGrpName = pCompGrpName;
            __YearMth = pYearMth;
            BindingLangList();
        }
        public void SetRptParam(List<GetSettleInstantPrintOutV2Result> _SubRptDatalstV2, List<GetSettleInstantPrintOutV2Result> _SubRptDataDtllstV2, List<GetRptLangResult> _LangList, string pLangCode, List<GetLookUpLangResult> _LookUpLangList, string pCompGrpName, string pYearMth) {
            __SubRptDataListV2 = _SubRptDatalstV2;
            __SubRptDataDtlListV2 = _SubRptDataDtllstV2;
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
            lblMI_Roll.Text = __LangList.Where(w => w.wFieldName == "txtMI_Roll").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblMI_Comm.Text = __LangList.Where(w => w.wFieldName == "txtMI_Comm").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblTotalRoll.Text = __LangList.Where(w => w.wFieldName == "txtTotalRoll").Select(s => s.wValue).FirstOrDefault() ?? "";
            lblTotalComm.Text = __LangList.Where(w => w.wFieldName == "txtTotalComm").Select(s => s.wValue).FirstOrDefault() ?? "";

            //Footer
            txtMacau.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "macau").Select(s => s.wTitle).FirstOrDefault() ?? "";
            txtPhilippines.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "philippines").Select(s => s.wTitle).FirstOrDefault() ?? "";
            txtAustralia.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "australia").Select(s => s.wTitle).FirstOrDefault() ?? "";
            txtKorea.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "korea").Select(s => s.wTitle).FirstOrDefault() ?? "";
            txtVietnam.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "vietnam").Select(s => s.wTitle).FirstOrDefault() ?? "";
            txtCambodia.Text = __LookUpLangList.Where(w => w.wType == "TT_LOCATION" && w.wCode == "cambodia").Select(s => s.wTitle).FirstOrDefault() ?? "";
            txtMacau_Share.Text = __LangList.Where(w => w.wFieldName == "txtShare").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtMacau_NonShare.Text = __LangList.Where(w => w.wFieldName == "txtNonShare").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBFDrinkTeleBetPoint.Text = __LangList.Where(w => w.wFieldName == "txtBFDrinkTeleBetPoint").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBFDrinkMthIntPoint.Text = __LangList.Where(w => w.wFieldName == "txtBFDrinkMthIntPoint").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBFDrink.Text = __LangList.Where(w => w.wFieldName == "txtBFDrink").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCurDrink.Text = __LangList.Where(w => w.wFieldName == "txtCurDrink").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBFExp.Text = __LangList.Where(w => w.wFieldName == "txtBFExp").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtBFExpCard.Text = __LangList.Where(w => w.wFieldName == "txtBFExpCard").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExp.Text = __LangList.Where(w => w.wFieldName == "txtExp").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExpCard.Text = __LangList.Where(w => w.wFieldName == "txtExpCard").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtPointTransfer.Text = __LangList.Where(w => w.wFieldName == "txtPointTransfer").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExpRemain.Text = __LangList.Where(w => w.wFieldName == "txtExpRemain").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExpRemainDedByComm.Text = __LangList.Where(w => w.wFieldName == "txtExpRemainDedByComm").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtRemark.Text = __LangList.Where(w => w.wFieldName == "txtRemark_Instant").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCustomerSign.Text = __LangList.Where(w => w.wFieldName == "txtCustomerSignature").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCommissionCutOff.Text = __LangList.Where(w => w.wFieldName == "txtCommissionCutOff").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCurrRateList.Text = __LangList.Where(w => w.wFieldName == "txtCurrRateList").Select(s => s.wValue).FirstOrDefault() ?? "";
        }
        private void detail_Format(object sender, EventArgs e) {
            wCompCName.Text = __LookUpLangList.Where(w => w.wType == "TT_CAGE" && w.wCode == wCageCodeIn.Text).Select(s => s.wTitle).FirstOrDefault();
            CheckField(wC_Roll);
            CheckField(wMI_Roll);
            CheckField(w_TotalRoll);
            if (wC_Roll.Text != "")
                wC_Roll.Text = wC_Roll.Text + __LangList.Where(w => w.wFieldName == "txt10K").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (wMI_Roll.Text != "")
                wMI_Roll.Text = wMI_Roll.Text + __LangList.Where(w => w.wFieldName == "txt10K").Select(s => s.wValue).FirstOrDefault() ?? "";
            if (w_TotalRoll.Text != "")
                w_TotalRoll.Text = w_TotalRoll.Text + __LangList.Where(w => w.wFieldName == "txt10K").Select(s => s.wValue).FirstOrDefault() ?? "";

            CheckField(wC_Comm);

            CheckField(wMI_Comm);

            CheckField(wCommission);
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            string _expRemark = "*包含卡消費";
            string _expRemark_1 = "1. 卡消費:積分需以8折找卡消費.";
            string _expRemark_2 = "2. 調配佣金: 在消費額大於積分時, 以佣金扣減餘下之消費.";
            string _expRemark_3 = "3. 調配積分: 在消費額大於積分時, 以其他通用幣值積分扣減餘下之消費.";


            if (__sType == "PREVIEW") {
                foreach (var item in __SubDataList) {
                    gwBFExp.Value = item.wBFExp;
                    gwBFExpDeduct.Value = item.wBFExpDeduct;
                    gwCommissionCutoff.Value = item.wCommissionCutoff;
                    gwDrinkToCash.Value = item.wDrinkToCash;
                    gwExpRemain.Value = item.wExpRemain;
                    gwBFPenalty.Value = item.wBFPenalty;
                    gwPenaltyDeduct.Value = item.wPenaltyDeduct;
                    gwC_Comm.Value = item.wC_Comm;
                    txtRollDtl_Display.Value = item.wRollDtl_Display;
                    txtCommDtl_Display.Value = item.wCommDtl_Display;
                }

            } else if (__sType == "PREVIEWV2") {
                foreach (var item in __SubDataListV2) {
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
                    txtRollDtl_Display.Value = item.wRollDtl_Display;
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
                foreach (var item in __SubDataDtlListV2) {
                    if (item.wRpt_ItemCode == "BFDrinkTeleBetPoint") {
                        txtBFDrinkTeleBetPoint_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtBFDrinkTeleBetPoint_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtBFDrinkTeleBetPoint_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtBFDrinkTeleBetPoint_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtBFDrinkTeleBetPoint_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtBFDrinkTeleBetPoint_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtBFDrinkTeleBetPoint_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtBFDrinkTeleBetPoint_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtBFDrinkTeleBetPoint_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtBFDrinkTeleBetPoint_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtBFDrinkTeleBetPoint_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtBFDrinkTeleBetPoint_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtBFDrinkTeleBetPoint_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtBFDrinkTeleBetPoint_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFDrinkTeleBetPoint_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtBFDrinkTeleBetPoint_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtBFDrinkTeleBetPoint_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtBFDrinkTeleBetPoint_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "BFDrinkMthIntPoint") {
                        txtBFDrinkMthIntPoint_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtBFDrinkMthIntPoint_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtBFDrinkMthIntPoint_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtBFDrinkMthIntPoint_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtBFDrinkMthIntPoint_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtBFDrinkMthIntPoint_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtBFDrinkMthIntPoint_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtBFDrinkMthIntPoint_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtBFDrinkMthIntPoint_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtBFDrinkMthIntPoint_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtBFDrinkMthIntPoint_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtBFDrinkMthIntPoint_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtBFDrinkMthIntPoint_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtBFDrinkMthIntPoint_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFDrinkMthIntPoint_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtBFDrinkMthIntPoint_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtBFDrinkMthIntPoint_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtBFDrinkMthIntPoint_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "BFDrink") {
                        txtBFDrink_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtBFDrink_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtBFDrink_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtBFDrink_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtBFDrink_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtBFDrink_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtBFDrink_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtBFDrink_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtBFDrink_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtBFDrink_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtBFDrink_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtBFDrink_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtBFDrink_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtBFDrink_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFDrink_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtBFDrink_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtBFDrink_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtBFDrink_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "CurDrink") {
                        txtCurDrink_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtCurDrink_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtCurDrink_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtCurDrink_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtCurDrink_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtCurDrink_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtCurDrink_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtCurDrink_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtCurDrink_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtCurDrink_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtCurDrink_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtCurDrink_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtCurDrink_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtCurDrink_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtCurDrink_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtCurDrink_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtCurDrink_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtCurDrink_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "BFExp") {
                        txtBFExp_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtBFExp_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtBFExp_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtBFExp_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtBFExp_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtBFExp_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtBFExp_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtBFExp_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtBFExp_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtBFExp_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtBFExp_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtBFExp_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtBFExp_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtBFExp_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFExp_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtBFExp_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtBFExp_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtBFExp_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "BFExpCard") {
                        txtBFExpCard_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtBFExpCard_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtBFExpCard_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtBFExpCard_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtBFExpCard_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtBFExpCard_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtBFExpCard_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtBFExpCard_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtBFExpCard_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtBFExpCard_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtBFExpCard_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtBFExpCard_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtBFExpCard_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtBFExpCard_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFExpCard_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtBFExpCard_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtBFExpCard_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtBFExpCard_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "Exp") {
                        txtExp_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtExp_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtExp_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtExp_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtExp_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtExp_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtExp_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtExp_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtExp_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtExp_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtExp_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtExp_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtExp_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtExp_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExp_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtExp_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtExp_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtExp_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "ExpCard") {
                        txtExpCard_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtExpCard_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtExpCard_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtExpCard_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtExpCard_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtExpCard_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtExpCard_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtExpCard_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtExpCard_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtExpCard_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtExpCard_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtExpCard_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtExpCard_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtExpCard_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExpCard_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtExpCard_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtExpCard_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtExpCard_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "PointTransfer") {
                        txtPointTransfer_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtPointTransfer_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtPointTransfer_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtPointTransfer_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtPointTransfer_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtPointTransfer_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtPointTransfer_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtPointTransfer_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtPointTransfer_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtPointTransfer_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtPointTransfer_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtPointTransfer_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtPointTransfer_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtPointTransfer_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtPointTransfer_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtPointTransfer_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtPointTransfer_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtPointTransfer_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "ExpRemain") {
                        txtExpRemain_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtExpRemain_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtExpRemain_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtExpRemain_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtExpRemain_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtExpRemain_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtExpRemain_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtExpRemain_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtExpRemain_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtExpRemain_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtExpRemain_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtExpRemain_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtExpRemain_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtExpRemain_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExpRemain_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtExpRemain_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtExpRemain_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtExpRemain_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "ExpRemainDedByComm") {
                        txtExpRemainDedByComm_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtExpRemainDedByComm_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtExpRemainDedByComm_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtExpRemainDedByComm_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtExpRemainDedByComm_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtExpRemainDedByComm_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtExpRemainDedByComm_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtExpRemainDedByComm_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtExpRemainDedByComm_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtExpRemainDedByComm_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtExpRemainDedByComm_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtExpRemainDedByComm_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtExpRemainDedByComm_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtExpRemainDedByComm_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExpRemainDedByComm_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtExpRemainDedByComm_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtExpRemainDedByComm_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtExpRemainDedByComm_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                }

            } else {
                foreach (var item in __SubRptDataListV2) {
                    /*gwBFExp.Value = item.wBFExp;
                    gwBFExpDeduct.Value = item.wBFExpDeduct;
                    gwCommissionCutoff.Value = item.wCommissionCutoff;
                    gwDrinkToCash.Value = item.wDrinkToCash;
                    gwExpRemain.Value = item.wExpRemain;
                    gwBFPenalty.Value = item.wBFPenalty;
                    gwPenaltyDeduct.Value = item.wPenaltyDeduct;
                    gwC_Comm.Value = item.wC_Comm;
                    */
                    txtRollDtl_Display.Value = item.wRollDtl_Display;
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
                foreach (var item in __SubRptDataDtlListV2) {
                    if (item.wRpt_ItemCode == "BFDrinkTeleBetPoint") {
                        txtBFDrinkTeleBetPoint_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtBFDrinkTeleBetPoint_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtBFDrinkTeleBetPoint_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtBFDrinkTeleBetPoint_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtBFDrinkTeleBetPoint_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtBFDrinkTeleBetPoint_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtBFDrinkTeleBetPoint_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtBFDrinkTeleBetPoint_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtBFDrinkTeleBetPoint_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtBFDrinkTeleBetPoint_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtBFDrinkTeleBetPoint_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtBFDrinkTeleBetPoint_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtBFDrinkTeleBetPoint_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtBFDrinkTeleBetPoint_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFDrinkTeleBetPoint_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtBFDrinkTeleBetPoint_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtBFDrinkTeleBetPoint_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtBFDrinkTeleBetPoint_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "BFDrinkMthIntPoint") {
                        txtBFDrinkMthIntPoint_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtBFDrinkMthIntPoint_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtBFDrinkMthIntPoint_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtBFDrinkMthIntPoint_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtBFDrinkMthIntPoint_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtBFDrinkMthIntPoint_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtBFDrinkMthIntPoint_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtBFDrinkMthIntPoint_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtBFDrinkMthIntPoint_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtBFDrinkMthIntPoint_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtBFDrinkMthIntPoint_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtBFDrinkMthIntPoint_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtBFDrinkMthIntPoint_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtBFDrinkMthIntPoint_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFDrinkMthIntPoint_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtBFDrinkMthIntPoint_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtBFDrinkMthIntPoint_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtBFDrinkMthIntPoint_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "BFDrink") {
                        txtBFDrink_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtBFDrink_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtBFDrink_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtBFDrink_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtBFDrink_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtBFDrink_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtBFDrink_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtBFDrink_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtBFDrink_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtBFDrink_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtBFDrink_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtBFDrink_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtBFDrink_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtBFDrink_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFDrink_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtBFDrink_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtBFDrink_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtBFDrink_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "CurDrink") {
                        txtCurDrink_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtCurDrink_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtCurDrink_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtCurDrink_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtCurDrink_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtCurDrink_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtCurDrink_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtCurDrink_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtCurDrink_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtCurDrink_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtCurDrink_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtCurDrink_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtCurDrink_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtCurDrink_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtCurDrink_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtCurDrink_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtCurDrink_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtCurDrink_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "BFExp") {
                        txtBFExp_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtBFExp_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtBFExp_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtBFExp_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtBFExp_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtBFExp_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtBFExp_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtBFExp_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtBFExp_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtBFExp_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtBFExp_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtBFExp_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtBFExp_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtBFExp_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFExp_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtBFExp_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtBFExp_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtBFExp_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "BFExpCard") {
                        txtBFExpCard_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtBFExpCard_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtBFExpCard_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtBFExpCard_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtBFExpCard_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtBFExpCard_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtBFExpCard_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtBFExpCard_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtBFExpCard_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtBFExpCard_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtBFExpCard_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtBFExpCard_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtBFExpCard_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtBFExpCard_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtBFExpCard_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtBFExpCard_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtBFExpCard_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtBFExpCard_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "Exp") {
                        txtExp_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtExp_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtExp_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtExp_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtExp_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtExp_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtExp_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtExp_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtExp_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtExp_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtExp_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtExp_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtExp_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtExp_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExp_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtExp_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtExp_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtExp_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "ExpCard") {
                        txtExpCard_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtExpCard_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtExpCard_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtExpCard_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtExpCard_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtExpCard_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtExpCard_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtExpCard_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtExpCard_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtExpCard_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtExpCard_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtExpCard_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtExpCard_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtExpCard_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExpCard_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtExpCard_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtExpCard_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtExpCard_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "PointTransfer") {
                        txtPointTransfer_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtPointTransfer_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtPointTransfer_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtPointTransfer_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtPointTransfer_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtPointTransfer_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtPointTransfer_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtPointTransfer_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtPointTransfer_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtPointTransfer_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtPointTransfer_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtPointTransfer_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtPointTransfer_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtPointTransfer_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtPointTransfer_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtPointTransfer_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtPointTransfer_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtPointTransfer_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "ExpRemain") {
                        txtExpRemain_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtExpRemain_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtExpRemain_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtExpRemain_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtExpRemain_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtExpRemain_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtExpRemain_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtExpRemain_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtExpRemain_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtExpRemain_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtExpRemain_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtExpRemain_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtExpRemain_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtExpRemain_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExpRemain_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtExpRemain_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtExpRemain_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtExpRemain_Camb_USD.Value = item.wRpt_Camb_USD;
                    } else if (item.wRpt_ItemCode == "ExpRemainDedByComm") {
                        txtExpRemainDedByComm_Macau_Share_HKD.Value = item.wRpt_Macau_Share_HKD;
                        txtExpRemainDedByComm_Macau_Share_CNY.Value = item.wRpt_Macau_Share_CNY;
                        txtExpRemainDedByComm_Macau_NonShare_HKD.Value = item.wRpt_Macau_NonShare_HKD;
                        txtExpRemainDedByComm_Macau_NonShare_CNY.Value = item.wRpt_Macau_NonShare_CNY;
                        txtExpRemainDedByComm_Philip_PHP.Value = item.wRpt_Philip_PHP;
                        txtExpRemainDedByComm_Philip_HKD.Value = item.wRpt_Philip_HKD;
                        txtExpRemainDedByComm_Philip_CNY.Value = item.wRpt_Philip_CNY;
                        txtExpRemainDedByComm_Philip_TWD.Value = item.wRpt_Philip_TWD;
                        txtExpRemainDedByComm_Aust_AUD.Value = item.wRpt_Aust_AUD;
                        txtExpRemainDedByComm_Aust_HKD.Value = item.wRpt_Aust_HKD;
                        txtExpRemainDedByComm_Aust_CNY.Value = item.wRpt_Aust_CNY;
                        txtExpRemainDedByComm_Korea_KRW.Value = item.wRpt_Korea_KRW;
                        txtExpRemainDedByComm_Korea_CNY.Value = item.wRpt_Korea_CNY;
                        txtExpRemainDedByComm_Viet_HKD.Value = item.wRpt_Viet_HKD;
                        txtExpRemainDedByComm_Viet_CNY.Value = item.wRpt_Viet_CNY;
                        txtExpRemainDedByComm_Camb_HKD.Value = item.wRpt_Camb_HKD;
                        txtExpRemainDedByComm_Camb_CNY.Value = item.wRpt_Camb_CNY;
                        txtExpRemainDedByComm_Camb_USD.Value = item.wRpt_Camb_USD;
                    }
                }

            }
            CheckField(gwBFExp);
            CheckField(gwBFExpDeduct);
            CheckField(gwBFPenalty);
            CheckField(gwCommissionCutoff);
            CheckField(gwDrinkToCash);
            CheckField(gwExpRemain);
            CheckField(gwPenaltyDeduct);
            CheckField(gwC_Comm);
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
        //*//* wcf end*/
    }
}
