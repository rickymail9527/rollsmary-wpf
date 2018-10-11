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
	public partial class AtRptSalaryStatement_CommForeign_ExtraComm : DataDynamics.ActiveReports.ActiveReport {
		private List<GetRptLangResult> __LangList;
		private string __LangCode = "zh-TW";

		public AtRptSalaryStatement_CommForeign_ExtraComm() {
			//
			// Required for Windows Form Designer support
			//

			InitializeComponent();
			this.Document.Printer.PrinterName = "";
			this.PageSettings.Orientation = PageOrientation.Landscape;
			this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
			this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);


		}

		public void SetParam(List<GetRptLangResult> _LangList, string pLangCode) {
			__LangList = _LangList;
			__LangCode = pLangCode;
	
            if (pLangCode == "en-GB") {
                tbTranditionalChinese.Text = "";
                tbEnglish.Text = "✓";
            } else if (pLangCode == "ko-KR") {
                tbTranditionalChinese.Text = "";
                tbKorean.Text = "✓";
            } else if (pLangCode == "ja-JP") {
                tbTranditionalChinese.Text = "";
                tbJapanese.Text = "✓";
            } else if (pLangCode == "th-TH") {
                tbTranditionalChinese.Text = "";
                tbThailand.Text = "✓";
            }


            //Change OutputFormat by LangCode 
            ChangeOutputFormat(wAgentC_RollOrg);
			ChangeOutputFormat(wAgentMI_RollOrg);
			ChangeOutputFormat(wAgentS_RollOrg);
			ChangeOutputFormat(wAgentTotIOU_RollOrg);
			ChangeOutputFormat(wDnAgentAll_RollOrg);
			ChangeOutputFormat(wAllAgent_RollOrg);
			ChangeOutputFormat(wTotAgentC_RollOrg);
			ChangeOutputFormat(wTotAgentMI_RollOrg);
			ChangeOutputFormat(wTotAgentS_RollOrg);
			ChangeOutputFormat(wTotAgentTotIOU_RollOrg);
			ChangeOutputFormat(wTotDnAgentAll_RollOrg);
			ChangeOutputFormat(wTotAllAgent_RollOrg);
			ChangeOutputFormat(wTotAgentC_RollOrgHKD);
			ChangeOutputFormat(wTotAgentMI_RollOrgHKD);
			ChangeOutputFormat(wTotAgentS_RollOrgHKD);
			ChangeOutputFormat(wTotAgentTotIOU_RollOrgHKD);
			ChangeOutputFormat(wTotDnAgentAll_RollOrgHKD);
			ChangeOutputFormat(wTotAllAgent_RollOrgHKD);
			
			BindingLangList();
		}

		private void BindingLangList() {
			txtTranditionalChinese.Text = __LangList.Where(w => w.wFieldName == "txtTranditionalChinese").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtSimplifiedChinese.Text = __LangList.Where(w => w.wFieldName == "txtSimplifiedChinese").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtEnglish.Text = __LangList.Where(w => w.wFieldName == "txtEnglish").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtKorean.Text = __LangList.Where(w => w.wFieldName == "txtKorean").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtJapanese.Text = __LangList.Where(w => w.wFieldName == "txtJapanese").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtThailand.Text = __LangList.Where(w => w.wFieldName == "txtThailand").Select(s => s.wValue).FirstOrDefault() ?? "";

            txtMacau.Text = __LangList.Where(w => w.wFieldName == "txtMacau").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtPhilippines.Text = __LangList.Where(w => w.wFieldName == "txtPhilippines").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtAustralia.Text = __LangList.Where(w => w.wFieldName == "txtAustralia").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtKorea.Text = __LangList.Where(w => w.wFieldName == "txtKorea").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtUnitedStates.Text = __LangList.Where(w => w.wFieldName == "txtUnitedStates").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtItaly.Text = __LangList.Where(w => w.wFieldName == "txtItaly").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtCambodia.Text = __LangList.Where(w => w.wFieldName == "txtCambodia").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtMalaysia.Text = __LangList.Where(w => w.wFieldName == "txtMalaysia").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtVietnam.Text = __LangList.Where(w => w.wFieldName == "txtVietnam").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtSingapore.Text = __LangList.Where(w => w.wFieldName == "txtSingapore").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtCzechRepublic.Text = __LangList.Where(w => w.wFieldName == "txtCzechRepublic").Select(s => s.wValue).FirstOrDefault() ?? "";

			txtTitle.Text = __LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtRolling.Text = __LangList.Where(w => w.wFieldName == "txtRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtCommission.Text = __LangList.Where(w => w.wFieldName == "txtCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtThisAccount_1.Text = __LangList.Where(w => w.wFieldName == "txtThisAccount").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtThisAccount_2.Text = __LangList.Where(w => w.wFieldName == "txtThisAccount").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtSubAgent_1.Text = __LangList.Where(w => w.wFieldName == "txtSubAgent").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtSubAgent_2.Text = __LangList.Where(w => w.wFieldName == "txtSubAgent").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtCashRolling.Text = __LangList.Where(w => w.wFieldName == "txtCashRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtMthIntRolling.Text = __LangList.Where(w => w.wFieldName == "txtMthIntRolling").Select(s => s.wValue).FirstOrDefault() ?? "";

			txtCapitalRolling.Text = __LangList.Where(w => w.wFieldName == "txtCapitalRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtIOURolling.Text = __LangList.Where(w => w.wFieldName == "txtIOURolling").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtSubAgentRolling.Text = __LangList.Where(w => w.wFieldName == "txtSubAgentRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtTotal.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtTotal_1.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtTotal_2.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtCashCommission.Text = __LangList.Where(w => w.wFieldName == "txtCashCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtMthIntCommission.Text = __LangList.Where(w => w.wFieldName == "txtMthIntCommission").Select(s => s.wValue).FirstOrDefault() ?? "";

			txtCapitalCommission.Text = __LangList.Where(w => w.wFieldName == "txtCapitalCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtIOUCommission.Text = __LangList.Where(w => w.wFieldName == "txtIOUCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExtraComm.Text = __LangList.Where(w => w.wFieldName == "txtExtraComm").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtYieldGap.Text = __LangList.Where(w => w.wFieldName == "txtYieldGap").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtTotalInHKD.Text = __LangList.Where(w => w.wFieldName == "txtTotalInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
		}

		private void ChangeOutputFormat(TextBox txb) {
			if (txb == null || txb.Text == null) return;
            if (__LangCode == "en-GB") {
                txb.OutputFormat = "#,###.##(TenK);-#,###.##(TenK)";
            } else if (__LangCode == "ko-KR") {
                txb.OutputFormat = "#,###.##(만);-#,###.##(만)";
            } else if (__LangCode == "ja-JP") {
                txb.OutputFormat = "#,###.##(万);-#,###.##(万)";
            } else if (__LangCode == "th-TH") {
                txb.OutputFormat = "#,###.##(หมื่น);-#,###.##(หมื่น)";
            }
        }

		private void detail_Format(object sender, EventArgs e) {
			CheckField(wAgentC_RollOrg);
			CheckField(wAgentC_CommOrg);
			CheckField(wAgentMI_RollOrg);
			CheckField(wAgentMI_CommOrg);
			CheckField(wAgentS_RollOrg);
			CheckField(wAgentS_CommOrg);

			CheckField(wDnAgentAll_RollOrg);
			CheckField(wDnAgentAll_CommOrg);
			CheckField(wAgentTotIOU_RollOrg);
			CheckField(wAgentTotIOU_CommOrg);

            CheckField(wAgent_ExtraComm);

            CheckField(wAllAgent_RollOrg);
			CheckField(wAllAgent_CommOrg);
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
			if (string.IsNullOrEmpty(_text) || _text == "(TenK)" || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
				txb.Text = string.Empty;
			} else {
				if (_text.Contains("-")) {
					txb.ForeColor = Color.Red;
				} else {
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
