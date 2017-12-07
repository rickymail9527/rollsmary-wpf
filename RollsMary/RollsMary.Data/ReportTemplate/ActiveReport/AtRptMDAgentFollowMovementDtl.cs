using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMDAgentFollow.
    /// </summary>
    public partial class AtRptMDAgentFollowMovementDtl : DataDynamics.ActiveReports.ActiveReport {
        private string __OutExportPDFVersion = string.Empty;
        private string __OutExportPDFDate = string.Empty;
        private string __OutExportPDFByCName = string.Empty;
        public AtRptMDAgentFollowMovementDtl() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, (float)0.05, (float)0.05, (float)0.05);
        }

        public void SetParam(string _OutExportPDFVersion,string _OutExportPDFDate,string _OutExportPDFByCName)
        {
            __OutExportPDFVersion = _OutExportPDFVersion;
            __OutExportPDFDate = _OutExportPDFDate;
            __OutExportPDFByCName = _OutExportPDFByCName;
        }

        private void pageHeader_Format(object sender, EventArgs e) {
            txtOutExportPDFVersion.Text = __OutExportPDFVersion;
            txtOutExportPDFDate.Text = __OutExportPDFDate;
            txtOutExportPDFByCName.Text = __OutExportPDFByCName;
        }

        private void detail_Format(object sender, EventArgs e) {
        }

        private void pageFooter_Format(object sender, EventArgs e) {

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
        }

    }
}
