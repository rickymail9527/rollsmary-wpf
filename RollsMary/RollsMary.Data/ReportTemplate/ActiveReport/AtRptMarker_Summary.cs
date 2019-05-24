using System;
using System.Collections.Generic;
using System.Linq;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptMarker_Return.
    /// </summary>
    public partial class AtRptMarker_Summary : DataDynamics.ActiveReports.ActiveReport {
       // private List<GetRptLangResult> __LangList;
        private string __Lang = "HKG";
        public string __AllStr = "所有";
        public AtRptMarker_Summary(string _allStr) {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            __AllStr = _allStr;
        }

        private void detail_Format(object sender, EventArgs e) {
            textBox5.Text = __Lang == "ENG" ? __AllStr + " " + textBox5.Text : __AllStr + textBox5.Text;
        }
    }
}
