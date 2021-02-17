using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System.Linq;
using DataDynamics.ActiveReports;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
	/// <summary>
	/// Summary description for AtRptSalary_Complex_Sub.
	/// </summary>
	public partial class AtRptSalaryStatement_UE_MarkerSum_Sub : DataDynamics.ActiveReports.ActiveReport {
		private List<GetRptLangResult> __MarkerSumSubLangList;
		private string __LangCode = "zh-TW";

		public AtRptSalaryStatement_UE_MarkerSum_Sub() {
			//
			// Required for Windows Form Designer support
			//
			InitializeComponent();
			this.PageSettings.Margins.Left = 0;
			this.PageSettings.Margins.Right = 0;
			this.Document.Printer.PrinterName = "";
		}

		public void SetParam(List<GetRptLangResult> _MarkerSumSubLangList, string pLangCode) {
			__MarkerSumSubLangList = _MarkerSumSubLangList;
			__LangCode = pLangCode;
			
			//Change OutputFormat by LangCode 
			ChangeOutputFormat(txtAmount);
			ChangeOutputFormat(txtPenalty);
			ChangeOutputFormat(txtOutstanding);
			
			BindingLangList();
		}

		private void BindingLangList() {
			txtAreaCurrency.Text = __MarkerSumSubLangList.Where(w => w.wFieldName == "txtAreaCurrency").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtLoanAmount.Text = __MarkerSumSubLangList.Where(w => w.wFieldName == "txtLoanAmount").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtInterest.Text = __MarkerSumSubLangList.Where(w => w.wFieldName == "txtInterest").Select(s => s.wValue).FirstOrDefault() ?? "";
			txtAmountNotyYetReturn.Text = __MarkerSumSubLangList.Where(w => w.wFieldName == "txtAmountNotyYetReturn").Select(s => s.wValue).FirstOrDefault() ?? "";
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
	}

}
