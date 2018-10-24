using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System.Linq;
using DataDynamics.ActiveReports;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
	/// <summary>
	/// Summary description for AtRptSalary_Complex_Sub.
	/// </summary>
	public partial class AtRptSalaryStatement_MarkerDtl_Sub : DataDynamics.ActiveReports.ActiveReport {
		private List<GetRptLangResult> __MarkerDtlSubLangList;
		private string __YearMth;
		private string __LangCode = "zh-TW";

		public AtRptSalaryStatement_MarkerDtl_Sub() {
			//
			// Required for Windows Form Designer support
			//
			InitializeComponent();
			this.PageSettings.Margins.Left = 0;
			this.PageSettings.Margins.Right = 0;
			this.Document.Printer.PrinterName = "";
		}

		public void SetParam(List<GetRptLangResult> _MarkerDtlSubLangList, string pYearMth, string pLangCode) {
			__MarkerDtlSubLangList = _MarkerDtlSubLangList;
			__YearMth = pYearMth;
			__LangCode = pLangCode;

			//Change OutputFormat by LangCode 
			ChangeOutputFormat(txtAmount);
			ChangeOutputFormat(txtPenalty);
			ChangeOutputFormat(txtOutstanding);

			BindingLangList();
		}

		private void BindingLangList() {
			txtAreaCurrency.Text = __MarkerDtlSubLangList.Where(w => w.wFieldName == "txtAreaCurrency").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtLoanAmount.Text = __MarkerDtlSubLangList.Where(w => w.wFieldName == "txtLoanAmount").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtInterest.Text = __MarkerDtlSubLangList.Where(w => w.wFieldName == "txtInterest").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtAmountNotyYetReturn.Text = __MarkerDtlSubLangList.Where(w => w.wFieldName == "txtAmountNotyYetReturn").Select(s => s.wValue).FirstOrDefault() ?? "";
		}

		private void reportFooter1_Format(object sender, EventArgs e) {
			int _year = Int32.Parse(__YearMth.Substring(0, 4));
			int _month = Int32.Parse(__YearMth.Substring(4, 2));

			var firstDayOfMonth = new DateTime(_year, _month, 1);
			var lastDayOfMonth = firstDayOfMonth.AddMonths(1).AddDays(-1);
			if (__LangCode == "en-GB") {
				txtRef.Text = "*Interest – As of" + lastDayOfMonth.ToString(ConstantString.STR_DATE);
			} else {
				txtRef.Text = "*利息-截至" + lastDayOfMonth.ToString(ConstantString.STR_DATE);
			}
		}

		private void ChangeOutputFormat(TextBox txb) {
			if (txb == null || txb.Text == null) return;
			if (__LangCode == "en-GB") {
				txb.OutputFormat = "#,###.##(TenK);-#,###.##(TenK)";
			}
		}
	}
}
