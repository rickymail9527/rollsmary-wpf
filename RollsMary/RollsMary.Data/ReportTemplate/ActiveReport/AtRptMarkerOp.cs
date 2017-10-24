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

namespace RollsMary.Wcf.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptMarkerOp.
    /// </summary>
    public partial class AtRptMarkerOp : DataDynamics.ActiveReports.ActiveReport
    {
        private List<spqGetMarkerOpReportResult> __SubDataList;
        public AtRptMarkerOp()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, 0, (float)0.05, 0);
        }
        public void SetOpParam(List<spqGetMarkerOpReportResult> _SubDatalst)
        {
            __SubDataList = _SubDatalst;
        }

        private void groupHeader2_Format(object sender, EventArgs e)
        {
            //switch (wTranGroup.Text)
            //{
            //    case "SO":
            //        wTranGroup.Text = "股本";
            //        break;
            //    case "IO":
            //        wTranGroup.Text = "IOU";
            //        break;
            //    default:
            //        wTranGroup.Text = "公司U";
            //        break;
            //}

            //wAgentCodeAndName.Text = String.Format("{0} ({1})", this.Fields["wAgentCode"].Value.ToString(), this.Fields["wAgentCName"].Value.ToString());
        }

        private void groupFooter2_Format(object sender, EventArgs e)
        {
            switch (wTranTypeInSum.Text)
            {
                case "SO":
                    wTranTypeInSum.Text = "股本總額:";
                    break;
                case "IO":
                    wTranTypeInSum.Text = "IOU總額:";
                    break;
                default:
                    wTranTypeInSum.Text = "公司U總額:";
                    break;
            }
        }

        //private int r_count;
        private void detail_Format(object sender, EventArgs e)
        {
            //if (r_count % 2 == 0)
            //{
            //    this.detail.BackColor = System.Drawing.Color.Transparent;
            //}
            //else
            //{
            //    this.detail.BackColor = System.Drawing.Color.LightGray;
            //}
            //r_count++;

            List<spqGetMarkerOpReportResult> _lst = __SubDataList.Where(q => 
                (q.wTranType == "SR" || q.wTranType == "IR" || q.wTranType == "CIR") && 
                q.wAgentCodeIn == wAgentCodeIn.Text && q.wRefNo == wRefNo.Text).ToList();
            if (_lst.Count() == 0)
            {
                subRpt.Visible = false;
                subRpt.Height = 0;
                detail.Height = (float)0.2;
            }
            else
            {
                subRpt.Visible = true;
                subRpt.Height = (float)0.19;
                detail.Height = (float)0.39;
                subRpt.Report = new AtRptMarkerOp_Return();
                subRpt.Report.DataSource = _lst;
                line7.Visible = false;
                line8.Visible = false;
                line9.Visible = false;
                line10.Visible = false;
            }
        
        }

        private void groupFooter3_Format(object sender, EventArgs e)
        {

        }

        private void reportFooter1_Format(object sender, EventArgs e)
        {
            subReportSummary.Report = new AtRptMarkerOp_Summary();
            var query = (from t in __SubDataList
                         group t by new {t.wTranType, t.wTranGroup, t.wCurrCode }
                             into grp
                             select new
                             {
                                 grp.Key.wTranType,
                                 grp.Key.wTranGroup,
                                 grp.Key.wCurrCode,
                                 wTotalAmount = grp.Sum(t => t.wAmount),
                                 wTotalOutstanding = grp.Sum(t => t.wOutstanding),
                             }).OrderBy(q => q.wTranType).OrderBy(q => q.wCurrCode).ToList();
            subReportSummary.Report.DataSource = query;
        }

        private void pageHeader_Format(object sender, EventArgs e)
        {
            
        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            wAgentSum.Text = wAgentSum.Text + "總額:";
        }
    }
}
