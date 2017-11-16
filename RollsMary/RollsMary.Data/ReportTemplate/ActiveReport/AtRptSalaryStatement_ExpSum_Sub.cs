using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
	/// <summary>
	/// Summary description for AtRptSalary_Complex_Sub.
	/// </summary>
	public partial class AtRptSalaryStatement_ExpSum_Sub : DataDynamics.ActiveReports.ActiveReport {
		private List<GetRptLangResult> __ExpSumSubLangList;

		public AtRptSalaryStatement_ExpSum_Sub() {
			//
			// Required for Windows Form Designer support
			//
			InitializeComponent();
			this.PageSettings.Margins.Left = 0;
			this.PageSettings.Margins.Right = 0;
			this.Document.Printer.PrinterName = "";
		}

		public void SetParam(List<GetRptLangResult> _ExpSumSubLangList) {
			__ExpSumSubLangList = _ExpSumSubLangList;

			BindingLangList();
		}

		private void BindingLangList() {
			txtExpensesItems.Text = __ExpSumSubLangList.Where(w => w.wFieldName == "txtExpensesItems").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtTotalHKD.Text = __ExpSumSubLangList.Where(w => w.wFieldName == "txtTotalHKD").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotal.Text =__ExpSumSubLangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
        }


		private void reportFooter1_Format(object sender, EventArgs e) {

		}
	}
}
