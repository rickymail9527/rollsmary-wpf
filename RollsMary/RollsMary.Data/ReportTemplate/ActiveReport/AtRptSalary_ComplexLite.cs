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
    public partial class AtRptSalary_ComplexLite : DataDynamics.ActiveReports.ActiveReport {
        private List<GetMthEndRpt_ComplexResult> __SubDataList;
        private string __LangCode = "HKG";
        private string __YearMth = "";
        private string __Type = "";
        public AtRptSalary_ComplexLite() {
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

        public void SetParam(List<GetMthEndRpt_ComplexResult> _SubDatalst, string _YearMth, string _LangCode) {
            __SubDataList = _SubDatalst;
            __YearMth = _YearMth;
            __LangCode = _LangCode;            
        }
        private void detail_Format(object sender, EventArgs e) {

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

        private void pageHeader_Format(object sender, EventArgs e) {
            if (__SubDataList.Count() > 0) {
                List<GetMthEndRpt_ComplexResult> _rtn;
                //贈送積分
                _rtn = __SubDataList.Where(q => q.wType == "Bonus").ToList();
                if (_rtn.Count() > 0) {
                    txtBonusHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtBonusHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtBonusPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtBonusAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtBonusKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                //月息積分
                _rtn = __SubDataList.Where(q => q.wType == "MthIntDrink").ToList();
                if (_rtn.Count() > 0) {
                    txtMthIntDrinkHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtMthIntDrinkHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtMthIntDrinkPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtMthIntDrinkAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtMthIntDrinkKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                //前累積分
                _rtn = __SubDataList.Where(q => q.wType == "BFDrink").ToList();
                if (_rtn.Count() > 0) {
                    txtBFDrinkHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtBFDrinkHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtBFDrinkPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtBFDrinkAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtBFDrinkKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                //本月積分
                _rtn = __SubDataList.Where(q => q.wType == "CurTotDrink").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTotDrinkHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtCurTotDrinkHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtCurTotDrinkPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtCurTotDrinkAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtCurTotDrinkKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                //前累欠費
                _rtn = __SubDataList.Where(q => q.wType == "BFExp").ToList();
                if (_rtn.Count() > 0) {
                    txtBFExpHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtBFExpHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtBFExpPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtBFExpAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtBFExpKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                //消費
                _rtn = __SubDataList.Where(q => q.wType == "CurTotExp").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTotExpHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtCurTotExpHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtCurTotExpPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtCurTotExpAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtCurTotExpKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                //卡消費
                _rtn = __SubDataList.Where(q => q.wType == "CurTotExp_Card").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTotExp_CardHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtCurTotExp_CardHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtCurTotExp_CardPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtCurTotExp_CardAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtCurTotExp_CardKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                //超額消費
                _rtn = __SubDataList.Where(q => q.wType == "ExpRemain").ToList();
                if (_rtn.Count() > 0) {
                    txtExpRemainHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtExpRemainHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtExpRemainPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtExpRemainAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtExpRemainKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                //積分結餘
                _rtn = __SubDataList.Where(q => q.wType == "DrinkRemain").ToList();
                if (_rtn.Count() > 0) {
                    txtDrinkRemainHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtDrinkRemainHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtDrinkRemainPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtDrinkRemainAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtDrinkRemainKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                /*
                _rtn = __SubDataList.Where(q => q.wType == "HPoint").ToList();
                if (_rtn.Count() > 0) {
                    txtHPointHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtHPointPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtHPointAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtHPointKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "HComm").ToList();
                if (_rtn.Count() > 0) {
                    txtHCommHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtHCommPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtHCommAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtHCommKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                 */
                /*
                // 積分結餘
                txtDrinkBalHKD.Value = Convert.ToDouble(txtDrinkRemainHKD.Value ?? 0) + Convert.ToDouble(txtHPointHKD.Value ?? 0) - Convert.ToDouble(txtExpRemainHKD.Value ?? 0);
                txtDrinkBalHKDNonShare.Value = Convert.ToDouble(txtDrinkRemainHKDNonShare.Value ?? 0) - Convert.ToDouble(txtExpRemainHKDNonShare.Value ?? 0);
                txtDrinkBalPHP.Value = Convert.ToDouble(txtDrinkRemainPHP.Value ?? 0) + Convert.ToDouble(txtHPointPHP.Value ?? 0) - Convert.ToDouble(txtExpRemainPHP.Value ?? 0);
                txtDrinkBalAUD.Value = Convert.ToDouble(txtDrinkRemainAUD.Value ?? 0) + Convert.ToDouble(txtHPointAUD.Value ?? 0) - Convert.ToDouble(txtExpRemainAUD.Value ?? 0);
                txtDrinkBalKRW.Value = Convert.ToDouble(txtDrinkRemainKRW.Value ?? 0) + Convert.ToDouble(txtHPointKRW.Value ?? 0) - Convert.ToDouble(txtExpRemainKRW.Value ?? 0);
                
                */
                /*
                _rtn = __SubDataList.Where(q => q.wType == "DrinkBal").ToList();
                if (_rtn.Count() > 0) {
                    txtDrinkBalHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtDrinkBalHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                    txtDrinkBalPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtDrinkBalAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtDrinkBalKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "Penalty").ToList();
                if (_rtn.Count() > 0) {
                    txtPenaltyHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtPenaltyCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtPenaltyPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtPenaltyAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtPenaltyKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "PenaltyDeduct").ToList();
                if (_rtn.Count() > 0) {
                    txtPenaltyDeductHKD.Value = _rtn.FirstOrDefault().wHKD;
                 //   txtPenaltyDeductCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtPenaltyDeductPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtPenaltyDeductAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtPenaltyDeductKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "FxDiff").ToList();
                if (_rtn.Count() > 0) {
                    txtCommPaidHKD.Value = _rtn.FirstOrDefault().wHKD;
                    txtFxDiffCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtFxDiffPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtFxDiffAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtFxDiffKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "DrinkToCash").ToList();
                if (_rtn.Count() > 0) {
                    txtDrinkToCashHKD.Value = _rtn.FirstOrDefault().wHKD;
                //    txtDrinkToCashCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtDrinkToCashPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtDrinkToCashAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtDrinkToCashKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                _rtn = __SubDataList.Where(q => q.wType == "CommPaid").ToList();
                if (_rtn.Count() > 0) {
                    txtCommPaidHKD.Value = _rtn.FirstOrDefault().wHKD;
               //     txtCommPaidCNY.Value = _rtn.FirstOrDefault().wCNY;
                    txtCommPaidPHP.Value = _rtn.FirstOrDefault().wPHP;
                    txtCommPaidAUD.Value = _rtn.FirstOrDefault().wAUD;
                    txtCommPaidKRW.Value = _rtn.FirstOrDefault().wKRW;
                }
                */

                DataDynamics.ActiveReports.ControlCollection c = new ControlCollection(pageHeader);
                c = (sender as DataDynamics.ActiveReports.Section).Controls;
                foreach (ARControl ctl in c) {
                    if (ctl.Name.Contains("txt") &&
                        (ctl.Name.Contains("HKD") || ctl.Name.Contains("CNY") ||
                            ctl.Name.Contains("PHP") || ctl.Name.Contains("AUD") || ctl.Name.Contains("KRW"))) {
                        DataDynamics.ActiveReports.TextBox t = (DataDynamics.ActiveReports.TextBox)ctl;
                        CheckField(t);
                    }
                }

            }

        }
        private void reportHeader1_Format(object sender, EventArgs e) {

        }

        private void groupFooter1_Format(object sender, EventArgs e) {

        }
    }
}
