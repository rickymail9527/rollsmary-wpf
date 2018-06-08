using System;
using DataDynamics.ActiveReports.Document;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptChipTran.
    /// </summary>
    public partial class AtRptResponse : DataDynamics.ActiveReports.ActiveReport
    {
        private string __wCompanyName;
        public AtRptResponse()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            //this.Document.Printer.PrinterName = "";
            //this.PageSettings.Orientation = PageOrientation.Portrait;
            //this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            //float _left = float.Parse("0.3");
            //float _top = float.Parse("0.1");
            //float _right = float.Parse("0.2");
            //float _bottom = float.Parse("0.2");
            //this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }

        //public void SetParam(string wCompanyName) {
        //    //__wCompanyName = wCompanyName;
        //}

        //private void pageHeader_Format(object sender, EventArgs e) {
        //    //txtCompany.Text = string.Format("{0}:{1}", "公司：", __wCompanyName);
        //}

        private void detail_Format(object sender, EventArgs e) {
            //if (r_count % 2 == 0)
            //{
            //    this.detail.BackColor = System.Drawing.Color.Transparent;
            //}
            //else
            //{
            //    this.detail.BackColor = System.Drawing.Color.LightGray;
            //}
            //r_count++;
        }

    }
}
