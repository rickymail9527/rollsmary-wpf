using System;
using System.Collections.Generic;
using System.Linq;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptRollingSum.
    /// </summary>
    public partial class AtRptRollingSum : DataDynamics.ActiveReports.ActiveReport
    {
        private List<GetRptRollingSumResult> __SubDataList;
        private Dictionary<string, string> __LangDict;
        private string __LangCode;

        public AtRptRollingSum()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
        }

        public void DataBinding() {
            txtLocation.Text = __LangDict["txtLocation"] + ":";
            txtChip.Text = __LangDict["txtChip"] + ":";
            txtCompany.Text = __LangDict["txtCompany"] + ":";
            txtLevel.Text = __LangDict["txtLevel"] + ":";
            txtAgentCode.Text = __LangDict["txtAccount"] + ":";
            txtCurrCode.Text = __LangDict["txtCurrCode"] + ":";
            txtPlayType.Text = __LangDict["txtBettingMethod"] + ":";
            txtYearMth.Text = __LangDict["txtYearMth"] + ":";
            txtCustType.Text = __LangDict["txtNonDoubleIdentity"] + ":";
            txtChipType.Text = __LangDict["txtChipType"] + ":";
            txtLineGrp.Text = __LangDict["txtLineGrp"] + ":";
            txtTypeGrp.Text = __LangDict["txtTypeGrp"] + ":";
            txtRollOver.Text = __LangDict["txtRollOver"] + ":";
            txtPrintDate.Text = __LangDict["txtPrintDate"] + ":";

            txtRptName.Text = Parameters["pCompGroupName"].Value;
            pLocation.Text = Parameters["pLocation"].Value;
            pCurrCode.Text = Parameters["pCurrCode"].Value;
            pChip.Text = Parameters["pChip"].Value;
            pPlayType.Text = Parameters["pPlayType"].Value;
            pLevel.Text = Parameters["pLevel"].Value;
            pYearMth.Text = Parameters["pYearMth"].Value;
            pAgentCode.Text = Parameters["pAgentCode"].Value;
            pCompanies.Text = Parameters["pCompanies"].Value;
            pCustType.Text = Parameters["pCustType"].Value;
            pChipType.Text = Parameters["pChipType"].Value;
            pLineGrp.Text = Parameters["pLineGrp"].Value;
            pTypeGrp.Text = Parameters["pTypeGrp"].Value;
            pRollOver.Text = Parameters["pRollOver"].Value;
            pPrintDate.Text = Parameters["pPrintDate"].Value;

            wCompany.Text = __LangDict["txtCompany"];
            wAccountNo.Text = __LangDict["txtAccountNo"];
            wAgentType.Text = __LangDict["txtType"];
            wCardNo.Text = __LangDict["txtCardNo"];
            wMCash.Text = __LangDict["txtMCash"];
            wForeignCashRolling.Text = __LangDict["txtForeignCashRolling"];
            wNonDoubleIdentity.Text = __LangDict["txtNonDoubleIdentity"];
            wBettingMethod.Text = __LangDict["txtBettingMethod"];
            wChipType.Text = __LangDict["txtChipType"];
            wCName.Text = __LangDict["txtCName"];
            wCashAmt.Text = __LangDict["txtCashAmt"];
            wShowShareCredit.Text = __LangDict["txtShowShareCredit"];
            wIOURoll.Text = __LangDict["txtIOURoll"];
            wCIOURoll.Text = __LangDict["txtCIOURoll"];
            wMIOURoll.Text = __LangDict["txtMIOURoll"];
            wtotalRolling.Text = string.Concat(__LangDict["totalRolling"],__LangDict["txtSuffix10K"]);
        }

        public void SetParam(List<GetRptRollingSumResult> _SubDatalst, Dictionary<string, string> _LangLst, string _LangCode) {
            __SubDataList = _SubDatalst;
            __LangDict = _LangLst;
            __LangCode = _LangCode;
            DataBinding();
        }

        private void pageHeader_Format(object sender, EventArgs e) {
        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            txtCompTotal.Text = string.Concat("[", tbCompName.Text, "]",__LangDict["txtTotal"], ":");
        }
    }
}
