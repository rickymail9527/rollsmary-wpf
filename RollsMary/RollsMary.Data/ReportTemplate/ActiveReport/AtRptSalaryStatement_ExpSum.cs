using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Chart;
using DataDynamics.ActiveReports.Chart.Graphics;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummary_V2.
    /// </summary>
    public partial class AtRptSalaryStatement_ExpSum : DataDynamics.ActiveReports.ActiveReport {
        //*wcf start
        private List<GetRptMthEndExpenseSumResult> __SubDataList;
        private List<GetRptLangResult> __LangList;
        private List<GetRptLangResult> __ExpSumLangList;
        private string __LangCode = "zh-TW";
        private List<GetLookUpLangResult> __LookUpLangList;

        public AtRptSalaryStatement_ExpSum() {
            //
            // Required for Windows Form Designer support
            //

            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.2, (float)0.2, (float)0.2, (float)0.2);

        }

        public void SetParam(List<GetRptMthEndExpenseSumResult> _SubDatalst, List<GetRptLangResult> _LangList, string pLangCode, List<GetRptLangResult> _ExpSumLangList, List<GetLookUpLangResult> _LookUpLangList) {
            __SubDataList = _SubDatalst;
            __LangList = _LangList;
            __ExpSumLangList = _ExpSumLangList;
            __LangCode = pLangCode;
            __LookUpLangList = _LookUpLangList;

            if (pLangCode == "en-GB") {
                tbTranditionalChinese.Text = "";
                tbEnglish.Text = "✓";
            } else if (pLangCode == "ko-KR") {
                tbTranditionalChinese.Text = "";
                tbKorean.Text = "✓";
            } else if (pLangCode == "ja-JP") {
                tbTranditionalChinese.Text = "";
                tbJapanese.Text = "✓";
            } else if (pLangCode == "th-TH") {
                tbTranditionalChinese.Text = "";
                tbThailand.Text = "✓";
            }
            BindingLangList();
        }

        private void BindingLangList() {
            txtTranditionalChinese.Text = __LangList.Where(w => w.wFieldName == "txtTranditionalChinese").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtSimplifiedChinese.Text = __LangList.Where(w => w.wFieldName == "txtSimplifiedChinese").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtEnglish.Text = __LangList.Where(w => w.wFieldName == "txtEnglish").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtKorean.Text = __LangList.Where(w => w.wFieldName == "txtKorean").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtJapanese.Text = __LangList.Where(w => w.wFieldName == "txtJapanese").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtThailand.Text = __LangList.Where(w => w.wFieldName == "txtThailand").Select(s => s.wValue).FirstOrDefault() ?? "";

            txtMacau.Text = __LangList.Where(w => w.wFieldName == "txtMacau").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtPhilippines.Text = __LangList.Where(w => w.wFieldName == "txtPhilippines").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAustralia.Text = __LangList.Where(w => w.wFieldName == "txtAustralia").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtKorea.Text = __LangList.Where(w => w.wFieldName == "txtKorea").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtUnitedStates.Text = __LangList.Where(w => w.wFieldName == "txtUnitedStates").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtItaly.Text = __LangList.Where(w => w.wFieldName == "txtItaly").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCambodia.Text = __LangList.Where(w => w.wFieldName == "txtCambodia").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtMalaysia.Text = __LangList.Where(w => w.wFieldName == "txtMalaysia").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtVietnam.Text = __LangList.Where(w => w.wFieldName == "txtVietnam").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtSingapore.Text = __LangList.Where(w => w.wFieldName == "txtSingapore").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCzechRepublic.Text = __LangList.Where(w => w.wFieldName == "txtCzechRepublic").Select(s => s.wValue).FirstOrDefault() ?? "";

            txtTitle.Text = __LangList.Where(w => w.wFieldName == "txtTitle").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtExpenses.Text = __LangList.Where(w => w.wFieldName == "txtExpenses").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtUniversal.Text = __LangList.Where(w => w.wFieldName == "txtUniversal").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtNotUniversal.Text = __LangList.Where(w => w.wFieldName == "txtNotUniversal").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalExpenses.Text = __LangList.Where(w => w.wFieldName == "txtTotalExpenses").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtTotalInHKD.Text = __LangList.Where(w => w.wFieldName == "txtTotalInHKD").Select(s => s.wValue).FirstOrDefault() ?? "";

            txtMacauExp.Text = __LangList.Where(w => w.wFieldName == "txtMacau").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtNormalExpense.Text = __LangList.Where(w => w.wFieldName == "txtNormalExpense").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtPhilippinesExp.Text = __LangList.Where(w => w.wFieldName == "txtPhilippines").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtAustraliaExp.Text = __LangList.Where(w => w.wFieldName == "txtAustralia").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtKoreaExp.Text = __LangList.Where(w => w.wFieldName == "txtKorea").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtVietnamExp.Text = __LangList.Where(w => w.wFieldName == "txtVietnam").Select(s => s.wValue).FirstOrDefault() ?? "";
            txtCardExpense.Text = __LangList.Where(w => w.wFieldName == "txtCardExpense").Select(s => s.wValue).FirstOrDefault() ?? "";


            Title tHeader = new Title();
            // set the properties for the header
            tHeader.Alignment = Alignment.Center;
            tHeader.Backdrop = new Backdrop(Color.Black);
            tHeader.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.DimGray), 3);
            tHeader.DockArea = this.ccTypeRatio.ChartAreas[0];
            tHeader.Docking = DockType.Top;
            tHeader.Font = new FontInfo(Color.White, new Font("Arial", 25F));
            tHeader.Text = __LangList.Where(w => w.wFieldName == "txtCategoryRatio").Select(s => s.wValue).FirstOrDefault() ?? "";
            tHeader.Visible = true;
            this.ccTypeRatio.Titles.AddRange(new Title[] { tHeader });

            Title tHeader1 = new Title();
            // set the properties for the header
            tHeader1.Alignment = Alignment.Center;
            tHeader1.Backdrop = new Backdrop(Color.Black);
            tHeader1.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.DimGray), 3);
            tHeader1.DockArea = this.ccLocatonRatio.ChartAreas[0];
            tHeader1.Docking = DockType.Top;
            tHeader1.Font = new FontInfo(Color.White, new Font("Arial", 25F));
            tHeader1.Text = __LangList.Where(w => w.wFieldName == "txtAreaRatio").Select(s => s.wValue).FirstOrDefault() ?? "";
            tHeader1.Visible = true;
            this.ccLocatonRatio.Titles.AddRange(new Title[] { tHeader1 });

            //if (__LangCode == "en-GB") {
            //    txtMacauExp.Text = __LangList.Where(w => w.wFieldName == "txtMacau").Select(s => s.wValue).FirstOrDefault() ?? "";
            //    txtPhilippinesExp.Text = __LangList.Where(w => w.wFieldName == "txtPhilippines").Select(s => s.wValue).FirstOrDefault() ?? "";
            //    txtAustraliaExp.Text = __LangList.Where(w => w.wFieldName == "txtAustralia").Select(s => s.wValue).FirstOrDefault() ?? "";
            //    txtKoreaExp.Text = __LangList.Where(w => w.wFieldName == "txtKorea").Select(s => s.wValue).FirstOrDefault() ?? "";
            //    txtVietnamExp.Text = __LangList.Where(w => w.wFieldName == "txtVietnam").Select(s => s.wValue).FirstOrDefault() ?? "";
            //    txtNormalExpense.Text = "Expenses";
            //    txtCardExpense.Text = "Card Expenses";
            //}
        }

        private void detail_Format(object sender, EventArgs e) {

        }

        private void reportFooter1_Format(object sender, EventArgs e) {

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
        //*//* wcf end*/

        private void pageHeader_Format(object sender, EventArgs e) {
            // Assign value in textbox.
            //__SubDataList
            tbMacauShareExp_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbMacauNonShareExp_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpNonShare_Org);
            tbMacauExp_CNY.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "CNY" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbMacauExp_PHP.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "PHP" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbMacauExp_AUD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "AUD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbMacauExp_KRW.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "KRW" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbMacauExp_TWD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "TWD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbMacauExp_USD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "USD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbMacauExp_TotalHKD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wExpGroup == "").Sum(s => s.wExpShareHKD + s.wExpNonShareHKD);

            tbMacauShareCardExp_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "HKD" && w.wExpGroup == "UO").Sum(s => s.wExpShare_Org);
            tbMacauNonShareCardExp_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "HKD" && w.wExpGroup == "UO").Sum(s => s.wExpNonShare_Org);
            tbMacauCardExp_CNY.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "CNY" && w.wExpGroup == "UO").Sum(s => s.wExpShare_Org);
            tbMacauCardExp_PHP.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "PHP" && w.wExpGroup == "UO").Sum(s => s.wExpShare_Org);
            tbMacauCardExp_AUD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "AUD" && w.wExpGroup == "UO").Sum(s => s.wExpShare_Org);
            tbMacauCardExp_KRW.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "KRW" && w.wExpGroup == "UO").Sum(s => s.wExpShare_Org);
            tbMacauCardExp_TWD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "TWD" && w.wExpGroup == "UO").Sum(s => s.wExpShare_Org);
            tbMacauCardExp_USD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wCurCode == "USD" && w.wExpGroup == "UO").Sum(s => s.wExpShare_Org);
            tbMacauCardExp_TotalHKD.Value = __SubDataList.Where(w => w.wLocationGrp == "mac01" && w.wExpGroup == "UO").Sum(s => s.wExpShareHKD + s.wExpNonShareHKD);

            tbPhilippinesShare_HKD.Value = __SubDataList.Where(w => (w.wLocationGrp == "philip01" || w.wLocationGrp == "philip02") && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbPhilippinesNonShare_HKD.Value = __SubDataList.Where(w => (w.wLocationGrp == "philip01" || w.wLocationGrp == "philip02") && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbPhilippines_CNY.Value = __SubDataList.Where(w => (w.wLocationGrp == "philip01" || w.wLocationGrp == "philip02") && w.wCurCode == "CNY" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbPhilippines_PHP.Value = __SubDataList.Where(w => (w.wLocationGrp == "philip01" || w.wLocationGrp == "philip02") && w.wCurCode == "PHP" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbPhilippines_AUD.Value = __SubDataList.Where(w => (w.wLocationGrp == "philip01" || w.wLocationGrp == "philip02") && w.wCurCode == "AUD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbPhilippines_KRW.Value = __SubDataList.Where(w => (w.wLocationGrp == "philip01" || w.wLocationGrp == "philip02") && w.wCurCode == "KRW" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbPhilippines_TWD.Value = __SubDataList.Where(w => (w.wLocationGrp == "philip01" || w.wLocationGrp == "philip02") && w.wCurCode == "TWD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbPhilippines_USD.Value = __SubDataList.Where(w => (w.wLocationGrp == "philip01" || w.wLocationGrp == "philip02") && w.wCurCode == "USD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbPhilippines_TotalHKD.Value = __SubDataList.Where(w => (w.wLocationGrp == "philip01" || w.wLocationGrp == "philip02") && w.wExpGroup == "").Sum(s => s.wExpShareHKD + s.wExpNonShareHKD);

            tbAustShare_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "aust01" && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbAustNonShare_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "aust01" && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpNonShare_Org);
            tbAust_CNY.Value = __SubDataList.Where(w => w.wLocationGrp == "aust01" && w.wCurCode == "CNY" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbAust_PHP.Value = __SubDataList.Where(w => w.wLocationGrp == "aust01" && w.wCurCode == "PHP" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbAust_AUD.Value = __SubDataList.Where(w => w.wLocationGrp == "aust01" && w.wCurCode == "AUD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbAust_KRW.Value = __SubDataList.Where(w => w.wLocationGrp == "aust01" && w.wCurCode == "KRW" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbAust_TWD.Value = __SubDataList.Where(w => w.wLocationGrp == "aust01" && w.wCurCode == "TWD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbAust_USD.Value = __SubDataList.Where(w => w.wLocationGrp == "aust01" && w.wCurCode == "USD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbAust_TotalHKD.Value = __SubDataList.Where(w => w.wLocationGrp == "aust01" && w.wExpGroup == "").Sum(s => s.wExpShareHKD + s.wExpNonShareHKD);

            tbKoreaShare_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "kor01" && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbKoreaNonShare_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "kor01" && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpNonShare_Org);
            tbKorea_CNY.Value = __SubDataList.Where(w => w.wLocationGrp == "kor01" && w.wCurCode == "CNY" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbKorea_PHP.Value = __SubDataList.Where(w => w.wLocationGrp == "kor01" && w.wCurCode == "PHP" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbKorea_AUD.Value = __SubDataList.Where(w => w.wLocationGrp == "kor01" && w.wCurCode == "AUD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbKorea_KRW.Value = __SubDataList.Where(w => w.wLocationGrp == "kor01" && w.wCurCode == "KRW" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbKorea_TWD.Value = __SubDataList.Where(w => w.wLocationGrp == "kor01" && w.wCurCode == "TWD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbKorea_USD.Value = __SubDataList.Where(w => w.wLocationGrp == "kor01" && w.wCurCode == "USD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbKorea_TotalHKD.Value = __SubDataList.Where(w => w.wLocationGrp == "kor01" && w.wExpGroup == "").Sum(s => s.wExpShareHKD + s.wExpNonShareHKD);

            tbVietnamShare_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "viet01" && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbVietnamNonShare_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "viet01" && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpNonShare_Org);
            tbVietnam_CNY.Value = __SubDataList.Where(w => w.wLocationGrp == "viet01" && w.wCurCode == "CNY" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbVietnam_PHP.Value = __SubDataList.Where(w => w.wLocationGrp == "viet01" && w.wCurCode == "PHP" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbVietnam_AUD.Value = __SubDataList.Where(w => w.wLocationGrp == "viet01" && w.wCurCode == "AUD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbVietnam_KRW.Value = __SubDataList.Where(w => w.wLocationGrp == "viet01" && w.wCurCode == "KRW" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbVietnam_TWD.Value = __SubDataList.Where(w => w.wLocationGrp == "viet01" && w.wCurCode == "TWD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbVietnam_USD.Value = __SubDataList.Where(w => w.wLocationGrp == "viet01" && w.wCurCode == "USD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbVietnam_TotalHKD.Value = __SubDataList.Where(w => w.wLocationGrp == "viet01" && w.wExpGroup == "").Sum(s => s.wExpShareHKD + s.wExpNonShareHKD);

            tbCambodiaShare_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "camb01" && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbCambodiaNonShare_HKD.Value = __SubDataList.Where(w => w.wLocationGrp == "camb01" && w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpNonShare_Org);
            tbCambodia_CNY.Value = __SubDataList.Where(w => w.wLocationGrp == "camb01" && w.wCurCode == "CNY" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbCambodia_PHP.Value = __SubDataList.Where(w => w.wLocationGrp == "camb01" && w.wCurCode == "PHP" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbCambodia_AUD.Value = __SubDataList.Where(w => w.wLocationGrp == "camb01" && w.wCurCode == "AUD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbCambodia_KRW.Value = __SubDataList.Where(w => w.wLocationGrp == "camb01" && w.wCurCode == "KRW" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbCambodia_TWD.Value = __SubDataList.Where(w => w.wLocationGrp == "camb01" && w.wCurCode == "TWD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbCambodia_USD.Value = __SubDataList.Where(w => w.wLocationGrp == "camb01" && w.wCurCode == "USD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbCambodia_TotalHKD.Value = __SubDataList.Where(w => w.wLocationGrp == "camb01" && w.wExpGroup == "").Sum(s => s.wExpShareHKD + s.wExpNonShareHKD);

            tbTotalShare_HKD.Value = __SubDataList.Where(w => w.wCurCode == "HKD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbTotalNonShare_HKD.Value = __SubDataList.Where(w => w.wCurCode == "HKD" && w.wExpGroup == "UO").Sum(s => s.wExpNonShare_Org);
            tbTotal_CNY.Value = __SubDataList.Where(w => w.wCurCode == "CNY" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbTotal_PHP.Value = __SubDataList.Where(w => w.wCurCode == "PHP" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbTotal_AUD.Value = __SubDataList.Where(w => w.wCurCode == "AUD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbTotal_KRW.Value = __SubDataList.Where(w => w.wCurCode == "KRW" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbTotal_TWD.Value = __SubDataList.Where(w => w.wCurCode == "TWD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbTotal_USD.Value = __SubDataList.Where(w => w.wCurCode == "USD" && w.wExpGroup == "").Sum(s => s.wExpShare_Org);
            tbTotalExp_HKD.Value = __SubDataList.Sum(s => s.wExpShareHKD + s.wExpNonShareHKD);
        }

        private void reportHeader1_Format(object sender, EventArgs e) {
            foreach (var item in __SubDataList) {
                if (__LookUpLangList.Where(q => q.wType == "TT_EXPENSE_TYPE" && q.wCode == item.wExpTypeCode).Any()) {
                    if (!string.IsNullOrEmpty(__LookUpLangList.Where(q => q.wType == "TT_EXPENSE_TYPE" && q.wCode == item.wExpTypeCode).FirstOrDefault().wTitle))
                        item.wExpTypeCName = __LookUpLangList.Where(q => q.wType == "TT_EXPENSE_TYPE" && q.wCode == item.wExpTypeCode).FirstOrDefault().wTitle;
                }
                if (__LookUpLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == item.wLocation).Any()) {
                    if (!string.IsNullOrEmpty(__LookUpLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == item.wLocation).FirstOrDefault().wTitle))
                        item.wLocationCName = __LookUpLangList.Where(q => q.wType == "TT_LOCATION" && q.wCode == item.wLocation).FirstOrDefault().wTitle;
                }

            }
            var _subDataList = __SubDataList
                .GroupBy(l => l.wExpTypeCName)
                .Select(cl => new {
                    wExpTypeCName = cl.First().wExpTypeCName,
                    wAmount = cl.Sum(c => c.wExpShareHKD + c.wExpNonShareHKD) ?? 0
                }).ToList();

            AtRptSalaryStatement_ExpSum_Sub _ExpSumSubReport = new AtRptSalaryStatement_ExpSum_Sub();
            this.subReport1.Report = _ExpSumSubReport;
            _ExpSumSubReport.SetParam(__ExpSumLangList);
            this.subReport1.Report.DataSource = _subDataList;

            ////chartControl2
            var _subExpTypeDataList = __SubDataList
                .GroupBy(l => l.wExpTypeCName)
                .Select(cl => new {
                    wExpTypeCName = cl.First().wExpTypeCName,
                    wAmount = cl.Sum(c => c.wExpShareHKD + c.wExpNonShareHKD) ?? 0
                }).ToList();

            // Color code list
            List<Backdrop> _expBdList = new List<Backdrop>();
            _expBdList.Add(new Backdrop { Color = Color.FromArgb(255, 255, 175, 116) });
            _expBdList.Add(new Backdrop { Color = Color.FromArgb(255, 255, 144, 46) });
            _expBdList.Add(new Backdrop { Color = Color.FromArgb(255, 250, 137, 41) });
            _expBdList.Add(new Backdrop { Color = Color.FromArgb(255, 220, 119, 37) });
            _expBdList.Add(new Backdrop { Color = Color.FromArgb(255, 190, 104, 30) });
            _expBdList.Add(new Backdrop { Color = Color.FromArgb(255, 226, 184, 164) });
            _expBdList.Add(new Backdrop { Color = Color.FromArgb(255, 255, 214, 177) });
            _expBdList.Add(new Backdrop { Color = Color.FromArgb(255, 245, 187, 157) });
            _expBdList.Add(new Backdrop { Color = Color.FromArgb(255, 225, 166, 135) });
            _expBdList.Add(new Backdrop { Color = Color.FromArgb(255, 203, 149, 121) });

            Series _series_expType = this.ccTypeRatio.Series["Series1"];
            int _colorCnt = 0;
            foreach (var item in _subExpTypeDataList) {
                if (item.wAmount > 0) {
                    //_series_expType.Points.AddXY(item.wExpTypeCName, (double)item.wAmount);
                    DoubleArray arrData = new DoubleArray(item.wAmount.ToString());
                    DataPoint _dp = new DataPoint();
                    _dp.XValue = item.wExpTypeCName;
                    _dp.YValues = arrData;
                    _dp.Backdrop = _expBdList[_colorCnt];
                    _series_expType.Points.Add(_dp);
                }
                _colorCnt++;
            }

            for (int i = 0; i < _series_expType.Points.Count; i++) {
                Marker m = new Marker();
                m.Style = MarkerStyle.Diamond;
                m.Backdrop = new Backdrop(BackdropStyle.Transparent, Color.White, Color.Black, GradientType.Vertical, HatchStyle.DottedGrid, null, PicturePutStyle.Stretched);
                m.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(Color.White);

                string format = _series_expType.Points[i].XValue.ToString() + "\n" + "{Pct:#}%";
                m.Label = new LabelInfo(
                    new DataDynamics.ActiveReports.Chart.Graphics.Line(Color.Transparent, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None),
                    new Backdrop(BackdropStyle.Transparent, Color.White, Color.Black, GradientType.Vertical, HatchStyle.DottedGrid, null, PicturePutStyle.Stretched),
                    new FontInfo(Color.Black, new Font("微軟正黑體", __LangCode != "zh-TW" ? 9 : 10)),
                    format,
                    Alignment.Bottom);
                m.LabelDistanceFactor = 0.5F;
                _series_expType.Points[i].Marker = m;
            }

            ////chartControl1
            var _grpLocationList = __SubDataList
                .GroupBy(l => l.wLocationCName)
                .Select(cl => new {
                    wLocationCName = cl.First().wLocationCName,
                    wLocation = cl.Max(c => c.wLocation),
                    wAmount = cl.Sum(c => c.wExpShareHKD + c.wExpNonShareHKD) ?? 0
                }).ToList();

            List<Backdrop> _locationBdList = new List<Backdrop>();
            _locationBdList.Add(new Backdrop { Color = Color.FromArgb(255, 208, 202, 162) });
            _locationBdList.Add(new Backdrop { Color = Color.FromArgb(255, 115, 145, 54) });
            _locationBdList.Add(new Backdrop { Color = Color.FromArgb(255, 157, 189, 92) });

            Series _series_Location = this.ccLocatonRatio.Series["Series1"];
            foreach (var item in _grpLocationList) {
                if (item.wAmount > 0) {
                    //_series_Location.Points.AddXY(item.wLocationCName, (double)item.wAmount);

                    DoubleArray arrData = new DoubleArray(item.wAmount.ToString());
                    DataPoint _dp = new DataPoint();
                    _dp.XValue = item.wLocationCName;
                    _dp.YValues = arrData;
                    _dp.Backdrop = (item.wLocation == "macau") ? _locationBdList[1] : (item.wLocation == "philippines") ? _locationBdList[0] : _locationBdList[2];
                    //_dp.Backdrop = (item.wLocationCName == "澳門") ? _locationBdList[1] : (item.wLocationCName == "菲律賓") ? _locationBdList[0] : _locationBdList[2];
                    _series_Location.Points.Add(_dp);
                }
            }

            for (int i = 0; i < _series_Location.Points.Count; i++) {
                Marker m = new Marker();
                m.Style = MarkerStyle.Diamond;
                m.Backdrop = new Backdrop(BackdropStyle.Transparent, Color.White, Color.Black, GradientType.Vertical, HatchStyle.DottedGrid, null, PicturePutStyle.Stretched);
                m.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(Color.White);

                string format = _series_Location.Points[i].XValue.ToString() + "\n" + "{Pct:#}%";
                m.Label = new LabelInfo(
                    new DataDynamics.ActiveReports.Chart.Graphics.Line(Color.Transparent, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None),
                    new Backdrop(BackdropStyle.Transparent, Color.White, Color.Black, GradientType.Vertical, HatchStyle.DottedGrid, null, PicturePutStyle.Stretched),
                    new FontInfo(Color.Black, new Font("微軟正黑體", 10)),
                    format,
                    Alignment.Bottom);
                m.LabelDistanceFactor = 0.5F;
                _series_Location.Points[i].Marker = m;
            }
        }
    }
}
