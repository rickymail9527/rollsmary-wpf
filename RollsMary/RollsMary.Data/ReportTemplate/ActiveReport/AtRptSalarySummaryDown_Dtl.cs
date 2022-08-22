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
    /// Summary description for AtRptSalarySummaryDownDtl.
    /// </summary>
    public partial class AtRptSalarySummaryDown_Dtl : DataDynamics.ActiveReports.ActiveReport
    {
        private List<spqGetMthEndInfoResult> __SubDataList;
        public AtRptSalarySummaryDown_Dtl()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.2");
            float _top = float.Parse("0.1");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
        }

        public void SetParam(List<spqGetMthEndInfoResult> _SubDatalst)
        {
            __SubDataList = _SubDatalst;
        }
    }
}
