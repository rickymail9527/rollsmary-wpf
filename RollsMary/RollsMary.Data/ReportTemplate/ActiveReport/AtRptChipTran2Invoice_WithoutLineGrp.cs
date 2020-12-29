using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptChipTran2Invoice.
    /// </summary>
    public partial class AtRptChipTran2Invoice_WithoutLineGrp : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptChipTranDtl_WithoutLineGrpResult> __SubDataList;
        private Dictionary<string, string> __langDict = new Dictionary<string, string>();
        bool __pShowUsrId;

        public AtRptChipTran2Invoice_WithoutLineGrp() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();

            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, (float)0.05, (float)0.05, (float)0.05);
        }

        public void SetParam(List<GetRptChipTranDtl_WithoutLineGrpResult> _SubDatalst, Dictionary<string, string> _LangLst, bool _pShowUsrId) {
            __SubDataList = _SubDatalst;
            __langDict = _LangLst;

            tbArea.Text = __langDict["txtLocation"] + ":";
            tbDate.Text = __langDict["txtDate"] + ":";
            tbType.Text = __langDict["txtType"] + ":";
            tbCompany.Text = __langDict["txtCompany"] + ":";
            tbAgent.Text = __langDict["txtAgent"] + ":";
            tbPrintDate.Text = __langDict["txtPrintDate"] + ":";
            tbPrintedSite.Text = __langDict["txtPrintLocation"] + ":";
            tbPage.Text = __langDict["txtPage"] + ":";
            tbCurrCode.Text = __langDict["txtCurrCode"] + ":";

            hDate.Text = __langDict["txtDate"];
            hTime.Text = __langDict["txtTime"];
            hRefNo.Text = __langDict["txtRefNo"];
            hDeposit.Text = __langDict["txtDeposit"];
            hWithdraw.Text = __langDict["txtWithdraw"];
            hBalance.Text = __langDict["txtBalance"];
            hCustomer.Text = __langDict["txtCustomer"];
            //hUpdBy.Text = __langDict["txtUpdBy"];
            // hRemark.Text = __langDict["txtRemark"]; -- R#42805 OP#15760, ´æ´a?”µ±íPDFÒÆ×ß‚äÔ]™Ú  (Branch: GZ-LittleTasks) 20180119

            tbChipTotal.Text = __langDict["txtChipTotal"] + ":";
            __pShowUsrId = _pShowUsrId;
        }

        private void detail_Format(object sender, EventArgs e) {
            //if(__pShowUsrId)
            //     wUpUserName.DataField = "wUpUserName";
            //else
            //     wUpUserName.DataField = "wUpUsrId";
        }

        private void pageFooter_Format(object sender, EventArgs e) {

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            double _sumValue = 0;
            pSumValue.Text = "";
            List<GetRptChipTranDtl_WithoutLineGrpResult> _sumLst = __SubDataList.Where(w => w.wRptType == "D").ToList();
            if (__SubDataList.Where(w => w.wRptType == "B").Count() > 0) {
                GetRptChipTranDtl_WithoutLineGrpResult _bRow = __SubDataList.Where(w => w.wRptType == "B").First();
                _sumValue += (_bRow != null) ? (double)_bRow.wBalAmt : 0;
            }
            foreach (GetRptChipTranDtl_WithoutLineGrpResult _r in _sumLst) {
                _sumValue += ((_r.wCSAmt == null) ? (double)0 : (double)_r.wCSAmt);
                _sumValue -= ((_r.wCRAmt == null) ? (double)0 : (double)_r.wCRAmt);
            }

            // pSumValue.Text = _sumValue.ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;            
            pSumValue.Text = _sumValue.ToString(ConstantString.STR_AMT_FORMAT) + __langDict["txtSuffix10K"];

        }

        private void reportHeader1_Format(object sender, EventArgs e) {

        }

        private void reportFooter1_Format(object sender, EventArgs e) {

        }
    }
}
