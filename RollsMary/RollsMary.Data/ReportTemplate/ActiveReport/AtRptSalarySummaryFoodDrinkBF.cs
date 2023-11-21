using System;
using System.Drawing;

using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummaryFoodDrinkBF.
    /// </summary>
    public partial class AtRptSalarySummaryFoodDrinkBF : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptSalarySummaryFoodDrinkBF()
        {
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

        private void detail_Format(object sender, EventArgs e)
        {
            CheckField(wBalNonShare);
            CheckField(wBalShare);
            CheckField(wInAmtNonShare);
            CheckField(wInAmtShare);
            CheckField(wTotSetAmtNonShare);
            CheckField(wTotSetAmtShare);
        }

        private void CheckField(TextBox txb)
        {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "Èf" || _text == "$" || _text == "0Èf" || _text == "0$")
            {
                txb.Text = string.Empty;
            }
            else
            {
                if (_text.Contains("(")) txb.ForeColor = Color.Red;
            }
        }

        private void groupFooter2_Format(object sender, EventArgs e)
        {
            CheckField(swBalNonShare);
            CheckField(swBalShare);
            CheckField(swInAmtNonShare);
            CheckField(swInAmtShare);
            CheckField(swTotSetAmtNonShare);
            CheckField(swTotSetAmtShare);
        }

        private void groupFooter1_Format(object sender, EventArgs e)
        {
            CheckField(awBalNonShare);
            CheckField(awBalShare);
            CheckField(awInAmtNonShare);
            CheckField(awInAmtShare);
            CheckField(awTotSetAmtNonShare);
            CheckField(awTotSetAmtShare);
        }
    }
}
