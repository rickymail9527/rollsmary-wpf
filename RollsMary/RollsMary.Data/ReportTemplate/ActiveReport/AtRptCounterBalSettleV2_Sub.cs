using System;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptCounterBalSettleV2_Sub.
    /// </summary>
    public partial class AtRptCounterBalSettleV2_Sub : DataDynamics.ActiveReports.ActiveReport
    {

        public AtRptCounterBalSettleV2_Sub()
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
        }

        private void reportHeader1_Format(object sender, EventArgs e) {
            if (txtShowType.Text=="B"){
                textBox13.Visible =false;
                textBox31.Visible =false;
                textBox14.Visible =false;
                textBox32.Visible =false;
                textBox33.Visible =false;
                textBox15.Visible =false;
                textBox21.Visible =false;
                textBox3.Visible =false;
                textBox4.Visible =false;
                textBox22.Visible =false;
                textBox23.Visible =false;
                textBox5.Visible = false;
            }
        }
    }
}
