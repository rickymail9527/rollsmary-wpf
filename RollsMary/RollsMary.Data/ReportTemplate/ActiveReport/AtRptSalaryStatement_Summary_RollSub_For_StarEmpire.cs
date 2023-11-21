using System;
using System.Drawing;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Resources;
using DataDynamics.ActiveReports.DataSources;
using DataDynamics.ActiveReports;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummaryLocalComplex.
    /// </summary>
    public partial class AtRptSalaryStatement_Summary_RollSub_For_StarEmpire : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptLangResult> __RollLangList;
        private string __LangCode = "zh-TW";

        public AtRptSalaryStatement_Summary_RollSub_For_StarEmpire() {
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

        public void SetParam(List<GetRptLangResult> _RollLangList, string _LangCode) {
            __RollLangList = _RollLangList;
            __LangCode = _LangCode;

            if (__LangCode == "en-GB") {
                txtTotalCount.DataField = "=\"Total rolling account in this Month: \" + param:pRollAgentCount";
            }
            else if (__LangCode == "ko-KR") {
                txtTotalCount.DataField = "=\"금월 전체 롤링 계정수: \" + param:pRollAgentCount";
            }
            else if (__LangCode == "ja-JP") {
                txtTotalCount.DataField = "=\"今月の全ライン総ローリング数： \" + param:pRollAgentCount";
            }
            else if (__LangCode == "th-TH") {
                txtTotalCount.DataField = "=\"จำนวนลูกค้าชิปเปลี่ยนสายทั้งหมดเดือนนี้ต่อราย： \" + param:pRollAgentCount";
            }
            else {
                txtTotalCount.DataField = "=\"本月全線轉碼戶口數: \" + param:pRollAgentCount";
            }


            //Change OutputFormat by LangCode 
            ChangeOutputFormat(wAgentAll_RollOrg);
            ChangeOutputFormat(wDnAgentAll_RollOrg);
            ChangeOutputFormat(wAllAgent_RollOrg);
            ChangeOutputFormat(wTotAgentAll_RollOrg);
            ChangeOutputFormat(wTotDnAgentAll_RollOrg);
            ChangeOutputFormat(wTotAllAgent_RollOrg);

            BindingLangList();
        }

        private void BindingLangList() {
            txtTotalAmount.Text = __RollLangList.Where(w => w.wFieldName == "txtTotalAmount").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtOriginalCurrency.Text = __RollLangList.Where(w => w.wFieldName == "txtOriginalCurrency").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtThisAccount.Text = __RollLangList.Where(w => w.wFieldName == "txtThisAccount").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtSubAgent.Text = __RollLangList.Where(w => w.wFieldName == "txtSubAgent").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtOverall.Text = __RollLangList.Where(w => w.wFieldName == "txtOverall").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalRollingInHKD.Text = __RollLangList.Where(w => w.wFieldName == "txtTotalRollingInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";

        }

        private void ChangeOutputFormat(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            if (__LangCode == "en-GB") {
                txb.OutputFormat = "#,##0(TenK);-#,##0(TenK)";
            }
            else if (__LangCode == "ko-KR") {
                txb.OutputFormat = "#,##0(만);-#,##0(만)";
            }
            else if (__LangCode == "ja-JP") {
                txb.OutputFormat = "#,##0(万);-#,##0(万)";
            }
            else if (__LangCode == "th-TH") {
                txb.OutputFormat = "#,##0(หมื่น);-#,##0(หมื่น)";
            }
        }

        private void detail_Format(object sender, EventArgs e) {
            CheckField(wDnAgentAll_RollOrg);
            CheckField(wAgentAll_RollOrg);
            CheckField(wAllAgent_RollOrg);
            //CheckField(wAgentAll_CommOrg);
            //CheckField(wAllAgent_CommOrg);
            //CheckField(wDnAgentAll_CommOrg);
            //CheckField(wCurTotExp);
            //CheckField(wCurTotExp_Card);
            //CheckField(wDrinkTotRemain);
            //if (this.wDrinkTotRemain == null || this.wDrinkTotRemain.Text == null || string.IsNullOrEmpty(this.wDrinkTotRemain.Text)) {
            //    this.tbDrinkGrp.Text = string.Empty;
            //    this.tbDrinkGrp.Border.BottomStyle = BorderLineStyle.None;
            //    this.wDrinkTotRemain.Border.BottomStyle = BorderLineStyle.None;
            //} else {
            //    this.tbDrinkGrp.Border.BottomStyle = BorderLineStyle.Solid;
            //    this.wDrinkTotRemain.Border.BottomStyle = BorderLineStyle.Solid;
            //}

        }

        private void reportFooter1_Format(object sender, EventArgs e) {

            //CheckField(gwC_Roll);
            //CheckField(gwS_Roll);
            //CheckField(gwTOTIOU_Roll);
            //CheckField(gwDOWN_Roll);
            //CheckField(gwS_Comm);
            //CheckField(gwTOTIOU_Comm);
            //CheckField(gwC_Comm);
            //CheckField(gwDOWN_Comm);
            //CheckField(gwBFExp);
            //CheckField(gwBFExpDeduct);
            //CheckField(gwBFPenalty);
            //CheckField(gwCommissionCutoff);
            //CheckField(gwDrinkToCash);
            //CheckField(gwExpRemain);
            //CheckField(gwPenaltyDeduct);


            //this.gBFExpRemain.Value = ((double)this.gwBFExp.Value - ((double)this.gwBFExpDeduct.Value) * -1);
            //this.gPenaltyRemain.Value = ((double)this.gwBFPenalty.Value - ((double)this.gwPenaltyDeduct.Value) * -1);
            //CheckField(gBFExpRemain);
            //CheckField(gPenaltyRemain);


            //this.gTotRoll.OutputFormat = "#,###萬;-#,###萬";
            //this.gGTotRoll.OutputFormat = "#,###萬;-#,###萬";
            //if ((double)this.gwC_Roll.Value + (double)this.gwS_Roll.Value + (double)this.gwTOTIOU_Roll.Value > 9999) {
            //    this.gTotRoll.OutputFormat = "###億####萬;-###億####萬";
            //}
            //if ((double)this.gwC_Roll.Value + (double)this.gwS_Roll.Value + (double)this.gwTOTIOU_Roll.Value + (double)this.gwDOWN_Roll.Value > 9999) {
            //    this.gGTotRoll.OutputFormat = "###億####萬;-###億####萬";
            //}
            //this.gTotRoll.Value = ((double)this.gwC_Roll.Value + (double)this.gwS_Roll.Value + (double)this.gwTOTIOU_Roll.Value);
            //this.gGTotRoll.Value = ((double)this.gwC_Roll.Value + (double)this.gwS_Roll.Value + (double)this.gwTOTIOU_Roll.Value + (double)this.gwDOWN_Roll.Value);
            //CheckField(gTotRoll);
            //CheckField(gGTotRoll);

            ////this.gwCommissionCutoff.Value = (double)this.gwCommissionCutoff.Value;            
            //if (this.Fields["wDrinkToCashRate"].Value != null) {
            //    this.lblDrinkToCashRate.Text = "(" + String.Format(Lang.txtCashToDrinkRate, Convert.ToDouble(this.Fields["wDrinkToCashRate"].Value).ToString("#,##0.####")) + ")";
            //} else {
            //    this.lblDrinkToCashRate.Text = "";
            //}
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

        private void pageHeader_Format(object sender, EventArgs e) {


        }
        /*
        private string GetRptTranslatedCode(string pLang, string pFieldName, string pAddIn = "", string pDefaultValue = "", string pType = "GLOBAL") {
            string _rtn = string.Empty;
            _rtn = pDefaultValue;
            if (__LangLst.Count() > 0) {
                if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).FirstOrDefault().wValue;
                    _rtn += pAddIn;
                } else if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").FirstOrDefault().wValue;
                    _rtn += pAddIn;
                }
            }
            return _rtn;
        }
        */

        private void reportHeader1_Format(object sender, EventArgs e) {
            // txtTitleName.Text = GetRptTranslatedCode(__LangCode, "txtTitleName", "", txtTitleName.Text, "rSalarySummary");
            //txtTitleName.Text = __LangDict["txtTitleName"];
            //if (__LangCode.ToString() == "zh-TW" || __LangCode.ToString() == "ja-JP" || __LangCode.ToString() == "ko-KR") {
            //    txtTitleName.Text = txtTitleName.Text.Replace("<wYear>", __YearMth.Substring(0, 4));
            //    txtTitleName.Text = txtTitleName.Text.Replace("<wMonth>", __YearMth.Substring(4, 2));
            //} else {
            //    DateTime _sDate = DateTime.ParseExact(__YearMth.Substring(0, 4) + "-" + __YearMth.Substring(4, 2) + "-01", ConstantString.STR_DATE,
            //                   System.Globalization.CultureInfo.InvariantCulture);
            //    string _sYearMth = _sDate.ToString("MMMM, yyyy", System.Globalization.CultureInfo.CreateSpecificCulture("en-US"));
            //    txtTitleName.Text = txtTitleName.Text.Replace("<MMM-YYYY>", _sYearMth);
            //}
        }

        private void groupHeader2_Format(object sender, EventArgs e) {
            /*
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
            txtTitleName.Text = __LangDict["txtTitleName"];
            txtNo.Text = __LangDict["txtNo"]+":";
            txtFullName.Text = __LangDict["txtFullName"] + ":";
            lblPrintedSite.Text = __LangDict["txtPrintLocation"]+":";
            lblClubName.Text = __LangDict["txtClubName"] + ":";
            lblUpdBy.Text = __LangDict["txtUpdBy"] + ":";
            lblPrintDate.Text = __LangDict["txtPrintDate"] + ":";
            txtC_Roll.Text = __LangDict["txtRollC"];
            txtC_Comm.Text = __LangDict["txtC_Comm"];
            txtS_Roll.Text = __LangDict["txtRollS"];
            txtS_Comm.Text = __LangDict["txtS_Comm"];
            txtI_Roll.Text = __LangDict["txtRollI"];
            txtI_Comm.Text = __LangDict["txtI_Comm"];
            txtDn_Roll.Text = __LangDict["txtRollDn"];
            txtDn_Comm.Text = __LangDict["txtDiffIncome"];
            txtCurTotDrink.Text = __LangDict["txtAvailDrink"];
            txtBFDrink.Text = __LangDict["txtBFDrink"];
            txtCurTotExp.Text = __LangDict["txtExpense"];
            txtCurTotExp_Card.Text = __LangDict["txtCardExpense"];
            txtDrinkTotRemain.Text = __LangDict["txtDrinkBal"];
            lblTotal.Text = __LangDict["txtTotal"];
            txtAgentRolling.Text = __LangDict["txtAgentTotalRolling"] + ":";
            txtShareAllRolling.Text = __LangDict["txtLineTotalRolling"];
            lblBFExp.Text = __LangDict["txtAccExp"] + ":";
            lblBFPenalty.Text = __LangDict["txtAccOverdueInterest"] + ":";
            lblBFExpDeduct.Text = __LangDict["txtCommDeductExp"] + ":";
            lblPenaltyDeduct.Text = __LangDict["txtCommDeductExpireInt"] + ":";
            txtExpRemain.Text = __LangDict["txtAccDrinkOverUse"] + ":";
            lblDrinkToCash.Text = __LangDict["txtDrinkToCash"] + ":";
            txtBalance.Text = __LangDict["txtBalance"] + ":";
            txtBal.Text = __LangDict["txtBalance"] + ":";
            txtCustomerSignature.Text = __LangDict["txtCustomerSignature"] + ":";
            lblTotComm.Text = __LangDict["txtReceivable"];
            lblSymbolPaid.Text = __LangDict["txtPayable"];
            */
        }
    }
}
