using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;

using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptExpenseTran.
    /// </summary>
    public partial class AtRptMthEndExpenseTran2 : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptMthEndExpense2Result> __SubDataList;
        private int grpFooter;

        public AtRptMthEndExpenseTran2() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            //float _left = float.Parse("0.43");
            //float _top = float.Parse("0.43");
            //float _right = float.Parse("0.2");
            //float _bottom = float.Parse("0.43");
            //this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
            this.PageSettings.Margins = new Margins((float)0.05, 0, (float)0.05, 0);
        }

        public void SetParam(List<GetRptMthEndExpense2Result> _SubDatalst) {
            __SubDataList = _SubDatalst;

        }

        private void reportHeader1_Format(object sender, EventArgs e) {

            if (__SubDataList != null) {
                if (__SubDataList.FirstOrDefault().wLocationGrp == "mac01") {
                    subReport1.Report = new AtRptMthEndExpenseTran_Sub2();
                    subReport1.Report.DataSource = __SubDataList;
                } else {
                    label18.Visible = false;
                    subReport1.Report = new AtRptMthEndExpenseTranForeign_Sub2();
                    subReport1.Size = new SizeF((float)3.552, (float)1.532);
                    subReport1.Location = new PointF((float)4.716, (float)0.474);
                    subReport1.Report.DataSource = __SubDataList;
                    //label19.Location = new PointF((float)3.521, (float)2.697);
                }


            }

        }

        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
                txb.Text = string.Empty;
            } else {
                if (_text.Contains("-")) {
                    txb.ForeColor = Color.Red;
                } else {
                    txb.ForeColor = Color.Black;
                }
            }
        }

        private void detail_Format(object sender, EventArgs e) {
            CheckField(wAmount);
            CheckField(wTotalAmount);
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            if (__SubDataList.Where(q => q.wDrinkGrp != "99").Count() > 0) {
                subReport2.Visible = true;
                subReport2.Report = new AtRptMthEndExpenseTran_SubDtl2();
                subReport2.Report.DataSource = __SubDataList.Where(q => q.wDrinkGrp != "99").OrderBy(q => q.wEndDate).ToList();

            } else {
                subReport2.Visible = false;
            }
        }
    }
}
