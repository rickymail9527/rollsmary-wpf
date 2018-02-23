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
    public partial class AtRptSalary_Complex_CommSub_V2 : DataDynamics.ActiveReports.ActiveReport {
        private List<GetMthEndRptComplexDtlSumResult> __DataList;

        public AtRptSalary_Complex_CommSub_V2() {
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

                _rtn = __DataList.Where(q => q.wReportType == "H_CommPen").ToList();
                if (_rtn.Count() > 0) {
                    txtCommHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtCommCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtCommPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtCommAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtCommKRW.Value = _rtn.FirstOrDefault().wKRW;

                    txtPenaltyHKD.Value = _rtn.FirstOrDefault().wExpHKD;
                    txtPenaltyCNY.Value = _rtn.FirstOrDefault().wExpCNY;
                    txtPenaltyPHP.Value = _rtn.FirstOrDefault().wExpPHP;
                    txtPenaltyAUD.Value = _rtn.FirstOrDefault().wExpAUD;
                    txtPenaltyKRW.Value = _rtn.FirstOrDefault().wExpKRW;
                }

                _rtn = __DataList.Where(q => q.wReportType == "H_ToCashSum").ToList();
                if (_rtn.Count() > 0) {
                    txtPointHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtPointCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtPointPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtPointAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtPointKRW.Value = _rtn.FirstOrDefault().wKRW;
                }

                CheckField(txtCommHKD);
                CheckField(txtCommCNY);
                CheckField(txtCommPHP);
                CheckField(txtCommAUD);
                CheckField(txtCommKRW);

                CheckField(txtPenaltyHKD);
                CheckField(txtPenaltyCNY);
                CheckField(txtPenaltyPHP);
                CheckField(txtPenaltyAUD);
                CheckField(txtPenaltyKRW);

                CheckField(txtPointHKD);
                CheckField(txtPointCNY);
                CheckField(txtPointPHP);
                CheckField(txtPointAUD);
                CheckField(txtPointKRW);
            }
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            if (__DataList.Count > 0) {
                List<GetMthEndRptComplexDtlSumResult> _rtn;

                _rtn = __DataList.Where(q => q.wReportType == "H_Org").ToList();
                if (_rtn.Count() > 0) {
                    txtOrgHKD_Total.Value = _rtn.FirstOrDefault().wHKD;
                    txtOrgCNY_Total.Value = _rtn.FirstOrDefault().wCNY;
                    txtOrgPHP_Total.Value = _rtn.FirstOrDefault().wPHP;
                    txtOrgAUD_Total.Value = _rtn.FirstOrDefault().wAUD;
                    txtOrgKRW_Total.Value = _rtn.FirstOrDefault().wKRW;
                }

                _rtn = __DataList.Where(q => q.wReportType == "H_Paid").ToList();
                if (_rtn.Count() > 0) {
                    txtCommHKD_Total.Value = _rtn.FirstOrDefault().wHKD;
                    txtCommCNY_Total.Value = _rtn.FirstOrDefault().wCNY;
                    txtCommPHP_Total.Value = _rtn.FirstOrDefault().wPHP;
                    txtCommAUD_Total.Value = _rtn.FirstOrDefault().wAUD;
                    txtCommKRW_Total.Value = _rtn.FirstOrDefault().wKRW;

                    txtExpHKD_Total.Value = _rtn.FirstOrDefault().wExpHKD;
                    txtExpCNY_Total.Value = _rtn.FirstOrDefault().wExpCNY;
                    txtExpPHP_Total.Value = _rtn.FirstOrDefault().wExpPHP;
                    txtExpAUD_Total.Value = _rtn.FirstOrDefault().wExpAUD;
                    txtExpKRW_Total.Value = _rtn.FirstOrDefault().wExpKRW;
                }

                CheckField(txtOrgHKD_Total);
                CheckField(txtOrgCNY_Total);
                CheckField(txtOrgPHP_Total);
                CheckField(txtOrgAUD_Total);
                CheckField(txtOrgKRW_Total);

                CheckField(txtCommHKD_Total);
                CheckField(txtCommCNY_Total);
                CheckField(txtCommPHP_Total);
                CheckField(txtCommAUD_Total);
                CheckField(txtCommKRW_Total);

                CheckField(txtExpHKD_Total);
                CheckField(txtExpCNY_Total);
                CheckField(txtExpPHP_Total);
                CheckField(txtExpAUD_Total);
                CheckField(txtExpKRW_Total);
            }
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
