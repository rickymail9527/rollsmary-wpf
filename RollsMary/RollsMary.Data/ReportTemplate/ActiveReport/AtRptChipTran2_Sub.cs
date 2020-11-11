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
    /// Summary description for AtRptChipTran2_Sub.
    /// </summary>
    public partial class AtRptChipTran2_Sub : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptChipTran2_Sub()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
        }
    }
}
