using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System.Linq;
using DataDynamics.ActiveReports;
using System.Drawing;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalary_Complex_Sub.
    /// </summary>
    public partial class AtRptSalary_Complex_ExpSub_V2 : DataDynamics.ActiveReports.ActiveReport {
        private List<GetMthEndRptComplexDtlSumResult> __DataList;

        public AtRptSalary_Complex_ExpSub_V2() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.PageSettings.Margins.Left = 0;
            this.PageSettings.Margins.Right = 0;
            this.Document.Printer.PrinterName = "";
        }

        public void SetParam(List<GetMthEndRptComplexDtlSumResult> __dataList) {
            __DataList = __dataList;
        }

        private void detail_Format(object sender, EventArgs e) {
            CheckField(txtHKD);
            CheckField(txtCNY);
            CheckField(txtPHP);
            CheckField(txtAUD);
            CheckField(txtKRW);

            CheckField(txtExpHKD);
            CheckField(txtExpCNY);
            CheckField(txtExpPHP);
            CheckField(txtExpAUD);
            CheckField(txtExpKRW);
        }

        private void reportHeader1_Format(object sender, EventArgs e) {
            if (__DataList.Count > 0) {
                List<GetMthEndRptComplexDtlSumResult> _rtn;

                _rtn = __DataList.Where(q => q.wReportType == "H_CommExp").ToList();
                if (_rtn.Count() > 0) {
                    txtCommHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtCommCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtCommPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtCommAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtCommKRW.Value = _rtn.FirstOrDefault().wKRW;

                    txtShareExpHKD.Value = _rtn.FirstOrDefault().wExpHKD;
                    txtShareExpCNY.Value = _rtn.FirstOrDefault().wExpCNY;
                    txtShareExpPHP.Value = _rtn.FirstOrDefault().wExpPHP;
                    txtShareExpAUD.Value = _rtn.FirstOrDefault().wExpAUD;
                    txtShareExpKRW.Value = _rtn.FirstOrDefault().wExpKRW;
                }

                CheckField(txtCommHKD);
                CheckField(txtCommCNY);
                CheckField(txtCommPHP);
                CheckField(txtCommAUD);
                CheckField(txtCommKRW);

                CheckField(txtShareExpHKD);
                CheckField(txtShareExpCNY);
                CheckField(txtShareExpPHP);
                CheckField(txtShareExpAUD);
                CheckField(txtShareExpKRW);
            }
        }

        private void pageFooter1_Format(object sender, EventArgs e) {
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
    }
}
