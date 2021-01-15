using System;
using System.Collections;
using System.ComponentModel;
using System.Linq;
using System.Drawing;
using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.Infos.Report;
using RollsMary.Data.DataContext.ReportContext;
using System.Collections.Generic;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummayDownDTL_V2.
    /// </summary>
    public partial class AtRptSalarySummaryDownDtl_V2 : DataDynamics.ActiveReports.ActiveReport {
        //private List<GetRptLangResult> __LangLst;
        private Dictionary<string, string> __LangDict;
        private List<GetCountryListResult> __RegionLst;
        private string __LangCode = "HKG";
        private string __YearMth = "";
        //private List<spqGetMthEndRptResult> __SubDataList;
        public AtRptSalarySummaryDownDtl_V2() {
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
            txtTitleName.DataField = "";
            txtTitleName.Text = "";
        }

        //public void SetParam(List<spqGetMthEndRptResult> _SubDatalst)
        //{
        //    __SubDataList = _SubDatalst;
        //}
        public void SetLang(string _YearMth, string _LangCode, Dictionary<string, string> _LangDict) {
            __YearMth = _YearMth;
            __LangCode = _LangCode;
            __LangDict = _LangDict;
        }
        public void SetRegion(List<GetCountryListResult> pCountryLst) {
            __RegionLst = pCountryLst;
        }
        private void detail_Format(object sender, EventArgs e) {
            CheckField(wAllComm);
            CheckField(wAllRoll);
            CheckField(wAllDrink);
            CheckField(wC_Comm);
            CheckField(wC_Drink);
            CheckField(wC_Roll);
            CheckField(wCI_Comm);
            CheckField(wS_Comm);
            //CheckField(wCI_Drink);
            //CheckField(wCI_Roll);
            CheckField(wI_Comm);
            CheckField(wI_Drink);
            CheckField(wI_Roll);
            CheckField(wS_Drink);
            CheckField(wS_Roll);

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            CheckField(gAllComm);
            CheckField(gAllRoll);
            CheckField(gAllDrink);
            CheckField(gwC_Comm);
            CheckField(gwC_Drink);
            CheckField(gwC_Roll);
            CheckField(gwCI_Comm);
            CheckField(gwS_Comm);
            //CheckField(gwCI_Drink);
            //CheckField(gwCI_Roll);
            CheckField(gwI_Comm);
            CheckField(gwI_Drink);
            CheckField(gwI_Roll);
            CheckField(gwS_Drink);
            CheckField(gwS_Roll);

        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            CheckField(fAllComm);
            CheckField(fAllRoll);
            CheckField(fAllDrink);
            CheckField(fwC_Comm);
            CheckField(fwC_Drink);
            CheckField(fwC_Roll);
            CheckField(fwCI_Comm);
            CheckField(fwS_Comm);
            //CheckField(fwCI_Drink);
            //CheckField(fwCI_Roll);
            CheckField(fwI_Comm);
            CheckField(fwI_Drink);
            CheckField(fwI_Roll);
            CheckField(fwS_Drink);
            CheckField(fwS_Roll);

        }

        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
                txb.Text = string.Empty;
            } else {
                if (_text.Contains("-"))
                    txb.ForeColor = Color.Red;
                else
                    txb.ForeColor = Color.Black;

            }
        }

        private void grpDnAgentCodeHeader_Format(object sender, EventArgs e) {

        }

        private void pageHeader_Format(object sender, EventArgs e) {
            /*
            lblAgent.Text = GetRptTranslatedCode(__LangCode, "txtAgent", "", txtTitleName.Text);
            lblFullName.Text = GetRptTranslatedCode(__LangCode, "txtFullName", "", lblFullName.Text);
            lblC_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollC", "", lblC_Roll.Text);
            lblS_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollS", "", lblS_Roll.Text);
            lblI_Roll.Text = GetRptTranslatedCode(__LangCode, "txtRollI", "", lblI_Roll.Text);
            lblAccRolling.Text = GetRptTranslatedCode(__LangCode, "txtAccRolling", "", lblAccRolling.Text);
            lblC_Comm.Text = GetRptTranslatedCode(__LangCode, "txtC_Comm", "", lblC_Comm.Text);
            lblS_Comm.Text = GetRptTranslatedCode(__LangCode, "txtS_Comm", "", lblS_Comm.Text);
            lblI_Comm.Text = GetRptTranslatedCode(__LangCode, "txtI_Comm", "", lblI_Comm.Text);
            lblCI_Comm.Text = GetRptTranslatedCode(__LangCode, "txtCI_Comm", "", lblCI_Comm.Text);
            lblTotalComm.Text = GetRptTranslatedCode(__LangCode, "txtTotalComm", "", lblTotalComm.Text);
            lblC_Drink.Text = GetRptTranslatedCode(__LangCode, "txtC_Drink", "", lblC_Drink.Text);
            lblS_Drink.Text = GetRptTranslatedCode(__LangCode, "txtS_Drink", "", lblS_Drink.Text);
            lblI_Drink.Text = GetRptTranslatedCode(__LangCode, "txtI_Drink", "", lblI_Drink.Text);
            lblTotalDrink.Text = GetRptTranslatedCode(__LangCode, "txtTotalDrink", "", lblTotalDrink.Text);
            lblPage.Text = GetRptTranslatedCode(__LangCode, "txtPage", ":", lblPage.Text);
            txtTotal.Text = GetRptTranslatedCode(__LangCode, "txtTotal", ":", txtTotal.Text);
            txtGrandTotal.Text = GetRptTranslatedCode(__LangCode, "txtGrandTotal", ":", txtGrandTotal.Text);
            */
            lblAgent.Text = __LangDict["txtAgent"];
            lblFullName.Text = __LangDict["txtFullName"];
            lblC_Roll.Text = __LangDict["txtRollC"];
            lblS_Roll.Text = __LangDict["txtRollS"];
            lblI_Roll.Text = __LangDict["txtRollI"];
            lblAccRolling.Text = __LangDict["txtAccRolling"];
            lblC_Comm.Text = __LangDict["txtC_Comm"];
            lblS_Comm.Text = __LangDict["txtS_Comm"];
            lblI_Comm.Text = __LangDict["txtI_Comm"];
            lblCI_Comm.Text = __LangDict["txtCI_Comm"];
            lblTotalComm.Text = __LangDict["txtTotalComm"];
            lblC_Drink.Text = __LangDict["txtC_Drink"];
            lblS_Drink.Text = __LangDict["txtS_Drink"];
            lblI_Drink.Text = __LangDict["txtI_Drink"];
            lblTotalDrink.Text = __LangDict["txtTotalDrink"];
            lblPage.Text = __LangDict["txtPage"] + ":";
            txtTotal.Text = __LangDict["txtTotal"] + ":";
            txtGrandTotal.Text = __LangDict["txtGrandTotal"] + ":";
        }

        /*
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
        */

        private void reportHeader1_Format(object sender, EventArgs e) {
            // txtTitleName.Text = GetRptTranslatedCode(__LangCode, "txtTitleName", "", txtTitleName.Text, "rSalarySummaryDnDtl");
            txtTitleName.Text = __LangDict["txtTitleName"];
            if (__LangCode.ToString() == "zh-TW" || __LangCode.ToString() == "ja-JP" || __LangCode.ToString() == "ko-KR") {                
                txtTitleName.Text = txtTitleName.Text.Replace("<wYear>", __YearMth.Substring(0, 4));
                txtTitleName.Text = txtTitleName.Text.Replace("<wMonth>", __YearMth.Substring(4, 2));
            } else {
                DateTime _sDate = DateTime.ParseExact(__YearMth.Substring(0, 4) + "-" + __YearMth.Substring(4, 2) + "-01", ConstantString.STR_DATE,
                               System.Globalization.CultureInfo.InvariantCulture);
                string _sYearMth = _sDate.ToString("MMMM, yyyy", System.Globalization.CultureInfo.CreateSpecificCulture("en-US"));
                txtTitleName.Text = txtTitleName.Text.Replace("<MMM-YYYY>", _sYearMth);
            }
        }

        private void grpLocationGrpHeader_Format(object sender, EventArgs e) {
            string _value = wLocationGrp.Text;
            if (_value != null) {
                var _lst = __RegionLst.Where(q => q.wLocationGrp == _value).FirstOrDefault();
                txtLocationGrpName.Text = _lst.wTitle;
            } else {
                grpLocationGrpHeader.Visible = false;
                grpCurrCodeHeader.Visible = false;
            }
        }

        private void grpCurrCodeHeader_Format(object sender, EventArgs e) {

        }
    }
}
