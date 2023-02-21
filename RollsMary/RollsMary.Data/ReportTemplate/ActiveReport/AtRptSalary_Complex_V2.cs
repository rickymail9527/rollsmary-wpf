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
    /// Summary description for AtRptSalary_Complex.
    /// </summary>
    public partial class AtRptSalary_Complex_V2 : DataDynamics.ActiveReports.ActiveReport {        
        private List<GetMthEndRptComplexDtlSumResult> __SubDataSumList;
        private List<GetMthEndRptComplexDtlSumResult> __otherDataList;
        //private List<mRptLang> __LangLst;
        private string __Type = "";
        public AtRptSalary_Complex_V2() {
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

        public void SetParam(List<GetMthEndRptComplexDtlSumResult> _SubDataSumlst, List<GetMthEndRptComplexDtlSumResult> _OtherDatalst) {
            __SubDataSumList = _SubDataSumlst;
            __otherDataList = _OtherDatalst;
        }
        
        private void detail_Format(object sender, EventArgs e) {
            if (txtType.Text == __Type) {
                txtTypeName.Text = "";
            } else {
                __Type = txtType.Text;
                if (txtType.Text == "Roll")
                    txtTypeName.Text = Lang.ROLL;
                else if (txtType.Text == "CommDtl")
                    txtTypeName.Text = Lang.txtCommission;
                else
                    txtTypeName.Text = "";
            }
            if (txtType.Text == "Roll" || txtType.Text == "RollTotal") {
                txtHKD.Text = txtHKD.Text + "萬";
                txtCNY.Text = txtCNY.Text + "萬";
                txtPHP.Text = txtPHP.Text + "萬";
                txtAUD.Text = txtAUD.Text + "萬";
                txtKRW.Text = txtKRW.Text + "萬";
                txtDnHKD.Text = txtDnHKD.Text + "萬";
                txtDnCNY.Text = txtDnCNY.Text + "萬";
                txtDnPHP.Text = txtDnPHP.Text + "萬";
                txtDnAUD.Text = txtDnAUD.Text + "萬";
                txtDnKRW.Text = txtDnKRW.Text + "萬";
            }
            txtLocationGrpName.Alignment = TextAlignment.Left;
            lblBackgrd.Visible = false;
            lineItem.Visible = true;

            if (txtType.Text == "RollTotal") {
                txtLocationGrpName.Text = "轉碼總計:";
                txtLocationGrpName.Alignment = TextAlignment.Right;
                lineItem.Visible = false;
                lblBackgrd.BackColor = Color.LightGray;
                lblBackgrd.Visible = true;
            }
            if (txtType.Text == "CommTotal") {
                txtLocationGrpName.Text = "佣金總計:";
                txtLocationGrpName.Alignment = TextAlignment.Right;
                lineItem.Visible = false;
                lblBackgrd.BackColor = Color.LightGray;
                lblBackgrd.Visible = true;
            }

            CheckField(txtHKD);
            CheckField(txtCNY);
            CheckField(txtPHP);
            CheckField(txtAUD);
            CheckField(txtKRW);
            CheckField(txtDnHKD);
            CheckField(txtDnCNY);
            CheckField(txtDnPHP);
            CheckField(txtDnAUD);
            CheckField(txtDnKRW);
        }

        private void reportFooter1_Format(object sender, EventArgs e) {

        }

        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$" || _text == "0") {
                txb.Text = string.Empty;
            } else {
                if (_text.Contains("-")) {
                    txb.ForeColor = Color.Red;
                } else {
                    txb.ForeColor = Color.Black;
                }
            }
        }

        private void groupHeader1_Format(object sender, EventArgs e) {


        }
        private void reportHeader1_Format(object sender, EventArgs e) {

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            List<GetMthEndRptComplexDtlSumResult> _d1Data_List = __SubDataSumList.Where(q => q.wReportType == "D_PointExp").ToList();
            List<GetMthEndRptComplexDtlSumResult> _h1Data_List = __otherDataList.Where(q => new string[] { "H_PointExp", "F_CashPointExpSum", "F_PointSum" }.Contains(q.wReportType)).ToList();

            subReport1.Report = new AtRptSalary_Complex_Sub_V2();
            subReport1.Report.DataSource = _d1Data_List;
            ((AtRptSalary_Complex_Sub_V2)subReport1.Report).SetParam(_h1Data_List);
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
            List<GetMthEndRptComplexDtlSumResult> _d2Data_List = __SubDataSumList.Where(q => q.wReportType == "D_CommExp").ToList();
            List<GetMthEndRptComplexDtlSumResult> _h2Data_List = __otherDataList.Where(q => new string[] { "H_CommExp" }.Contains(q.wReportType)).ToList();

            subReport2.Report = new AtRptSalary_Complex_ExpSub_V2();
            subReport2.Report.DataSource = _d2Data_List;
            ((AtRptSalary_Complex_ExpSub_V2)subReport2.Report).SetParam(_h2Data_List);
        }

        private void groupFooter3_Format(object sender, EventArgs e) {
            List<GetMthEndRptComplexDtlSumResult> _d3Data_List = __SubDataSumList.Where(q => q.wReportType == "D_CommPen").ToList();
            List<GetMthEndRptComplexDtlSumResult> _h3Data_List = __otherDataList.Where(q => new string[] { "H_CommPen", "H_ToCashSum", "H_Org", "H_Paid" }.Contains(q.wReportType)).ToList();

            subReport3.Report = new AtRptSalary_Complex_CommSub_V2();
            subReport3.Report.DataSource = _d3Data_List;
            ((AtRptSalary_Complex_CommSub_V2)subReport3.Report).SetParam(_h3Data_List);
        }
    }
}
