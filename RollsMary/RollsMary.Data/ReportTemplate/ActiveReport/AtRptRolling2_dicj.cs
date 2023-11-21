using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.Infos;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptRolling2_dicj.
    /// </summary>
    public partial class AtRptRolling2_dicj : DataDynamics.ActiveReports.ActiveReport {
        List<GetRptRollRatioEnqResult> rollRatioEnqList = new List<GetRptRollRatioEnqResult>();
        Dictionary<string, string> langDict = new Dictionary<string, string>();
        bool IsShowUsrId = true;
        public AtRptRolling2_dicj() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.2");
            float _top = float.Parse("0.2");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
            //bool temp = true;
        }

        public void SetParam(List<GetRptRollRatioEnqResult> pList, Dictionary<string, string> pLang, bool pIsShowUsrId) {
            rollRatioEnqList = pList;
            langDict = pLang;
            IsShowUsrId = pIsShowUsrId;
        }

        private void AtRptRolling2_dicj_ReportStart(object sender, EventArgs e) {
            try {
                string path = System.AppDomain.CurrentDomain.BaseDirectory + "Resources\\activereport.reportstyle";
                this.LoadStyles(path);
            } catch (Exception) {
            }
        }

        private void pageHeader_Format(object sender, EventArgs e) {
            lblTitle.Text += langDict["txtTitle"];
            tbDate.Text = langDict["txtDate"] + ":";
            tbAgent.Text = langDict["txtAgent"];
            lblChipCode.Text = langDict["txtChip"];
            lblCurrCode.Text = langDict["txtCurrCode"];
            tbCompany.Text = langDict["txtCompany"];
            tbTypeGrp.Text = langDict["txtTypeGrp"];
            //tbChipType.Text = langDict["txtChipType"];
            //tbPlayType.Text = langDict["txtBettingMethod"];
            lblPrintDate.Text = langDict["txtPrintDate"];
            lblPrintedSite.Text = langDict["txtPrintLocation"];
            lblPage.Text = langDict["txtPage"];

            lblCardCode.Text = langDict["txtCardType"];
            lblDate.Text = langDict["txtDate"];
            //lblCash.Text = langDict["txtCashAmt"];
            //lblCapital.Text = langDict["txtShowShareCredit"];
            //lblIOU.Text = langDict["txtIOURoll"];
            //lblCIOU.Text = langDict["txtCIOURoll"];
            //lblMIOU.Text = langDict["txtMIOURoll"];
            lblTotal.Text = langDict["txtTotal10k"];
            //lblUpdBy.Text = langDict["txtUpdBy"];
            //lblShowType.Text = langDict["txtShowType"];
            lblRemark.Text = langDict["txtRemark"];

            //2019-07-19 SCM時不顯示類別
            ReportInfo _info = new ReportInfo();
            if (_info.GetRptSysTable("ON_TELB", "SYS").Where(w => w.wCompNo == 0).FirstOrDefault()?.wValue == "Y") {
                tbTypeGrp.Visible = false;
                textBox13.Visible = false;
            }
        }

        private void groupHeader2_Format(object sender, EventArgs e) {
            wCardCode.Text = langDict["txtMainCard"];
        }
        private void groupHeader1_Format(object sender, EventArgs e) {
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            lblGrandTotal.Text = langDict["txtGrandTotal"];
            //double _sumTotalCashRollC = 0;
            //double _sumTotalCashRollS = 0;
            //double _sumTotalCIOURoll = 0;
            //double _sumTotalIOURoll = 0;

            //Double.TryParse(wSumTotalCashRollC.Text, out _sumTotalCashRollC);
            //Double.TryParse(wSumTotalCashRollS.Text, out _sumTotalCashRollS);
            //Double.TryParse(wSumTotalCIOURoll.Text, out _sumTotalCIOURoll);
            //Double.TryParse(wSumTotalIOURoll.Text, out _sumTotalIOURoll);


            //double _sumTotal = _sumTotalCashRollC + _sumTotalCashRollS + _sumTotalCIOURoll + _sumTotalIOURoll;
            //pSumTotal.Text = (_sumTotal > 0) ? _sumTotal.ToString("#.####") : "";
        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            lblSubTotal_Agent.Text = langDict["txtSubTotal_Agent"];
            //double _sumAgentCashRollC = 0;
            //double _sumAgentCashRollS = 0;
            //double _sumAgentCIOURoll = 0;
            //double _sumAgentIOURoll = 0;

            //Double.TryParse(wSumAgentCashRollC.Text, out _sumAgentCashRollC);
            //Double.TryParse(wSumAgentCashRollS.Text, out _sumAgentCashRollS);
            //Double.TryParse(wSumAgentCIOURoll.Text, out _sumAgentCIOURoll);
            //Double.TryParse(wSumAgentIOURoll.Text, out _sumAgentIOURoll);


            //double _agentTotal = _sumAgentCashRollC + _sumAgentCashRollS + _sumAgentCIOURoll + _sumAgentIOURoll;
            //pSumAgent.Text = (_agentTotal > 0) ? _agentTotal.ToString("#.####") : "";
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
            lblSubTotal_Card.Text = langDict["txtSubTotal_Card"];
            //double _sumCardCashRollC = 0;
            //double _sumCardCashRollS = 0;
            //double _sumCardCIOURoll = 0;
            //double _sumCardIOURoll = 0;

            //Double.TryParse(wSumCardCashRollC.Text, out _sumCardCashRollC);
            //Double.TryParse(wSumCardCashRollS.Text, out _sumCardCashRollS);
            //Double.TryParse(wSumCardCIOURoll.Text, out _sumCardCIOURoll);
            //Double.TryParse(wSumCardIOURoll.Text, out _sumCardIOURoll);


            //double _cardTotal = _sumCardCashRollC + _sumCardCashRollS + _sumCardCIOURoll + _sumCardIOURoll;
            //pSumCard.Text = (_cardTotal > 0) ? _cardTotal.ToString("#.####") : "";
        }

        private void groupFooter3_Format(object sender, EventArgs e) {
            lblSubTotal_Daily.Text = langDict["txtSubTotal_Day"];
            //    double _sumDayCashRollC = 0;
            //    double _sumDayCashRollS = 0;
            //    double _sumDayCIOURoll = 0;
            //    double _sumDayIOURoll = 0;

            //    Double.TryParse(wSumTotalCashRollC.Text, out _sumDayCashRollC);
            //    Double.TryParse(wSumTotalCashRollS.Text, out _sumDayCashRollS);
            //    Double.TryParse(wSumTotalCIOURoll.Text, out  _sumDayCIOURoll);
            //    Double.TryParse(wSumTotalIOURoll.Text, out   _sumDayIOURoll);


            //    double _sumDay = _sumDayCashRollC + _sumDayCashRollS + _sumDayCIOURoll + _sumDayIOURoll;
            //    pSumDay.Text = (_sumDay > 0) ? _sumDay.ToString("#.####") : "";
        }

        private void detail_Format(object sender, EventArgs e) {
            wSetType.Text = !string.IsNullOrEmpty(wSetType.Text) ? langDict["txtAddCapital"] : "";
            // wUpdUserName.Visible = IsShowUsrId ? false : true;
            // wUsrId.Visible = IsShowUsrId;
        }
    }
}
