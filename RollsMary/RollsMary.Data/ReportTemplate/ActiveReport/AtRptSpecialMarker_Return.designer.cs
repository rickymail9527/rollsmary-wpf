using RollsMary.Share.Global.Constants;
namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptSpecialMarker_Return.
    /// </summary>
    partial class AtRptSpecialMarker_Return
    {
        private DataDynamics.ActiveReports.PageHeader pageHeader;
        private DataDynamics.ActiveReports.Detail detail;
        private DataDynamics.ActiveReports.PageFooter pageFooter;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
            }
            base.Dispose(disposing);
        }

        #region ActiveReport Designer generated code
        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            this.pageHeader = new DataDynamics.ActiveReports.PageHeader();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.label1 = new DataDynamics.ActiveReports.Label();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.label2 = new DataDynamics.ActiveReports.Label();
            this.textBox2 = new DataDynamics.ActiveReports.TextBox();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line5 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.textBox3 = new DataDynamics.ActiveReports.TextBox();
            this.textBox4 = new DataDynamics.ActiveReports.TextBox();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.line7 = new DataDynamics.ActiveReports.Line();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Height = 0F;
            this.pageHeader.Name = "pageHeader";
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label1,
            this.textBox1,
            this.label2,
            this.textBox2,
            this.line1,
            this.line2,
            this.line3,
            this.line4,
            this.line5,
            this.line6});
            this.detail.Height = 0.2F;
            this.detail.Name = "detail";
            // 
            // label1
            // 
            this.label1.Height = 0.2F;
            this.label1.HyperLink = null;
            this.label1.Left = 0.083F;
            this.label1.Name = "label1";
            this.label1.Style = "font-family: PMingLiU";
            this.label1.Text = "日期：";
            this.label1.Top = 0F;
            this.label1.Width = 0.531F;
            // 
            // textBox1
            // 
            this.textBox1.DataField = "wDate";
            this.textBox1.Height = 0.2F;
            this.textBox1.Left = 0.614F;
            this.textBox1.Name = "textBox1";
            this.textBox1.OutputFormat = "yyyy-MM-dd";
            this.textBox1.Text = "wDate";
            this.textBox1.Top = 0F;
            this.textBox1.Width = 0.8329999F;
            // 
            // label2
            // 
            this.label2.Height = 0.2F;
            this.label2.HyperLink = null;
            this.label2.Left = 1.447F;
            this.label2.Name = "label2";
            this.label2.Style = "font-family: PMingLiU";
            this.label2.Text = "歸還額：";
            this.label2.Top = 0F;
            this.label2.Width = 0.66F;
            // 
            // textBox2
            // 
            this.textBox2.DataField = "wAmount";
            this.textBox2.Height = 0.2F;
            this.textBox2.Left = 2.107F;
            this.textBox2.Name = "textBox2";
            this.textBox2.OutputFormat = ConstantString.STR_AMT_FORMAT;
            this.textBox2.RightToLeft = true;
            this.textBox2.Style = "font-family: PMingLiU";
            this.textBox2.Text = "wAmount";
            this.textBox2.Top = 0F;
            this.textBox2.Width = 1.157F;
            // 
            // line1
            // 
            this.line1.Height = 0F;
            this.line1.Left = 0F;
            this.line1.LineColor = System.Drawing.Color.White;
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0F;
            this.line1.Width = 3.854F;
            this.line1.X1 = 0F;
            this.line1.X2 = 3.854F;
            this.line1.Y1 = 0F;
            this.line1.Y2 = 0F;
            // 
            // line2
            // 
            this.line2.Height = 0F;
            this.line2.Left = 0F;
            this.line2.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0.2F;
            this.line2.Width = 3.854F;
            this.line2.X1 = 0F;
            this.line2.X2 = 3.854F;
            this.line2.Y1 = 0.2F;
            this.line2.Y2 = 0.2F;
            // 
            // line3
            // 
            this.line3.AnchorBottom = true;
            this.line3.Height = 0.2F;
            this.line3.Left = 0.614F;
            this.line3.LineColor = System.Drawing.Color.White;
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0F;
            this.line3.Width = 0F;
            this.line3.X1 = 0.614F;
            this.line3.X2 = 0.614F;
            this.line3.Y1 = 0F;
            this.line3.Y2 = 0.2F;
            // 
            // line4
            // 
            this.line4.AnchorBottom = true;
            this.line4.Height = 0.2F;
            this.line4.Left = -5.960464E-08F;
            this.line4.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0F;
            this.line4.Width = 0F;
            this.line4.X1 = -5.960464E-08F;
            this.line4.X2 = -5.960464E-08F;
            this.line4.Y1 = 0F;
            this.line4.Y2 = 0.2F;
            // 
            // line5
            // 
            this.line5.AnchorBottom = true;
            this.line5.Height = 0.2F;
            this.line5.Left = 1.447F;
            this.line5.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line5.LineWeight = 1F;
            this.line5.Name = "line5";
            this.line5.Top = 0F;
            this.line5.Width = 0F;
            this.line5.X1 = 1.447F;
            this.line5.X2 = 1.447F;
            this.line5.Y1 = 0F;
            this.line5.Y2 = 0.2F;
            // 
            // line6
            // 
            this.line6.AnchorBottom = true;
            this.line6.Height = 0.2F;
            this.line6.Left = 2.107F;
            this.line6.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0F;
            this.line6.Width = 0F;
            this.line6.X1 = 2.107F;
            this.line6.X2 = 2.107F;
            this.line6.Y1 = 0F;
            this.line6.Y2 = 0.2F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // textBox3
            // 
            this.textBox3.DataField = "wCurrCode";
            this.textBox3.Height = 0.2F;
            this.textBox3.Left = 0.905F;
            this.textBox3.Name = "textBox3";
            this.textBox3.Style = "font-family: PMingLiU; font-size: 9pt; ddo-char-set: 0";
            this.textBox3.Text = "wCurrCode";
            this.textBox3.Top = 0F;
            this.textBox3.Width = 1F;
            // 
            // textBox4
            // 
            this.textBox4.DataField = "wAmount";
            this.textBox4.Height = 0.2F;
            this.textBox4.Left = 1.905F;
            this.textBox4.Name = "textBox4";
            this.textBox4.OutputFormat = ConstantString.STR_AMT_FORMAT;
            this.textBox4.RightToLeft = true;
            this.textBox4.Style = "font-family: PMingLiU; font-size: 9pt; ddo-char-set: 0";
            this.textBox4.SummaryGroup = "groupHeader1";
            this.textBox4.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.All;
            this.textBox4.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox4.Text = "Sum(wAmount)";
            this.textBox4.Top = 0F;
            this.textBox4.Width = 1.359F;
            // 
            // groupHeader1
            // 
            this.groupHeader1.Height = 0F;
            this.groupHeader1.Name = "groupHeader1";
            // 
            // groupFooter1
            // 
            this.groupFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.textBox4,
            this.textBox3,
            this.line7});
            this.groupFooter1.Height = 0.2F;
            this.groupFooter1.Name = "groupFooter1";
            // 
            // line7
            // 
            this.line7.AnchorBottom = true;
            this.line7.Height = 0.2F;
            this.line7.Left = 1.905F;
            this.line7.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line7.LineWeight = 1F;
            this.line7.Name = "line7";
            this.line7.Top = 0F;
            this.line7.Width = 0F;
            this.line7.X1 = 1.905F;
            this.line7.X2 = 1.905F;
            this.line7.Y1 = 0F;
            this.line7.Y2 = 0.2F;
            // 
            // AtRptSpecialMarker_Return
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 3.8545F;
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.groupHeader1);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.groupFooter1);
            this.Sections.Add(this.pageFooter);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.Label label1;
        private DataDynamics.ActiveReports.TextBox textBox1;
        private DataDynamics.ActiveReports.Label label2;
        private DataDynamics.ActiveReports.TextBox textBox2;
        private DataDynamics.ActiveReports.TextBox textBox3;
        private DataDynamics.ActiveReports.TextBox textBox4;
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.Line line2;
        private DataDynamics.ActiveReports.Line line3;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.Line line5;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.Line line7;
    }
}
