using System;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptCounterBalSettle_Sub.
    /// </summary>
    public partial class AtRptMthEndExpenseTran_SubDtl2 : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptMthEndExpenseTran_SubDtl2()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
        }

        private void reportHeader1_Format(object sender, EventArgs e) {
        }

        private void detail_Format(object sender, EventArgs e) {
            if (wEndDate.Text == "2099-01-01") {
                wEndDate.OutputFormat = "";
                wEndDate.Text = "¥Ã¤[";
            }
        }
    }
}
