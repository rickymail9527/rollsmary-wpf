using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;

using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummary_V2.
    /// </summary>
    public partial class AtRptSalarySummary_V2_Foreign : DataDynamics.ActiveReports.ActiveReport {
        //*wcf start
        private List<GetRptMthEnd_V2Result> __SubDataList;
        private List<GetRptLangResult> __LangLst;
        private string __YearMth;
        private string __LangCode;
        public AtRptSalarySummary_V2_Foreign() {
            //
            // Required for Windows Form Designer support
            //

            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.2");
            float _top = float.Parse("0.1");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }

        public void SetParam(List<GetRptMthEnd_V2Result> _SubDatalst,string _YearMth,string _LangCode,List<GetRptLangResult> _LangLst) {
            __SubDataList = _SubDatalst;
            __YearMth = _YearMth;
            __LangCode = _LangCode;
            __LangLst = _LangLst;
        }

        private void detail_Format(object sender, EventArgs e) {
            CheckField(wS_Comm);
            CheckField(wS_Roll);
            CheckField(wC_Comm);
            CheckField(wC_Roll);
            CheckField(wTOTIOU_Comm);
            CheckField(wTOTIOU_Roll);
            CheckField(wDOWN_Comm);
            CheckField(wDOWN_Roll);
            CheckField(wBFDrink);
            CheckField(wCurTotDrink);
            CheckField(wCurTotExp);
            CheckField(wCurTotExp_Card);
            CheckField(wDrinkTotRemain);
            if (this.wDrinkTotRemain == null || this.wDrinkTotRemain.Text == null || string.IsNullOrEmpty(this.wDrinkTotRemain.Text)) {
                //this.tbDrinkGrp.Text = string.Empty;
                //this.tbDrinkGrp.Border.BottomStyle = BorderLineStyle.None;
                this.wDrinkTotRemain.Border.BottomStyle = BorderLineStyle.None;
            }
            else {
                //this.tbDrinkGrp.Border.BottomStyle = BorderLineStyle.Solid;
                this.wDrinkTotRemain.Border.BottomStyle = BorderLineStyle.Solid;
            }

        }

        private void reportFooter1_Format(object sender, EventArgs e) {

            CheckField(gwC_Roll);
            CheckField(gwS_Roll);
            CheckField(gwTOTIOU_Roll);
            CheckField(gwDOWN_Roll);
            CheckField(gwS_Comm);
            CheckField(gwTOTIOU_Comm);
            CheckField(gwC_Comm);
            CheckField(gwDOWN_Comm);
            CheckField(gwBFExp);
            CheckField(gwBFExpDeduct);
            CheckField(gwBFPenalty);
            CheckField(gwCommissionCutoff);
            CheckField(gwDrinkToCash);
            CheckField(gwExpRemain);
            CheckField(gwPenaltyDeduct);
            CheckField(gwCommissionCutoffHKD);

            this.gBFExpRemain.Value = (Convert.ToDouble(this.gwBFExp.Value) - (Convert.ToDouble(this.gwBFExpDeduct.Value)) * -1);
            this.gPenaltyRemain.Value = (Convert.ToDouble(this.gwBFPenalty.Value) - (Convert.ToDouble(this.gwPenaltyDeduct.Value)) * -1);
            CheckField(gBFExpRemain);
            CheckField(gPenaltyRemain);
            
            
            this.gTotRoll.OutputFormat = "#,###萬;-#,###萬";
            this.gGTotRoll.OutputFormat = "#,###萬;-#,###萬";
            if (Convert.ToDouble(this.gwC_Roll.Value) + Convert.ToDouble(this.gwS_Roll.Value) + Convert.ToDouble(this.gwTOTIOU_Roll.Value) > 9999) {
                this.gTotRoll.OutputFormat = "###億####萬;-###億####萬";
            }
            if (Convert.ToDouble(this.gwC_Roll.Value) + Convert.ToDouble(this.gwS_Roll.Value) + Convert.ToDouble(this.gwTOTIOU_Roll.Value) + Convert.ToDouble(this.gwDOWN_Roll.Value) > 9999) {
                this.gGTotRoll.OutputFormat = "###億####萬;-###億####萬";
            }
            this.gTotRoll.Value = (Convert.ToDouble(this.gwC_Roll.Value) + Convert.ToDouble(this.gwS_Roll.Value) + Convert.ToDouble(this.gwTOTIOU_Roll.Value));
            this.gGTotRoll.Value = (Convert.ToDouble(this.gwC_Roll.Value) + Convert.ToDouble(this.gwS_Roll.Value) + Convert.ToDouble(this.gwTOTIOU_Roll.Value) + Convert.ToDouble(this.gwDOWN_Roll.Value));
            CheckField(gTotRoll);
            CheckField(gGTotRoll);

            //this.gwCommissionCutoff.Value = (double)this.gwCommissionCutoff.Value;            
            if (this.Fields["wDrinkToCashRate"].Value != null) {
                this.lblDrinkToCashRate.Text = "(" + String.Format(Lang.txtCashToDrinkRate, Convert.ToDouble(this.Fields["wDrinkToCashRate"].Value).ToString(ConstantString.STR_AMT_FORMAT)) + ")";
            }
            else {
                this.lblDrinkToCashRate.Text = "";
            }
        }

        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
                txb.Text = string.Empty;
            }
            else {
                if (_text.Contains("-")) {
                    txb.ForeColor = Color.Red;
                }
                else {
                    txb.ForeColor = Color.Black;
                }
            }
        }
         //*//* wcf end*/

        private void pageHeader_Format(object sender, EventArgs e) {
            txtTitleName.Text = GetRptTranslatedCode(__LangCode, "txtTitleName", "", txtTitleName.Text);
            txtNo.Text = GetRptTranslatedCode(__LangCode, "txtNo", ":", txtNo.Text);
            txtFullName.Text = GetRptTranslatedCode(__LangCode, "txtFullName", ":", txtFullName.Text);
            lblPrintedSite.Text = GetRptTranslatedCode(__LangCode, "txtPrintLocation", ":", lblPrintedSite.Text);
            lblClubName.Text = GetRptTranslatedCode(__LangCode, "txtClubName", ":", lblClubName.Text);
            lblUpdBy.Text = GetRptTranslatedCode(__LangCode, "txtUpdBy", ":", lblUpdBy.Text);
            lblPrintDate.Text = GetRptTranslatedCode(__LangCode, "txtPrintDate", ":", lblPrintDate.Text);
            txtC_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollC", "", txtC_Roll.Text);
            txtC_Comm.Text = GetRptTranslatedCode(__LangCode, "txtC_Comm", "", txtC_Comm.Text);
            txtS_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollS", "", txtS_Roll.Text);
            txtS_Comm.Text = GetRptTranslatedCode(__LangCode, "txtS_Comm", "", txtS_Comm.Text);
            txtI_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollI", "", txtI_Roll.Text);
            txtI_Comm.Text = GetRptTranslatedCode(__LangCode, "txtI_Comm", "", txtI_Comm.Text);
            txtDn_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollDn", "", txtDn_Roll.Text);
            txtDn_Comm.Text = GetRptTranslatedCode(__LangCode, "txtDiffIncome", "", txtDn_Comm.Text);
            txtCurTotDrink.Text = GetRptTranslatedCode(__LangCode, "txtAvailDrink", "", txtCurTotDrink.Text);
            txtBFDrink.Text = GetRptTranslatedCode(__LangCode, "txtBFDrink", "", txtBFDrink.Text);
            txtCurTotExp.Text = GetRptTranslatedCode(__LangCode, "txtExpense", "", txtCurTotExp.Text);
            txtCurTotExp_Card.Text = GetRptTranslatedCode(__LangCode, "txtCardExpense", "", txtCurTotExp_Card.Text);
            txtDrinkTotRemain.Text = GetRptTranslatedCode(__LangCode, "txtDrinkBal", "", txtDrinkTotRemain.Text);
            lblTotal.Text = GetRptTranslatedCode(__LangCode, "txtTotal", "", lblTotal.Text);
            txtAgentRolling.Text = GetRptTranslatedCode(__LangCode, "txtAgentTotalRolling", ":", txtAgentRolling.Text);
            txtShareAllRolling.Text = GetRptTranslatedCode(__LangCode, "txtLineTotalRolling", txtShareAllRolling.Text);
            lblBFExp.Text = GetRptTranslatedCode(__LangCode, "txtAccExp", ":", lblBFExp.Text);
            lblBFPenalty.Text = GetRptTranslatedCode(__LangCode, "txtAccOverdueInterest", ":", lblBFPenalty.Text);
            lblBFExpDeduct.Text = GetRptTranslatedCode(__LangCode, "txtCommDeductExp", ":", lblBFExpDeduct.Text);
            lblPenaltyDeduct.Text = GetRptTranslatedCode(__LangCode, "txtCommDeductExpireInt", ":", lblPenaltyDeduct.Text);
            txtExpRemain.Text = GetRptTranslatedCode(__LangCode, "txtAccDrinkOverUse", ":", txtExpRemain.Text);
            lblDrinkToCash.Text = GetRptTranslatedCode(__LangCode, "txtDrinkToCash", ":", lblDrinkToCash.Text);
            txtBalance.Text = GetRptTranslatedCode(__LangCode, "txtBalance", ":", txtBalance.Text);
            txtBal.Text = GetRptTranslatedCode(__LangCode, "txtBalance", ":", txtBal.Text);
            txtCustomerSignature.Text = GetRptTranslatedCode(__LangCode, "txtCustomerSignature", ":", txtCustomerSignature.Text);
            lblTotComm.Text = GetRptTranslatedCode(__LangCode, "txtReceivable", "", lblTotComm.Text);
            lblSymbolPaid.Text = GetRptTranslatedCode(__LangCode, "txtPayable", "", lblSymbolPaid.Text);
            txtMacauDrinkTransfer.Text = GetRptTranslatedCode(__LangCode, "txtMacauDrinkTransfer", "", txtMacauDrinkTransfer.Text);
        }
        private string GetRptTranslatedCode(string pLang, string pFieldName, string pAddIn = "", string pDefaultValue = "", string pType = "GLOBAL") {
            string _rtn = string.Empty;
            _rtn = pDefaultValue;
            if (__LangLst.Count() > 0) {
                if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).FirstOrDefault().wValue;
                    _rtn += pAddIn;
                }
                else if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").FirstOrDefault().wValue;
                    _rtn += pAddIn;
                }
            }
            return _rtn;
        }

        private void reportHeader1_Format(object sender, EventArgs e) {
            txtTitleName.Text = GetRptTranslatedCode(__LangCode, "txtTitleName", "", txtTitleName.Text, "rSalarySummary");

            if (__LangCode.ToString() == "zh-TW" || __LangCode.ToString() == "ja-JP" || __LangCode.ToString() == "ko-KR") {
                txtTitleName.Text = txtTitleName.Text.Replace("<wYear>", __YearMth.Substring(0, 4));
                txtTitleName.Text = txtTitleName.Text.Replace("<wMonth>", __YearMth.Substring(4, 2));
            }
            else {
                DateTime _sDate = DateTime.ParseExact(__YearMth.Substring(0, 4) + "-" + __YearMth.Substring(4, 2) + "-01", ConstantString.STR_DATE,
                               System.Globalization.CultureInfo.InvariantCulture);
                string _sYearMth = _sDate.ToString("MMMM, yyyy", System.Globalization.CultureInfo.CreateSpecificCulture("en-US"));
                txtTitleName.Text = txtTitleName.Text.Replace("<MMM-YYYY>", _sYearMth);
            }
        }
    }
}
