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
    public partial class AtRptSalary_Complex_Sub_V2 : DataDynamics.ActiveReports.ActiveReport {
        private List<GetMthEndRptComplexDtlSumResult> __DataList;

        public AtRptSalary_Complex_Sub_V2() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.PageSettings.Margins.Left = 0;
            this.PageSettings.Margins.Right = 0;
            this.Document.Printer.PrinterName = "";

            this.reportFooter1.KeepTogether = true;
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

                _rtn = __DataList.Where(q => q.wReportType == "H_PointExp" && q.wDrinkGrp == '0').ToList();
                if (_rtn.Count() > 0) {
                    txtSharePointHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtSharePointCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtSharePointPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtSharePointAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtSharePointKRW.Value = _rtn.FirstOrDefault().wKRW;

                    txtShareExpHKD.Value = _rtn.FirstOrDefault().wExpHKD;
                    txtShareExpCNY.Value = _rtn.FirstOrDefault().wExpCNY;
                    txtShareExpPHP.Value = _rtn.FirstOrDefault().wExpPHP;
                    txtShareExpAUD.Value = _rtn.FirstOrDefault().wExpAUD;
                    txtShareExpKRW.Value = _rtn.FirstOrDefault().wExpKRW;
                }

                _rtn = __DataList.Where(q => q.wReportType == "H_PointExp" && q.wDrinkGrp == '1').ToList();
                if (_rtn.Count() > 0) {
                    txtNonSharePointHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtNonSharePointCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtNonSharePointPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtNonSharePointAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtNonSharePointKRW.Value = _rtn.FirstOrDefault().wKRW;

                    txtNonShareExpHKD.Value = _rtn.FirstOrDefault().wExpHKD;
                    txtNonShareExpCNY.Value = _rtn.FirstOrDefault().wExpCNY;
                    txtNonShareExpPHP.Value = _rtn.FirstOrDefault().wExpPHP;
                    txtNonShareExpAUD.Value = _rtn.FirstOrDefault().wExpAUD;
                    txtNonShareExpKRW.Value = _rtn.FirstOrDefault().wExpKRW;
                }

                CheckField(txtSharePointHKD);
                CheckField(txtSharePointCNY);
                CheckField(txtSharePointPHP);
                CheckField(txtSharePointAUD);
                CheckField(txtSharePointKRW);

                CheckField(txtShareExpHKD);
                CheckField(txtShareExpCNY);
                CheckField(txtShareExpPHP);
                CheckField(txtShareExpAUD);
                CheckField(txtShareExpKRW);

                CheckField(txtNonSharePointHKD);
                CheckField(txtNonSharePointCNY);
                CheckField(txtNonSharePointPHP);
                CheckField(txtNonSharePointAUD);
                CheckField(txtNonSharePointKRW);

                CheckField(txtNonShareExpHKD);
                CheckField(txtNonShareExpCNY);
                CheckField(txtNonShareExpPHP);
                CheckField(txtNonShareExpAUD);
                CheckField(txtNonShareExpKRW);
            }
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            if (__DataList.Count > 0) {
                List<GetMthEndRptComplexDtlSumResult> _rtn;

                _rtn = __DataList.Where(q => q.wReportType == "F_CashPointExpSum").ToList();
                if (_rtn.Count() > 0) {
                    txtPointHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtPointCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtPointPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtPointAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtPointKRW.Value = _rtn.FirstOrDefault().wKRW;

                    txtExpHKD_Total.Value = _rtn.FirstOrDefault().wExpHKD;
                    txtExpCNY_Total.Value = _rtn.FirstOrDefault().wExpCNY;
                    txtExpPHP_Total.Value = _rtn.FirstOrDefault().wExpPHP;
                    txtExpAUD_Total.Value = _rtn.FirstOrDefault().wExpAUD;
                    txtExpKRW_Total.Value = _rtn.FirstOrDefault().wExpKRW;
                }

                _rtn = __DataList.Where(q => q.wReportType == "F_PointSum" && q.wDrinkGrp == '0').ToList();
                if (_rtn.Count() > 0) {
                    txtSharePointHKD_Total.Value = _rtn.FirstOrDefault().wHKD;
                    txtSharePointCNY_Total.Value = _rtn.FirstOrDefault().wCNY;
                    txtSharePointPHP_Total.Value = _rtn.FirstOrDefault().wPHP;
                    txtSharePointAUD_Total.Value = _rtn.FirstOrDefault().wAUD;
                    txtSharePointKRW_Total.Value = _rtn.FirstOrDefault().wKRW;
                }

                _rtn = __DataList.Where(q => q.wReportType == "F_PointSum" && q.wDrinkGrp == '1').ToList();
                if (_rtn.Count() > 0) {
                    txtNonSharePointHKD_Total.Value = _rtn.FirstOrDefault().wHKD;
                    txtNonSharePointCNY_Total.Value = _rtn.FirstOrDefault().wCNY;
                    txtNonSharePointPHP_Total.Value = _rtn.FirstOrDefault().wPHP;
                    txtNonSharePointAUD_Total.Value = _rtn.FirstOrDefault().wAUD;
                    txtNonSharePointKRW_Total.Value = _rtn.FirstOrDefault().wKRW;
                }

                CheckField(txtPointHKD);
                CheckField(txtPointCNY);
                CheckField(txtPointPHP);
                CheckField(txtPointAUD);
                CheckField(txtPointKRW);

                CheckField(txtExpHKD_Total);
                CheckField(txtExpCNY_Total);
                CheckField(txtExpPHP_Total);
                CheckField(txtExpAUD_Total);
                CheckField(txtExpKRW_Total);

                CheckField(txtSharePointHKD_Total);
                CheckField(txtSharePointCNY_Total);
                CheckField(txtSharePointPHP_Total);
                CheckField(txtSharePointAUD_Total);
                CheckField(txtSharePointKRW_Total);

                CheckField(txtNonSharePointHKD_Total);
                CheckField(txtNonSharePointCNY_Total);
                CheckField(txtNonSharePointPHP_Total);
                CheckField(txtNonSharePointAUD_Total);
                CheckField(txtNonSharePointKRW_Total);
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
