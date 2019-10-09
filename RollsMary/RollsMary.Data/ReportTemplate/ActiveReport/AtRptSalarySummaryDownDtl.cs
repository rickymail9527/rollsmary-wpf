using System;
using System.Collections.Generic;
using System.Drawing;

using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummayDownDTL.
    /// </summary>
    public partial class AtRptSalarySummaryDownDtl : DataDynamics.ActiveReports.ActiveReport
    {

        private List<GetRptMthEndResult> __SubDataList;
        public AtRptSalarySummaryDownDtl()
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

        public void SetParam(List<GetRptMthEndResult> _SubDatalst)
        {
            __SubDataList = _SubDatalst;
        }

        private void detail_Format(object sender, EventArgs e)
        {
            CheckField(wAllComm);
            CheckField(wAllRoll);
            CheckField(wAllDrink);
            CheckField(wC_Comm);
            CheckField(wC_Drink);
            CheckField(wC_Roll);
            CheckField(wCI_Comm);
            CheckField(wS_Comm);
            CheckField(wCI_Drink);
            CheckField(wCI_Roll);
            CheckField(wI_Comm);
            CheckField(wI_Drink);
            CheckField(wI_Roll);
            CheckField(wS_Drink);
            CheckField(wS_Roll);
    
        }

        private void groupFooter1_Format(object sender, EventArgs e)
        {
            CheckField(gAllComm);
            CheckField(gAllRoll);
            CheckField(gAllDrink);
            CheckField(gwC_Comm);
            CheckField(gwC_Drink);
            CheckField(gwC_Roll);
            CheckField(gwCI_Comm);
            CheckField(gwS_Comm);
            CheckField(gwCI_Drink);
            CheckField(gwCI_Roll);
            CheckField(gwI_Comm);
            CheckField(gwI_Drink);
            CheckField(gwI_Roll);
            CheckField(gwS_Drink);
            CheckField(gwS_Roll);

        }

        private void reportFooter1_Format(object sender, EventArgs e)
        {
            CheckField(fAllComm);
            CheckField(fAllRoll);
            CheckField(fAllDrink);
            CheckField(fwC_Comm);
            CheckField(fwC_Drink);
            CheckField(fwC_Roll);
            CheckField(fwCI_Comm);
            CheckField(fwS_Comm);
            CheckField(fwCI_Drink);
            CheckField(fwCI_Roll);
            CheckField(fwI_Comm);
            CheckField(fwI_Drink);
            CheckField(fwI_Roll);
            CheckField(fwS_Drink);
            CheckField(fwS_Roll);

        }

        private void CheckField(TextBox txb)
        {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$")
            {
                txb.Text = string.Empty;
            }
            else
            {
                if (_text.Contains("("))
                    txb.ForeColor = Color.Red;
                else
                    txb.ForeColor = Color.Black;

            }
        }
    }
}
