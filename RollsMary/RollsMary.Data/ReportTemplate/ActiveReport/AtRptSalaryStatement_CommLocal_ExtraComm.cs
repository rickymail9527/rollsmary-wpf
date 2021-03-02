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
    public partial class AtRptSalaryStatement_CommLocal_ExtraComm : DataDynamics.ActiveReports.ActiveReport {
		private List<GetRptLangResult> __LangList;
        private List<GetLookUpLangResult> __LookupLangList;
        private string __LangCode = "zh-TW";

		public AtRptSalaryStatement_CommLocal_ExtraComm() {
            //
            // Required for Windows Form Designer support
            //

            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
			this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);


		}

        public void SetParam(List<GetRptLangResult> _LangList, string pLangCode, List<GetLookUpLangResult> _LookupLangList) {
			__LangList = _LangList;
			__LangCode = pLangCode;
            __LookupLangList = _LookupLangList;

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
			txtTotalInHKD.Text = __LangList.Where(w => w.wFieldName == "txtTotalInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtYieldGap.Text = __LangList.Where(w => w.wFieldName == "txtYieldGap").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtIOUCommission.Text = __LangList.Where(w => w.wFieldName == "txtIOUCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExtraComm.Text = __LangList.Where(w => w.wFieldName == "txtExtraComm").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCapitalCommission.Text = __LangList.Where(w => w.wFieldName == "txtCapitalCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtCashCommission.Text = __LangList.Where(w => w.wFieldName == "txtCashCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtMthIntCommission.Text = __LangList.Where(w => w.wFieldName == "txtMthIntCommission").Select(s => s.wValue).FirstOrDefault() ?? "";

			txtTotal.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtTotal_1.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtTotal_2.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtSubAgentRolling.Text = __LangList.Where(w => w.wFieldName == "txtSubAgentRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtIOURolling.Text = __LangList.Where(w => w.wFieldName == "txtIOURolling").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtCapitalRolling.Text = __LangList.Where(w => w.wFieldName == "txtCapitalRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtCashRolling.Text = __LangList.Where(w => w.wFieldName == "txtCashRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtMthIntRolling.Text = __LangList.Where(w => w.wFieldName == "txtMthIntRolling").Select(s => s.wValue).FirstOrDefault() ?? "";

			txtSubAgent_1.Text = __LangList.Where(w => w.wFieldName == "txtSubAgent").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtSubAgent_2.Text = __LangList.Where(w => w.wFieldName == "txtSubAgent").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtThisAccount_1.Text = __LangList.Where(w => w.wFieldName == "txtThisAccount").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtThisAccount_2.Text = __LangList.Where(w => w.wFieldName == "txtThisAccount").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtCommission.Text = __LangList.Where(w => w.wFieldName == "txtCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtRolling.Text = __LangList.Where(w => w.wFieldName == "txtRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
		}

		private void ChangeOutputFormat(TextBox txb) {
			if (txb == null || txb.Text == null) return;
            if (__LangCode == "en-GB") {
                txb.OutputFormat = "#,##0(TenK);-#,##0(TenK)";
            } else if (__LangCode == "ko-KR") {
                txb.OutputFormat = "#,##0(만);-#,##0(만)";
            } else if (__LangCode == "ja-JP") {
                txb.OutputFormat = "#,##0(万);-#,##0(万)";
            } else if (__LangCode == "th-TH") {
                txb.OutputFormat = "#,##0(หมื่น);-#,##0(หมื่น)";
            }
        }

		private void detail_Format(object sender, EventArgs e) {
            //string _tmpCompNo = "";
            //if (__LangCode != "zh-TW") {
            //    _tmpCompNo = __LookupLangList.Where(w => w.wType == "TT_COMPANY" && w.wLang == "zh-TW" && w.wTitle == txtCompCName.Text).Select(s => s.wCode).FirstOrDefault();
            //    if (!string.IsNullOrEmpty(_tmpCompNo)) {
            //        txtCompCName.Text = __LookupLangList.Where(w => w.wType == "TT_COMPANY" && w.wLang == __LangCode && w.wCode== _tmpCompNo).Select(s => s.wTitle).FirstOrDefault();
            //    }
            //}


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
			CheckField(wAllAgent_RollOrg);
            CheckField(wAllAgent_CommOrg);

            CheckField(wAgent_ExtraComm);
        }

        private void reportFooter1_Format(object sender, EventArgs e) {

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

        private void reportHeader1_Format(object sender, EventArgs e) {

        }

        private void groupHeader2_Format(object sender, EventArgs e) {

		}
	}
}
