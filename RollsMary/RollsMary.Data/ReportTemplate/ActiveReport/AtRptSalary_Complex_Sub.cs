using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalary_Complex_Sub.
    /// </summary>
    public partial class AtRptSalary_Complex_Sub : DataDynamics.ActiveReports.ActiveReport
    {
            public AtRptSalary_Complex_Sub() {
                //
                // Required for Windows Form Designer support
                //
                InitializeComponent();
                this.PageSettings.Margins.Left = 0;
                this.PageSettings.Margins.Right = 0;
                this.Document.Printer.PrinterName = "";
            }
    
    }
}
