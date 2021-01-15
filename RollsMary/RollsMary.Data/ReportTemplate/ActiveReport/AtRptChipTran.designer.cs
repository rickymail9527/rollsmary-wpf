namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptChipTran.
    /// </summary>
    partial class AtRptChipTran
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
            System.Resources.ResourceManager resources = new System.Resources.ResourceManager(typeof(AtRptChipTran));
            this.pageHeader = new DataDynamics.ActiveReports.PageHeader();
            this.label1 = new DataDynamics.ActiveReports.Label();
            this.reportInfo1 = new DataDynamics.ActiveReports.ReportInfo();
            this.txtCompany = new DataDynamics.ActiveReports.TextBox();
            this.label2 = new DataDynamics.ActiveReports.Label();
            this.label4 = new DataDynamics.ActiveReports.Label();
            this.label6 = new DataDynamics.ActiveReports.Label();
            this.label7 = new DataDynamics.ActiveReports.Label();
            this.label3 = new DataDynamics.ActiveReports.Label();
            this.label5 = new DataDynamics.ActiveReports.Label();
            this.label10 = new DataDynamics.ActiveReports.Label();
            this.label8 = new DataDynamics.ActiveReports.Label();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.textBox4 = new DataDynamics.ActiveReports.TextBox();
            this.textBox5 = new DataDynamics.ActiveReports.TextBox();
            this.textBox6 = new DataDynamics.ActiveReports.TextBox();
            this.textBox7 = new DataDynamics.ActiveReports.TextBox();
            this.line30 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.line5 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line8 = new DataDynamics.ActiveReports.Line();
            this.textBox10 = new DataDynamics.ActiveReports.TextBox();
            this.textBox13 = new DataDynamics.ActiveReports.TextBox();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.textBox2 = new DataDynamics.ActiveReports.TextBox();
            this.wAgentCode = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.groupHeader2 = new DataDynamics.ActiveReports.GroupHeader();
            this.label16 = new DataDynamics.ActiveReports.Label();
            this.groupFooter2 = new DataDynamics.ActiveReports.GroupFooter();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCompany)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label5)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox5)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox13)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label16)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label1,
            this.reportInfo1,
            this.txtCompany,
            this.label2,
            this.label4,
            this.label6,
            this.label7,
            this.label3,
            this.label5,
            this.label10,
            this.label8});
            this.pageHeader.Height = 0.8270833F;
            this.pageHeader.Name = "pageHeader";
            this.pageHeader.Format += new System.EventHandler(this.pageHeader_Format);
            // 
            // label1
            // 
            this.label1.DataField = "=param:pCompGroupName + \"存碼報表\"";
            this.label1.Height = 0.335F;
            this.label1.HyperLink = null;
            this.label1.Left = 0F;
            this.label1.Name = "label1";
            this.label1.Style = "font-family: PMingLiU; font-size: 20pt; text-align: center";
            this.label1.Text = "[@pCompGroupName] +存碼報表";
            this.label1.Top = 0F;
            this.label1.Width = 8.457001F;
            // 
            // reportInfo1
            // 
            this.reportInfo1.FormatString = "頁：{PageNumber} / {PageCount}";
            this.reportInfo1.Height = 0.2F;
            this.reportInfo1.Left = 7.124001F;
            this.reportInfo1.Name = "reportInfo1";
            this.reportInfo1.Style = "font-family: PMingLiU";
            this.reportInfo1.Top = 0.335F;
            this.reportInfo1.Width = 1.332999F;
            // 
            // txtCompany
            // 
            this.txtCompany.Height = 0.2F;
            this.txtCompany.Left = 0.097F;
            this.txtCompany.Name = "txtCompany";
            this.txtCompany.OutputFormat = resources.GetString("txtCompany.OutputFormat");
            this.txtCompany.Style = "font-family: PMingLiU";
            this.txtCompany.Text = "公司：";
            this.txtCompany.Top = 0.335F;
            this.txtCompany.Width = 7.027F;
            // 
            // label2
            // 
            this.label2.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label2.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label2.Height = 0.2F;
            this.label2.HyperLink = null;
            this.label2.Left = 0F;
            this.label2.Name = "label2";
            this.label2.Style = "font-family: PMingLiU";
            this.label2.Text = "日期";
            this.label2.Top = 0.625F;
            this.label2.Width = 1.135F;
            // 
            // label4
            // 
            this.label4.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label4.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label4.Height = 0.2F;
            this.label4.HyperLink = null;
            this.label4.Left = 2.215F;
            this.label4.Name = "label4";
            this.label4.Style = "font-family: PMingLiU";
            this.label4.Text = "單編號";
            this.label4.Top = 0.625F;
            this.label4.Width = 0.9889998F;
            // 
            // label6
            // 
            this.label6.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Height = 0.2F;
            this.label6.HyperLink = null;
            this.label6.Left = 3.204F;
            this.label6.Name = "label6";
            this.label6.Style = "font-family: PMingLiU; text-align: right";
            this.label6.Text = "存入(萬)";
            this.label6.Top = 0.625F;
            this.label6.Width = 0.8730001F;
            // 
            // label7
            // 
            this.label7.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Height = 0.2F;
            this.label7.HyperLink = null;
            this.label7.Left = 5.939F;
            this.label7.Name = "label7";
            this.label7.Padding = new DataDynamics.ActiveReports.PaddingEx(3, 0, 0, 0);
            this.label7.Style = "font-family: PMingLiU";
            this.label7.Text = "備註";
            this.label7.Top = 0.625F;
            this.label7.Width = 1.529F;
            // 
            // label3
            // 
            this.label3.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label3.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label3.Height = 0.2F;
            this.label3.HyperLink = null;
            this.label3.Left = 1.135F;
            this.label3.Name = "label3";
            this.label3.Style = "font-family: PMingLiU";
            this.label3.Text = "公司名稱";
            this.label3.Top = 0.625F;
            this.label3.Width = 1.08F;
            // 
            // label5
            // 
            this.label5.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label5.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label5.Height = 0.2F;
            this.label5.HyperLink = null;
            this.label5.Left = 4.879F;
            this.label5.Name = "label5";
            this.label5.Style = "font-family: PMingLiU; text-align: right";
            this.label5.Text = "結存金額(萬)";
            this.label5.Top = 0.625F;
            this.label5.Width = 1.06F;
            // 
            // label10
            // 
            this.label10.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Height = 0.2F;
            this.label10.HyperLink = null;
            this.label10.Left = 7.468F;
            this.label10.Name = "label10";
            this.label10.Style = "font-family: PMingLiU";
            this.label10.Text = "經手人";
            this.label10.Top = 0.625F;
            this.label10.Width = 0.989F;
            // 
            // label8
            // 
            this.label8.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label8.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label8.Height = 0.2F;
            this.label8.HyperLink = null;
            this.label8.Left = 4.077F;
            this.label8.Name = "label8";
            this.label8.Style = "font-family: PMingLiU; text-align: right";
            this.label8.Text = "提取(萬)";
            this.label8.Top = 0.625F;
            this.label8.Width = 0.802F;
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.textBox4,
            this.textBox5,
            this.textBox6,
            this.textBox7,
            this.line30,
            this.line3,
            this.textBox1,
            this.line5,
            this.line6,
            this.line1,
            this.line8,
            this.textBox10,
            this.textBox13,
            this.line4,
            this.textBox2});
            this.detail.Height = 0.2314167F;
            this.detail.KeepTogether = true;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // textBox4
            // 
            this.textBox4.DataField = "wRefNo";
            this.textBox4.Height = 0.2F;
            this.textBox4.Left = 2.215F;
            this.textBox4.Name = "textBox4";
            this.textBox4.Style = "font-family: PMingLiU";
            this.textBox4.Text = "[wRefNo]";
            this.textBox4.Top = 0F;
            this.textBox4.Width = 0.9890003F;
            // 
            // textBox5
            // 
            this.textBox5.DataField = "wCurDateTime";
            this.textBox5.Height = 0.2F;
            this.textBox5.Left = 0F;
            this.textBox5.Name = "textBox5";
            this.textBox5.OutputFormat = resources.GetString("textBox5.OutputFormat");
            this.textBox5.Style = "font-family: PMingLiU; text-align: center";
            this.textBox5.Text = "wCurDateTime";
            this.textBox5.Top = 0F;
            this.textBox5.Width = 1.135F;
            // 
            // textBox6
            // 
            this.textBox6.DataField = "wInAmt";
            this.textBox6.Height = 0.2F;
            this.textBox6.Left = 3.204F;
            this.textBox6.Name = "textBox6";
            this.textBox6.OutputFormat = resources.GetString("textBox6.OutputFormat");
            this.textBox6.Style = "font-family: PMingLiU; text-align: right";
            this.textBox6.Text = "wInAmt";
            this.textBox6.Top = 0F;
            this.textBox6.Width = 0.8729994F;
            // 
            // textBox7
            // 
            this.textBox7.DataField = "wRemark";
            this.textBox7.Height = 0.2F;
            this.textBox7.Left = 5.939F;
            this.textBox7.Name = "textBox7";
            this.textBox7.Padding = new DataDynamics.ActiveReports.PaddingEx(3, 0, 0, 0);
            this.textBox7.Style = "font-family: PMingLiU";
            this.textBox7.Text = "wRemark";
            this.textBox7.Top = 0F;
            this.textBox7.Width = 1.529F;
            // 
            // line30
            // 
            this.line30.AnchorBottom = true;
            this.line30.Height = 0.221F;
            this.line30.Left = 5.324F;
            this.line30.LineColor = System.Drawing.Color.White;
            this.line30.LineWeight = 1F;
            this.line30.Name = "line30";
            this.line30.Top = 0F;
            this.line30.Width = 0F;
            this.line30.X1 = 5.324F;
            this.line30.X2 = 5.324F;
            this.line30.Y1 = 0F;
            this.line30.Y2 = 0.221F;
            // 
            // line3
            // 
            this.line3.AnchorBottom = true;
            this.line3.Height = 0.221F;
            this.line3.Left = 4.264F;
            this.line3.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0F;
            this.line3.Width = 0F;
            this.line3.X1 = 4.264F;
            this.line3.X2 = 4.264F;
            this.line3.Y1 = 0F;
            this.line3.Y2 = 0.221F;
            // 
            // textBox1
            // 
            this.textBox1.DataField = "wCompanyCName";
            this.textBox1.Height = 0.2F;
            this.textBox1.Left = 1.135F;
            this.textBox1.Name = "textBox1";
            this.textBox1.Style = "font-family: PMingLiU";
            this.textBox1.Text = "wCompanyCName";
            this.textBox1.Top = 0F;
            this.textBox1.Width = 1.08F;
            // 
            // line5
            // 
            this.line5.AnchorBottom = true;
            this.line5.Height = 0.221F;
            this.line5.Left = 2.215F;
            this.line5.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line5.LineWeight = 1F;
            this.line5.Name = "line5";
            this.line5.Top = 0F;
            this.line5.Width = 0F;
            this.line5.X1 = 2.215F;
            this.line5.X2 = 2.215F;
            this.line5.Y1 = 0F;
            this.line5.Y2 = 0.221F;
            // 
            // line6
            // 
            this.line6.AnchorBottom = true;
            this.line6.Height = 0.221F;
            this.line6.Left = 1.135F;
            this.line6.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0F;
            this.line6.Width = 0F;
            this.line6.X1 = 1.135F;
            this.line6.X2 = 1.135F;
            this.line6.Y1 = 0F;
            this.line6.Y2 = 0.221F;
            // 
            // line1
            // 
            this.line1.AnchorBottom = true;
            this.line1.Height = 0.221F;
            this.line1.Left = -1.192093E-07F;
            this.line1.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0F;
            this.line1.Width = 0F;
            this.line1.X1 = -1.192093E-07F;
            this.line1.X2 = -1.192093E-07F;
            this.line1.Y1 = 0F;
            this.line1.Y2 = 0.221F;
            // 
            // line8
            // 
            this.line8.Height = 0F;
            this.line8.Left = 0F;
            this.line8.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line8.LineWeight = 1F;
            this.line8.Name = "line8";
            this.line8.Top = 0F;
            this.line8.Width = 8.113F;
            this.line8.X1 = 0F;
            this.line8.X2 = 8.113F;
            this.line8.Y1 = 0F;
            this.line8.Y2 = 0F;
            // 
            // textBox10
            // 
            this.textBox10.DataField = "wTotSetAmt_Cash";
            this.textBox10.Height = 0.2F;
            this.textBox10.Left = 4.879F;
            this.textBox10.Name = "textBox10";
            this.textBox10.OutputFormat = resources.GetString("textBox10.OutputFormat");
            this.textBox10.Style = "font-family: PMingLiU; text-align: right";
            this.textBox10.Text = "wTotSetAmt_Cash";
            this.textBox10.Top = 0F;
            this.textBox10.Width = 1.06F;
            // 
            // textBox13
            // 
            this.textBox13.DataField = "wUpdByCName";
            this.textBox13.Height = 0.2F;
            this.textBox13.Left = 7.468F;
            this.textBox13.Name = "textBox13";
            this.textBox13.Style = "font-family: PMingLiU";
            this.textBox13.Text = "wUpdByCName";
            this.textBox13.Top = 0F;
            this.textBox13.Width = 0.9890003F;
            // 
            // line4
            // 
            this.line4.AnchorBottom = true;
            this.line4.Height = 0.221F;
            this.line4.Left = 7.343F;
            this.line4.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(255)))), ((int)(((byte)(255)))), ((int)(((byte)(255)))));
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0F;
            this.line4.Width = 0F;
            this.line4.X1 = 7.343F;
            this.line4.X2 = 7.343F;
            this.line4.Y1 = 0F;
            this.line4.Y2 = 0.221F;
            // 
            // textBox2
            // 
            this.textBox2.DataField = "wOutAmt";
            this.textBox2.Height = 0.2F;
            this.textBox2.Left = 4.077F;
            this.textBox2.Name = "textBox2";
            this.textBox2.OutputFormat = resources.GetString("textBox2.OutputFormat");
            this.textBox2.Style = "color: Red; font-family: PMingLiU; text-align: right";
            this.textBox2.Text = "wOutAmt";
            this.textBox2.Top = 0F;
            this.textBox2.Width = 0.802F;
            // 
            // wAgentCode
            // 
            this.wAgentCode.DataField = "= System.String.Format(\"{0} ({1})\", wAgentCode, wAgentCName)";
            this.wAgentCode.Height = 0.2F;
            this.wAgentCode.Left = 0.396F;
            this.wAgentCode.Name = "wAgentCode";
            this.wAgentCode.Style = "font-family: PMingLiU; text-justify: distribute-all-lines";
            this.wAgentCode.Text = "CodeAndName";
            this.wAgentCode.Top = 0F;
            this.wAgentCode.Width = 8.061001F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // groupHeader1
            // 
            this.groupHeader1.DataField = "wCompNo";
            this.groupHeader1.Height = 0F;
            this.groupHeader1.KeepTogether = true;
            this.groupHeader1.Name = "groupHeader1";
            this.groupHeader1.RepeatStyle = DataDynamics.ActiveReports.RepeatStyle.OnColumn;
            // 
            // groupFooter1
            // 
            this.groupFooter1.Height = 0F;
            this.groupFooter1.Name = "groupFooter1";
            // 
            // groupHeader2
            // 
            this.groupHeader2.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wAgentCode,
            this.label16});
            this.groupHeader2.DataField = "wAgentCodeIn";
            this.groupHeader2.Height = 0.2F;
            this.groupHeader2.Name = "groupHeader2";
            // 
            // label16
            // 
            this.label16.Height = 0.2F;
            this.label16.HyperLink = null;
            this.label16.Left = 0F;
            this.label16.Name = "label16";
            this.label16.Style = "background-color: White; font-family: PMingLiU; text-align: left";
            this.label16.Text = "戶口:";
            this.label16.Top = 0F;
            this.label16.Width = 0.396F;
            // 
            // groupFooter2
            // 
            this.groupFooter2.Height = 0F;
            this.groupFooter2.Name = "groupFooter2";
            // 
            // AtRptChipTran
            // 
            this.MasterReport = false;
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 8.457001F;
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.groupHeader2);
            this.Sections.Add(this.groupHeader1);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.groupFooter1);
            this.Sections.Add(this.groupFooter2);
            this.Sections.Add(this.pageFooter);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCompany)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label5)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox5)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox13)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label16)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.Label label1;
        private DataDynamics.ActiveReports.ReportInfo reportInfo1;
        private DataDynamics.ActiveReports.TextBox txtCompany;
        private DataDynamics.ActiveReports.Label label4;
        private DataDynamics.ActiveReports.Label label6;
        private DataDynamics.ActiveReports.Label label7;
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.TextBox textBox1;
        private DataDynamics.ActiveReports.TextBox textBox4;
        private DataDynamics.ActiveReports.TextBox textBox5;
        private DataDynamics.ActiveReports.TextBox textBox6;
        private DataDynamics.ActiveReports.TextBox textBox7;
        private DataDynamics.ActiveReports.TextBox wAgentCode;
        private DataDynamics.ActiveReports.Line line30;
        private DataDynamics.ActiveReports.GroupHeader groupHeader2;
        private DataDynamics.ActiveReports.GroupFooter groupFooter2;
        private DataDynamics.ActiveReports.Line line3;
        private DataDynamics.ActiveReports.Label label2;
        private DataDynamics.ActiveReports.Label label16;
        private DataDynamics.ActiveReports.Label label3;
        private DataDynamics.ActiveReports.Line line5;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.Line line8;
        private DataDynamics.ActiveReports.Label label5;
        private DataDynamics.ActiveReports.TextBox textBox10;
        private DataDynamics.ActiveReports.Label label10;
        private DataDynamics.ActiveReports.TextBox textBox13;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.Label label8;
        private DataDynamics.ActiveReports.TextBox textBox2;
    }
}
