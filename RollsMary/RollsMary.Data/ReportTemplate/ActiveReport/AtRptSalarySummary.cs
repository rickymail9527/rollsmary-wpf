using System;
using System.Collections.Generic;
using System.Drawing;

using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummary.
    /// </summary>
    public partial class AtRptSalarySummary : DataDynamics.ActiveReports.ActiveReport
    {
        private List<GetRptMthEndResult> __SubDataList;
        public AtRptSalarySummary()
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
            CheckField(wS_Comm);
            CheckField(wS_Roll);
            CheckField(wC_Comm);
            CheckField(wC_Roll);
            CheckField(wI_Comm);
            CheckField(wI_Roll);
            CheckField(wCI_Comm);
            CheckField(wCI_Roll);
            CheckField(wBFDrink);
            CheckField(wCurTotDrink);
            CheckField(wCurTotExp);
            CheckField(wCurTotExp_Card);
            CheckField(wDrinkRemain);
            CheckField(wExpRemain);    
        }

        private void reportFooter1_Format(object sender, EventArgs e)
        {
            CheckField(gwS_Comm);
            CheckField(gwI_Comm);
            CheckField(gwC_Comm);
            CheckField(gwCI_Comm);
            CheckField(gwBFExp);
            CheckField(gwBFExpDeduct);
            CheckField(gwBFPenalty);
            CheckField(gwCommissionCutoff);
            CheckField(gwDrinkToCash);
            CheckField(gwExpRemain);
            CheckField(gwPenaltyDeduct);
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
                {
                    txb.ForeColor = Color.Red;
                }
                else
                {
                    txb.ForeColor = Color.Black;
                }
            }
        }
    }
}
