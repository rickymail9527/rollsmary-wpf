using System;
using System.Drawing;
using System.Linq;

using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System.Collections.Generic;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummaryFoodDrinkBF_V2.
    /// </summary>
    public partial class AtRptSalarySummaryFoodDrinkBF_V2 : DataDynamics.ActiveReports.ActiveReport {
        private string _previousAgentCd = "";
        private List<GetRptLangResult> __LangLst;
        private List<GetCountryListResult> __RegionLst;
        private string __LangCode = "HKG";
        private string __YearMth = "";
        public AtRptSalarySummaryFoodDrinkBF_V2() {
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
            _previousAgentCd = "";
        }

        public void SetLang(string _YearMth, string _LangCode, List<GetRptLangResult> _LangList) {
            __YearMth = _YearMth;
            __LangCode = _LangCode;
            __LangLst = _LangList;
        }

        private void detail_Format(object sender, EventArgs e) {
            if (_previousAgentCd == this.Fields["wAgentCode"].Value.ToString()) {
                //this.Fields["wAgentCode"].Value = "";
                this.txtwDnAgentCode.Text = "";
                this.textBox1.Text = "";
            }

            _previousAgentCd = this.Fields["wAgentCode"].Value.ToString();

            CheckField(wBalNonShare);
            CheckField(wBalShare);
            CheckField(wInAmtNonShare);
            CheckField(wInAmtShare);
            CheckField(wTotSetAmtNonShare);
            CheckField(wTotSetAmtShare);
        }

        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "Èf" || _text == "$" || _text == "0Èf" || _text == "0$") {
                txb.Text = string.Empty;
            } else {
                if (_text.Contains("-")) txb.ForeColor = Color.Red;
            }
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
            CheckField(swBalNonShare);
            CheckField(swBalShare);
            CheckField(swInAmtNonShare);
            CheckField(swInAmtShare);
            CheckField(swTotSetAmtNonShare);
            CheckField(swTotSetAmtShare);
        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            //CheckField(awBalNonShare);
            //CheckField(awBalShare);
            //CheckField(awInAmtNonShare);
            //CheckField(awInAmtShare);
            //CheckField(awTotSetAmtNonShare);
            //CheckField(awTotSetAmtShare);
        }
        public void SetRegion(List<GetCountryListResult> pCountryLst) {
            __RegionLst = pCountryLst;
        }
        private void groupHeader2_Format(object sender, EventArgs e) {

        }

        private void pageHeader_Format(object sender, EventArgs e) {
            txtTitleName.Text = GetRptTranslatedCode(__LangCode, "txtTitleName", "", txtTitleName.Text, "rFoodDrinkBF");            
            if (__LangCode.ToString() == "zh-TW" || __LangCode.ToString() == "ja-JP" || __LangCode.ToString() == "ko-KR") {
                    txtTitleName.Text = txtTitleName.Text.Replace("<wYear>", __YearMth.Substring(0, 4));
                txtTitleName.Text = txtTitleName.Text.Replace("<wMonth>", __YearMth.Substring(4, 2));
            } else {
                DateTime _sDate = DateTime.ParseExact(__YearMth.Substring(0, 4) + "-" + __YearMth.Substring(4, 2) + "-01", ConstantString.STR_DATE,
                               System.Globalization.CultureInfo.InvariantCulture);
                string _sYearMth = _sDate.ToString("MMMM, yyyy", System.Globalization.CultureInfo.CreateSpecificCulture("en-US"));
                txtTitleName.Text = txtTitleName.Text.Replace("<MMM-YYYY>", _sYearMth);
            }
            lblAccount.Text = GetRptTranslatedCode(__LangCode, "txtAccount", "", lblAccount.Text);
            lblFullName.Text = GetRptTranslatedCode(__LangCode, "txtFullName", "", lblFullName.Text);
            lblShareDrink.Text = GetRptTranslatedCode(__LangCode, "txtShareDrink", "", lblShareDrink.Text);
            lblNonShareDrink.Text = GetRptTranslatedCode(__LangCode, "txtNonShareDrink", "", lblNonShareDrink.Text);
            lblShareDrinkUsed.Text = GetRptTranslatedCode(__LangCode, "txtShareDrinkUsed", "", lblShareDrinkUsed.Text);
            lblNonShareDrinkUsed.Text = GetRptTranslatedCode(__LangCode, "txtNonShareDrinkUsed", "", lblNonShareDrinkUsed.Text);
            lblShareDrinkBal.Text = GetRptTranslatedCode(__LangCode, "txtShareDrinkBal", "", lblShareDrinkBal.Text);
            lblNonShareDrinkBal.Text = GetRptTranslatedCode(__LangCode, "txtNonShareDrinkBal", "", lblNonShareDrinkBal.Text);
            lblYearMth.Text = GetRptTranslatedCode(__LangCode, "txtYearMth", "", lblYearMth.Text);
            lblDueDate.Text = GetRptTranslatedCode(__LangCode, "txtDueDate", "", lblDueDate.Text);
            lblRemark.Text = GetRptTranslatedCode(__LangCode, "txtRemark", "", lblRemark.Text);
            lblPage.Text = GetRptTranslatedCode(__LangCode, "txtPage", ":", lblPage.Text);
            lblTotal.Text = GetRptTranslatedCode(__LangCode, "txtTotal", ":", lblTotal.Text);

        }
        private string GetRptTranslatedCode(string pLang, string pFieldName, string pAddIn = "", string pDefaultValue = "", string pType = "GLOBAL") {
            string _rtn = string.Empty;
            _rtn = pDefaultValue;
            if (__LangLst.Count() > 0) {
                if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).FirstOrDefault().wValue;
                    _rtn += pAddIn;
                } else if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").FirstOrDefault().wValue;
                    _rtn += pAddIn;
                }
            }
            return _rtn;
        }

        private void pageFooter_Format(object sender, EventArgs e) {
            txtExtraRemark.Text = GetRptTranslatedCode(__LangCode, "txtRemark", "", txtExtraRemark.Text, "rFoodDrinkBF");
        }

        private void grpLocationGrpHeader_Format(object sender, EventArgs e) {
            string _value = wLocationGrp.Text;
            if (_value != null) {
                var _lst = __RegionLst.Where(q => q.wLocationGrp == _value).FirstOrDefault();
                txtLocationGrpName.Text = _lst.wTitle;
            } else {
                grpLocationGrpHeader.Visible = false;
            }
        }


    }
}
