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
    /// Summary description for AtRptMarker_Return.
    /// </summary>
    public partial class AtRptMarkerOp_Summary : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptMarkerOp_Summary()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
        }
    }
}
