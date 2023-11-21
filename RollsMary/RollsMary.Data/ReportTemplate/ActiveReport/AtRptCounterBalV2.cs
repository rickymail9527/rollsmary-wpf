using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptCounterBal.
    /// </summary>
    public partial class AtRptCounterBalV2 : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptCounterBalV2()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.2");
            float _top = float.Parse("0.1");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
            
        }
        //*wcf start
        private List<SetCounterBalV3Result> __SubBalDataList;
        private string __showType = "";
        public void SetParam(List<SetCounterBalV3Result> _SubDatalst, string pShowType)
        {
            __SubBalDataList = _SubDatalst;
            //subReport1.Report = new AtRptChipTran2_Sub();
            //__SubDataList.ForEach(item =>
            //{
                
            //});
            __showType = pShowType;
        }

        private void pageHeader_Format(object sender, EventArgs e)
        {
            
        }

        private void detail_Format(object sender, EventArgs e)
        {

        }

        private void groupHeader3_Format(object sender, EventArgs e)
        {
            if (this.PageNumber > 1)
            {
                this.groupHeader3.Visible = false;
                //subReport1.Dispose();
                return;
            }
            subReport1.Report = new AtRptCounterBal_Sub();
            subReport1.Report.DataSource = __SubBalDataList;
            subReport1.Report.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pShowType", Value = __showType, PromptUser = false });
        }
         //*//* wcf end*/
    }
}
