using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptOperateAgentCapitalTran.
    /// </summary>
    public partial class AtRptOperateAgentCapitalTran : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptOperateCapitalByMonthlyResult> __SubDataList;
        private List<WS_OPDB.GetRptOperateCapitalByMonthlyResult> __info_SubDataList;
        private string _introducerInfo = "";

        public AtRptOperateAgentCapitalTran() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, 0, (float)0.05, 0);
        }

        public void SetParam(List<GetRptOperateCapitalByMonthlyResult> _SubDatalst) {
            __SubDataList = _SubDatalst;
        }
        public void SetParam(List<WS_OPDB.GetRptOperateCapitalByMonthlyResult> _SubDatalst) {
            __info_SubDataList = _SubDatalst;
        }

        private void groupHeader2_Format(object sender, EventArgs e) {
            decimal _operateShare = 0;
            if (this.Fields["wShare"].Value != null) {
                _operateShare = Utils.StringToDecimal(this.Fields["wShare"].Value);
            }
            //tbAgentCodeAndName.Text = String.Format("{0} ({1})", this.Fields["wIntroducerCode_Display"].Value.ToString(), this.Fields["wIntroducerCName"].Value.ToString());
            //_introducerInfo = tbAgentCodeAndName.Text; // +", " + String.Format("{0}", Lang..txtOperateShareAmount + ": " + ((double)_operateShare).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk);
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
            //ftAgentCName.Text = this.Fields["wAgentCName"].Value.ToString() + Lang.txtSum;
            lblIntroducerInfo.Text = _introducerInfo;
        }

        private int r_count;
        private void detail_Format(object sender, EventArgs e) {
            r_count++;
            //if (this.Fields["wWinLoss"].Value != null) {
            //    wWinLossInd.Text = ((decimal)this.Fields["wWinLoss"].Value > 0) ? Lang.txtUp : Lang.txtDown;
            //    wWinLoss.Value = Math.Abs((decimal)this.Fields["wWinLoss"].Value);
            //}
            //wRealWinLossInd.Text = String.Empty;
        }

        private void reportFooter1_Format(object sender, EventArgs e) {
        }

        private void pageHeader_Format(object sender, EventArgs e) {

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            //lblTotal.Text = ftAgentCodeAndName.Text + Lang..wAmount + ":";
            //lblTotal.Text = Lang.global_txtAll + Lang.txtSum + ":";
        }

        private void AtRptOperateWinLoss_ReportStart(object sender, EventArgs e) {

        }

        private void groupHeader1_Format(object sender, EventArgs e) {

        }
    }
}
