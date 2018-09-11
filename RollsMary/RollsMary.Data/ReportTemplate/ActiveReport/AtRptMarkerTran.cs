using System;
using System.Collections.Generic;
using System.Linq;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMarker.
    /// </summary>
    public partial class AtRptMarkerTran : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptMarkerTranResult> __SubDataList;
        private Dictionary<string, string> __LangDict;
        private string __LangCode;
        private int wTotalOAmt = 0;
        private int wTotalRAmt = 0;
        private int wTotalBalAmt = 0;

        public AtRptMarkerTran() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, 0, (float)0.05, 0);
        }
        public void SetParam(List<GetRptMarkerTranResult> _SubDatalst, Dictionary<string, string> _LangLst, string _LangCode) {
            __SubDataList = _SubDatalst;
            __LangDict = _LangLst;
            __LangCode = _LangCode;
            //if (_LangLst.Where(p => p.wLang == _langCode && p.wFieldName == "txtAll" && p.wType == "GLOBAL").Any()) {
            //    __AllStr = _LangLst.Where(p => p.wLang == _langCode && p.wFieldName == "txtAll" && p.wType == "GLOBAL").FirstOrDefault().wValue;
            //}
        }


        //private int r_count;
        private void detail_Format(object sender, EventArgs e) {
            //List<GetRptMarkerTranResult> _lst = __SubDataList.Where(x => x.wAgentCode_Display.Equals(txtCode.Value)).ToList();
            //if (_lst.Count()<=2) {
            //    txtTranTypeDesc.BackColor = System.Drawing.Color.Transparent;
            //    wOAmt.BackColor = System.Drawing.Color.Transparent;
            //    wRAmt.BackColor = System.Drawing.Color.Transparent;
            //    wBalAmt.BackColor = System.Drawing.Color.Transparent;
            //} else {
            //    txtTranTypeDesc.BackColor = System.Drawing.Color.FromArgb(216,216,216);
            //    txtTranTypeDesc.Font = new System.Drawing.Font(txtTranTypeDesc.Font.FontFamily,txtTranTypeDesc.Font.Size,System.Drawing.FontStyle.Bold);
            //    wOAmt.BackColor = System.Drawing.Color.FromArgb(216, 216, 216);
            //    wOAmt.Font = new System.Drawing.Font(wOAmt.Font.FontFamily, wOAmt.Font.Size, System.Drawing.FontStyle.Bold);
            //    wRAmt.BackColor = System.Drawing.Color.FromArgb(216, 216, 216);
            //    wRAmt.Font = new System.Drawing.Font(wRAmt.Font.FontFamily, wRAmt.Font.Size, System.Drawing.FontStyle.Bold);
            //    wBalAmt.BackColor = System.Drawing.Color.FromArgb(216, 216, 216);
            //    wBalAmt.Font = new System.Drawing.Font(wBalAmt.Font.FontFamily, wBalAmt.Font.Size, System.Drawing.FontStyle.Bold);
            //}
            if (txtTranTypeDesc.Text.Contains(__LangDict["txtBalance"])) {
                wCurDateTime.Visible = false;
                txtTranTypeDesc.BackColor = System.Drawing.Color.FromArgb(216, 216, 216);
                txtTranTypeDesc.Font = new System.Drawing.Font(txtTranTypeDesc.Font.FontFamily, txtTranTypeDesc.Font.Size, System.Drawing.FontStyle.Bold);
                wOAmt.BackColor = System.Drawing.Color.FromArgb(216, 216, 216);
                wOAmt.Font = new System.Drawing.Font(wOAmt.Font.FontFamily, wOAmt.Font.Size, System.Drawing.FontStyle.Bold);
                wRAmt.BackColor = System.Drawing.Color.FromArgb(216, 216, 216);
                wRAmt.Font = new System.Drawing.Font(wRAmt.Font.FontFamily, wRAmt.Font.Size, System.Drawing.FontStyle.Bold);
                wBalAmt.BackColor = System.Drawing.Color.FromArgb(216, 216, 216);
                wBalAmt.Font = new System.Drawing.Font(wBalAmt.Font.FontFamily, wBalAmt.Font.Size, System.Drawing.FontStyle.Bold);
                
            } else { 
                wCurDateTime.Visible = true;
                txtTranTypeDesc.BackColor = System.Drawing.Color.Transparent;
                wOAmt.BackColor = System.Drawing.Color.Transparent;
                wRAmt.BackColor = System.Drawing.Color.Transparent;
                wBalAmt.BackColor = System.Drawing.Color.Transparent;
            }
        }


        private void reportFooter1_Format(object sender, EventArgs e) {
            txtTotal.Text = __LangDict["txtTotal"].ToString();
            txtTotalOAmt.Text = wTotalOAmt.ToString("###,###,##0");
            txtTotalRAmt.Text = wTotalRAmt.ToString("###,###,##0");
            txtTotalBalAmt.Text = wTotalBalAmt.ToString("###,###,##0");
        }

        private void pageHeader_Format(object sender, EventArgs e) {
        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            //txtAgentSum.Text = __LangDict["txtBalance"] + ":";  
            //txtAgentSumAmount.Text = __SubDataList.Where(x => x.wRptType.Equals("S") && x.wAgentCode_Display.Equals(txtCode.Value)).FirstOrDefault().wOAmt.ToString("###,###,##0");
            //txtAgentSumOutstanding.Text = __SubDataList.Where(x => x.wRptType.Equals("S") && x.wAgentCode_Display.Equals(txtCode.Value)).FirstOrDefault().wRAmt.ToString("###,###,##0");
            //txtAgentSumTotal.Text = __SubDataList.Where(x => x.wRptType.Equals("S") && x.wAgentCode_Display.Equals(txtCode.Value)).FirstOrDefault().wBalAmt.ToString("###,###,##0");
            wSubLevelBal.Text = __SubDataList.Where(x => x.wRptType.Equals("T") && x.wAgentCode_Display.Equals(txtCode.Value)).LastOrDefault().wBalAmt.ToString("###,###,##0");
            txtSubLevelBal.Text = __LangDict["txtSubLevelBal"] + ":";
            txtSum.Text = __LangDict["txtSum"] + ":";
            wSum.Text = (__SubDataList.Where(x => x.wRptType.Equals("T") && x.wAgentCode_Display.Equals(txtCode.Value)).LastOrDefault().wBalAmt + __SubDataList.Where(x => x.wRptType.Equals("S") && x.wAgentCode_Display.Equals(txtCode.Value)).FirstOrDefault().wBalAmt).ToString("###,###,##0");
            wTotalBalAmt += Convert.ToInt32(__SubDataList.Where(x => x.wRptType.Equals("T") && x.wAgentCode_Display.Equals(txtCode.Value)).LastOrDefault().wBalAmt
                + __SubDataList.Where(x => x.wRptType.Equals("S") && x.wAgentCode_Display.Equals(txtCode.Value)).FirstOrDefault().wBalAmt);
            wTotalOAmt += Convert.ToInt32(__SubDataList.Where(x => x.wRptType.Equals("S") && x.wAgentCode_Display.Equals(txtCode.Value)).FirstOrDefault().wOAmt);
            wTotalRAmt += Convert.ToInt32(__SubDataList.Where(x => x.wRptType.Equals("S") && x.wAgentCode_Display.Equals(txtCode.Value)).FirstOrDefault().wRAmt);
        }

        private void AtRptMarker_ReportStart(object sender, EventArgs e) {

        }

        private void groupHeader1_Format(object sender, EventArgs e) {
            txtAccount.Text = __LangDict["txtAccount"].ToString();
            txtName.Text = string.Concat("(", __SubDataList.Where(x => x.wAgentCode_Display.Equals(txtCode.Value)).FirstOrDefault().wAgentName, ")");
            if (__SubDataList.Any(x => x.wAgentCode_Display.Equals(txtCode.Value) && x.wRptType.Equals("B"))) {
                txtBFAmount.Visible = true;
                wBFOAmt.Visible = true;
                wBFRAmt.Visible = true;
                wBFBalAmt.Visible = true;
                txtBFAmount.Text = __LangDict["txtBFAmount"].ToString();
                wBFOAmt.Text = __SubDataList.FirstOrDefault(x => x.wAgentCode_Display.Equals(txtCode.Value) && x.wRptType.Equals("B")).wOAmt.ToString("###,###,##0");
                wBFRAmt.Text = __SubDataList.FirstOrDefault(x => x.wAgentCode_Display.Equals(txtCode.Value) && x.wRptType.Equals("B")).wRAmt.ToString("###,###,##0");
                wBFBalAmt.Text = __SubDataList.FirstOrDefault(x => x.wAgentCode_Display.Equals(txtCode.Value) && x.wRptType.Equals("B")).wBalAmt.ToString("###,###,##0");
            } else {
                txtBFAmount.Visible = false;
                wBFOAmt.Visible = false;
                wBFRAmt.Visible = false;
                wBFBalAmt.Visible = false;
            }
        }

    }
}
