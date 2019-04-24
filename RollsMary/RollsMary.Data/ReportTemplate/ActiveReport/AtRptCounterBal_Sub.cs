using System;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptCounterBal_Sub.
    /// </summary>
    public partial class AtRptCounterBal_Sub : DataDynamics.ActiveReports.ActiveReport
    {
        private string __showType="";
        public AtRptCounterBal_Sub()
        {
            //
            // Required for Windows Form Designer support
            //            
            InitializeComponent();

        }
        private void reportHeader1_Format(object sender, EventArgs e) {
            if (txtShowType.Text  =="B") {
                textBox4.Visible =false;
                label4.Visible =false;
                textBox5.Visible =false;
                label5.Visible =false;    
                textBox14.Visible =false;
                label13.Visible =false;
                textBox11.Visible =false;
                label14.Visible = false;
            }
        }
    }
}
