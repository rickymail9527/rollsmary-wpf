using System;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using System.Drawing;
using System.Linq;

using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;

using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.Wcf.Data.DataContext.ReportContext;

namespace RollsMary.Wcf.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSettleItemSet.
    /// </summary>
    public partial class AtRptSettleItemSet : DataDynamics.ActiveReports.ActiveReport {
        private List<spqGetSettleItemSetResult> __SubDataList;

        public AtRptSettleItemSet() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
        }

        public void SetParam(List<spqGetSettleItemSetResult> _SubDatalst) {
            __SubDataList = _SubDatalst;
        }

        private void detail_Format(object sender, EventArgs e) {
            //foreach (spqGetSettleItemSetResult _r in __SubDataList) {
            //    if (_r.wAgentCode == null || _r.wAgentCode == "") {
            //        _r.wCommRate = null;
            //        _r.wDrinkRate = null;
            //    }
            //    if (_r.wAgentCode06 == null || _r.wAgentCode06 == "") {
            //        _r.wCommRate06 = null;
            //        _r.wDrinkRate06 = null;
            //    }
            //    if (_r.wAgentCode05 == null || _r.wAgentCode05 == "") {
            //        _r.wCommRate05 = null;
            //        _r.wDrinkRate05 = null;
            //    }
            //    if (_r.wAgentCode04 == null || _r.wAgentCode04 == "") {
            //        _r.wCommRate04 = null;
            //        _r.wDrinkRate04 = null;
            //    }
            //    if (_r.wAgentCode03 == null || _r.wAgentCode03 == "") {
            //        _r.wCommRate03 = null;
            //        _r.wDrinkRate03 = null;
            //    }
            //    if (_r.wAgentCode01 == null || _r.wAgentCode01 == "") {
            //        _r.wCommRate01 = null;
            //        _r.wDrinkRate01 = null;
            //    }
            //    if (_r.wIntroAgentCode01 == null || _r.wIntroAgentCode01 == "") {
            //        _r.wIntroCommRate01 = null;
            //        _r.wIntroDrinkRate01 = null;
            //    }
            //}
        }
    }
}
