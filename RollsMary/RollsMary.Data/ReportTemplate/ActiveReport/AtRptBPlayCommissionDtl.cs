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
    /// Summary description for AtRptBPlayCommissionDtl.
    /// </summary>
    public partial class AtRptBPlayCommissionDtl : DataDynamics.ActiveReports.ActiveReport {
        private List<GetMarkerReportResult> __SubDataList;
        private List<GetMRptLangResult> __LangList;
        private string __RptTitle = "B數出佣明細報表";
        public AtRptBPlayCommissionDtl() {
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
        public void SetParam(List<GetBPlayCommissionDtlResult> pDatalst, List<GetMRptLangResult> _LangLst, string _langCode) {
        }

        private void groupHeader1_Format(object sender, EventArgs e) {
        }
        private void groupHeader2_Format(object sender, EventArgs e) {
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
        }

        private void detail_Format(object sender, EventArgs e) {
            CheckField(wSettleCommission);
            CheckField(wRolling);

        }

        private void groupFooter3_Format(object sender, EventArgs e) {

        }

        private void reportFooter1_Format(object sender, EventArgs e) {
        }

        private void pageHeader_Format(object sender, EventArgs e) {
        }

        private void groupFooter1_Format(object sender, EventArgs e) {

        }

        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
                txb.Text = string.Empty;
            } else {
                if (_text.Contains("-"))
                    txb.ForeColor = Color.Red;
                else
                    txb.ForeColor = Color.Black;

            }
        }
    }
}
