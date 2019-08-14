using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;


namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummayDownDTL_V2.
    /// </summary>
    public partial class AtRptSalaryStatement_UE_DnLine : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptLangResult> __LangList;
        private string __LangCode = "zh-TW";

        public AtRptSalaryStatement_UE_DnLine() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);
            //txtTitleName.DataField = "";
            //txtTitleName.Text = "";
        }

        public void SetParam(List<GetRptLangResult> _LangList, string pLangCode) {
            __LangList = _LangList;
            __LangCode = pLangCode;

            //if (pLangCode == "en-GB") {
            //    tbTranditionalChinese.Text = "";
            //    tbEnglish.Text = "✓";
            //} else if (pLangCode == "ko-KR") {
            //    tbTranditionalChinese.Text = "";
            //    tbKorean.Text = "✓";
            //} else if (pLangCode == "ja-JP") {
            //    tbTranditionalChinese.Text = "";
            //    tbJapanese.Text = "✓";
            //} else if (pLangCode == "th-TH") {
            //    tbTranditionalChinese.Text = "";
            //    tbThailand.Text = "✓";
            //}
            //Change OutputFormat by LangCode 
            ChangeOutputFormat(wC_Roll);
            ChangeOutputFormat(wMI_Roll);
            ChangeOutputFormat(wS_Roll);
            ChangeOutputFormat(wI_Roll);
            ChangeOutputFormat(wAllRoll);
            ChangeOutputFormat(gwC_Roll);
            ChangeOutputFormat(gwMI_Roll);
            ChangeOutputFormat(gwS_Roll);
            ChangeOutputFormat(gwI_Roll);
            ChangeOutputFormat(gAllRoll);
            BindingLangList();
        }

        private void BindingLangList() {
            //txtTranditionalChinese.Text = __LangList.Where(w => w.wFieldName == "txtTranditionalChinese").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtSimplifiedChinese.Text = __LangList.Where(w => w.wFieldName == "txtSimplifiedChinese").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtEnglish.Text = __LangList.Where(w => w.wFieldName == "txtEnglish").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtKorean.Text = __LangList.Where(w => w.wFieldName == "txtKorean").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtJapanese.Text = __LangList.Where(w => w.wFieldName == "txtJapanese").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtThailand.Text = __LangList.Where(w => w.wFieldName == "txtThailand").Select(s => s.wValue).FirstOrDefault() ?? "";

            //txtMacau.Text = __LangList.Where(w => w.wFieldName == "txtMacau").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtPhilippines.Text = __LangList.Where(w => w.wFieldName == "txtPhilippines").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtAustralia.Text = __LangList.Where(w => w.wFieldName == "txtAustralia").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtKorea.Text = __LangList.Where(w => w.wFieldName == "txtKorea").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtUnitedStates.Text = __LangList.Where(w => w.wFieldName == "txtUnitedStates").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtItaly.Text = __LangList.Where(w => w.wFieldName == "txtItaly").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtCambodia.Text = __LangList.Where(w => w.wFieldName == "txtCambodia").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtMalaysia.Text = __LangList.Where(w => w.wFieldName == "txtMalaysia").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtVietnam.Text = __LangList.Where(w => w.wFieldName == "txtVietnam").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtSingapore.Text = __LangList.Where(w => w.wFieldName == "txtSingapore").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtCzechRepublic.Text = __LangList.Where(w => w.wFieldName == "txtCzechRepublic").Select(s => s.wValue).FirstOrDefault() ?? "";

            txtTitle.Text = __LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAgent.Text = __LangList.Where(w => w.wFieldName == "txtAgent").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtName.Text = __LangList.Where(w => w.wFieldName == "txtName").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCashRolling.Text = __LangList.Where(w => w.wFieldName == "txtCashRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtMthIntRolling.Text = __LangList.Where(w => w.wFieldName == "txtMthIntRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCapitalRolling.Text = __LangList.Where(w => w.wFieldName == "txtCapitalRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtIOURolling.Text = __LangList.Where(w => w.wFieldName == "txtIOURolling").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotal.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotal_1.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotal_2.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
            // txtTotal_3.Text = __LangList.Where(w => w.wFieldName == "txtTotal").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCashCommission.Text = __LangList.Where(w => w.wFieldName == "txtCashCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtMthIntCommission.Text = __LangList.Where(w => w.wFieldName == "txtMthIntCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCapitalCommission.Text = __LangList.Where(w => w.wFieldName == "txtCapitalCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtIOUCommission.Text = __LangList.Where(w => w.wFieldName == "txtIOUCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
            // txtCashPoints.Text = __LangList.Where(w => w.wFieldName == "txtCashPoints").Select(s => s.wValue).FirstOrDefault() ?? "";
            // txtMthIntPoints.Text = __LangList.Where(w => w.wFieldName == "txtMthIntPoints").Select(s => s.wValue).FirstOrDefault() ?? "";
            // txtCapitalPoints.Text = __LangList.Where(w => w.wFieldName == "txtCapitalPoints").Select(s => s.wValue).FirstOrDefault() ?? "";
            //txtIOUPoints.Text = __LangList.Where(w => w.wFieldName == "txtIOUPoints").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtRolling.Text = __LangList.Where(w => w.wFieldName == "txtRolling").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCommission.Text = __LangList.Where(w => w.wFieldName == "txtCommission").Select(s => s.wValue).FirstOrDefault() ?? "";
            // txtPoints.Text = __LangList.Where(w => w.wFieldName == "txtPoints").Select(s => s.wValue).FirstOrDefault() ?? "";

            lblPage.Text = __LangList.Where(w => w.wFieldName == "txtPage").Select(s => s.wValue).FirstOrDefault() ?? "";
        }

        private void ChangeOutputFormat(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            if (__LangCode == "en-GBS") {
                txb.OutputFormat = "#,###.##(TenK);-#,###.##(TenK)";
            } else if (__LangCode == "ko-KR") {
                txb.OutputFormat = "#,###.##(만);-#,###.##(만)";
            } else if (__LangCode == "ja-JP") {
                txb.OutputFormat = "#,###.##(万);-#,###.##(万)";
            } else if (__LangCode == "th-TH") {
                txb.OutputFormat = "#,###.##(หมื่น);-#,###.##(หมื่น)";
            }
        }


        private void detail_Format(object sender, EventArgs e) {
            CheckField(wAllComm);
            CheckField(wAllRoll);
            //CheckField(wAllDrink);
            CheckField(wC_Comm);
            //CheckField(wC_Drink);
            CheckField(wC_Roll);
            CheckField(wMI_Comm);
            //CheckField(wMI_Drink);
            CheckField(wMI_Roll);
            CheckField(wS_Comm);
            //CheckField(wS_Drink);
            CheckField(wS_Roll);
            CheckField(wI_Comm);
            //CheckField(wI_Drink);
            CheckField(wI_Roll);

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            CheckField(gAllComm);
            CheckField(gAllRoll);
            //CheckField(gAllDrink);
            CheckField(gwC_Comm);
            //CheckField(gwC_Drink);
            CheckField(gwC_Roll);
            //CheckField(gwCI_Comm);
            CheckField(gwS_Comm);
            //CheckField(gwCI_Drink);
            //CheckField(gwCI_Roll);
            CheckField(gwI_Comm);
            //CheckField(gwI_Drink);
            CheckField(gwI_Roll);
            //CheckField(gwS_Drink);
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
            if (string.IsNullOrEmpty(_text) || _text == "(TenK)" || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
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
            //lblAgent.Text = __LangDict["txtAgent"];
            //lblFullName.Text = __LangDict["txtFullName"];
            //lblC_Roll.Text = __LangDict["txtRollC"];
            //lblS_Roll.Text = __LangDict["txtRollS"];
            //lblI_Roll.Text = __LangDict["txtRollI"];
            //lblAccRolling.Text = __LangDict["txtAccRolling"];
            //lblC_Comm.Text = __LangDict["txtC_Comm"];
            //lblS_Comm.Text = __LangDict["txtS_Comm"];
            //lblI_Comm.Text = __LangDict["txtI_Comm"];
            ////lblCI_Comm.Text = __LangDict["txtCI_Comm"];
            //lblTotalComm.Text = __LangDict["txtTotalComm"];
            //lblC_Drink.Text = __LangDict["txtC_Drink"];
            //lblS_Drink.Text = __LangDict["txtS_Drink"];
            //lblI_Drink.Text = __LangDict["txtI_Drink"];
            //lblTotalDrink.Text = __LangDict["txtTotalDrink"];
            //lblPage.Text = __LangDict["txtPage"] + ":";
            //txtTotal.Text = __LangDict["txtTotal"] + ":";
            //txtGrandTotal.Text = __LangDict["txtGrandTotal"] + ":";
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
            //// txtTitleName.Text = GetRptTranslatedCode(__LangCode, "txtTitleName", "", txtTitleName.Text, "rSalarySummaryDnDtl");
            //txtTitleName.Text = __LangDict["txtTitleName"];
            //if (__LangCode.ToString() == "zh-TW" || __LangCode.ToString() == "ja-JP" || __LangCode.ToString() == "ko-KR") {                
            //    txtTitleName.Text = txtTitleName.Text.Replace("<wYear>", __YearMth.Substring(0, 4));
            //    txtTitleName.Text = txtTitleName.Text.Replace("<wMonth>", __YearMth.Substring(4, 2));
            //} else {
            //    DateTime _sDate = DateTime.ParseExact(__YearMth.Substring(0, 4) + "-" + __YearMth.Substring(4, 2) + "-01", ConstantString.STR_DATE,
            //                   System.Globalization.CultureInfo.InvariantCulture);
            //    string _sYearMth = _sDate.ToString("MMMM, yyyy", System.Globalization.CultureInfo.CreateSpecificCulture("en-US"));
            //    txtTitleName.Text = txtTitleName.Text.Replace("<MMM-YYYY>", _sYearMth);
            //}
        }

        private void grpLocationGrpHeader_Format(object sender, EventArgs e) {
            //string _value = wLocationGrp.Text;
            //if (_value != null) {
            //    var _lst = __RegionLst.Where(q => q.wLocationGrp == _value).FirstOrDefault();
            //    txtLocationGrpName.Text = _lst.wTitle;
            //} else {
            //    grpLocationGrpHeader.Visible = false;
            //    grpCurrCodeHeader.Visible = false;
            //}
        }

        private void grpCurrCodeHeader_Format(object sender, EventArgs e) {

        }
    }
}
