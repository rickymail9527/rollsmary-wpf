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
    public partial class AtRptSalary_ComplexLite_V2 : DataDynamics.ActiveReports.ActiveReport {
        //private List<GetMthEndRpt_ComplexResult> __SubDataList;
        private List<GetFoodDrinkBalSummaryForReportResult> __SubDataList;
        private string __LangCode = "HKG";
        private string __YearMth = "";
        private string __Type = "";
        public AtRptSalary_ComplexLite_V2() {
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

        public void SetParam(List<GetFoodDrinkBalSummaryForReportResult> _SubDatalst, string _YearMth, string _LangCode) {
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
                List<GetFoodDrinkBalSummaryForReportResult> _rtn;
                //贈送積分
                //_rtn = __SubDataList.Where(q => q.wProcessType == "Bonus").ToList();
                //if (_rtn.Count() > 0) {
                //    txtBonusHKD.Value = _rtn.FirstOrDefault().wHKD;
                //    txtBonusHKDNonShare.Value = _rtn.FirstOrDefault().wHKD_NonShare;
                //    txtBonusPHP.Value = _rtn.FirstOrDefault().wPHP;
                //    txtBonusAUD.Value = _rtn.FirstOrDefault().wAUD;
                //    txtBonusKRW.Value = _rtn.FirstOrDefault().wKRW;
                //}
                //月息積分
                _rtn = __SubDataList.Where(q => q.wProcessType == "MTHINT_POINT").ToList();
                if (_rtn.Count() > 0) {
                    txtMthIntDrinkHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtMthIntDrinkCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                    txtMthIntDrinkHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtMthIntDrinkCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtMthIntDrinkPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtMthIntDrinkHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtMthIntDrinkCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                    txtMthIntDrinkAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtMthIntDrinkHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtMthIntDrinkCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtMthIntDrinkKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtMthIntDrinkCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
                }
                //前累積分
                _rtn = __SubDataList.Where(q => q.wProcessType == "BF_POINT").ToList();
                if (_rtn.Count() > 0) {
                    txtBFDrinkHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtBFDrinkCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                    txtBFDrinkHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtBFDrinkCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtBFDrinkPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtBFDrinkHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtBFDrinkCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                    txtBFDrinkAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtBFDrinkHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtBFDrinkCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtBFDrinkKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtBFDrinkCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
                }
                //本月積分
                _rtn = __SubDataList.Where(q => q.wProcessType == "CURRENT_POINT").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTotDrinkHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtCurTotDrinkCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                    txtCurTotDrinkHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtCurTotDrinkCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtCurTotDrinkPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtCurTotDrinkHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtCurTotDrinkCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                    txtCurTotDrinkAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtCurTotDrinkHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtCurTotDrinkCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtCurTotDrinkKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtCurTotDrinkCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
                }
                //前累欠費
                _rtn = __SubDataList.Where(q => q.wProcessType == "BF_EXP").ToList();
                if (_rtn.Count() > 0) {
                    txtBFExpHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtBFExpCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                    txtBFExpHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtBFExpCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtBFExpPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtBFExpHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtBFExpCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                    txtBFExpAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtBFExpHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtBFExpCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtBFExpKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtBFExpCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
                }
                //前累卡欠費
                _rtn = __SubDataList.Where(q => q.wProcessType == "BF_EXP_CARD").ToList();
                if (_rtn.Count() > 0) {
                    txtBFExp_CardHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtBFExp_CardCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                    txtBFExp_CardHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtBFExp_CardCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtBFExp_CardPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtBFExp_CardHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtBFExp_CardCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                    txtBFExp_CardAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtBFExp_CardHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtBFExp_CardCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtBFExp_CardKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtBFExp_CardCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
                }
                //消費
                _rtn = __SubDataList.Where(q => q.wProcessType == "CUR_EXP").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTotExpHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtCurTotExpCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                    txtCurTotExpHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtCurTotExpCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtCurTotExpPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtCurTotExpHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtCurTotExpCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                    txtCurTotExpAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtCurTotExpHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtCurTotExpCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtCurTotExpKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtCurTotExpCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
                }
                //卡消費
                _rtn = __SubDataList.Where(q => q.wProcessType == "CUR_EXP_CARD").ToList();
                if (_rtn.Count() > 0) {
                    txtCurTotExp_CardHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtCurTotExp_CardCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                    txtCurTotExp_CardHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtCurTotExp_CardCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtCurTotExp_CardPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtCurTotExp_CardHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtCurTotExp_CardCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                    txtCurTotExp_CardAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtCurTotExp_CardHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtCurTotExp_CardCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtCurTotExp_CardKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtCurTotExp_CardCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
                }
                //超額消費
                _rtn = __SubDataList.Where(q => q.wProcessType == "EXP_REMAIN").ToList();
                if (_rtn.Count() > 0) {
                    txtExpRemainHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtExpRemainCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                    txtExpRemainHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtExpRemainCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtExpRemainPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtExpRemainHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtExpRemainCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                    txtExpRemainAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtExpRemainHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtExpRemainCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtExpRemainKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtExpRemainCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
                }
                //積分結餘
                _rtn = __SubDataList.Where(q => q.wProcessType == "POINT_REMAIN").ToList();
                if (_rtn.Count() > 0) {
                    txtDrinkRemainHKD_M.Value = _rtn.FirstOrDefault().wMacau_HKD_Share;
                    txtDrinkRemainCNY_M.Value = _rtn.FirstOrDefault().wMacau_CNY_Share;

                    txtDrinkRemainHKDNonShare_M.Value = _rtn.FirstOrDefault().wMacau_HKD_NonShare;
                    txtDrinkRemainCNYNonShare_M.Value = _rtn.FirstOrDefault().wMacau_CNY_NonShare;

                    txtDrinkRemainPHP_P.Value = _rtn.FirstOrDefault().wPhilips_PHP;
                    txtDrinkRemainHKD_P.Value = _rtn.FirstOrDefault().wPhilips_HKD;
                    txtDrinkRemainCNY_P.Value = _rtn.FirstOrDefault().wPhilips_CNY;

                    txtDrinkRemainAUD_A.Value = _rtn.FirstOrDefault().wAust_AUD;
                    txtDrinkRemainHKD_A.Value = _rtn.FirstOrDefault().wAust_HKD;
                    txtDrinkRemainCNY_A.Value = _rtn.FirstOrDefault().wAust_CNY;

                    txtDrinkRemainKRW_K.Value = _rtn.FirstOrDefault().wKorea_KRW;
                    txtDrinkRemainCNY_K.Value = _rtn.FirstOrDefault().wKorea_CNY;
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
