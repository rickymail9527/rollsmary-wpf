namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptIOU2.
    /// </summary>
    partial class AtRptIOU2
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
            System.Resources.ResourceManager resources = new System.Resources.ResourceManager(typeof(AtRptIOU2));
            this.pageHeader = new DataDynamics.ActiveReports.PageHeader();
            this.label1 = new DataDynamics.ActiveReports.Label();
            this.label2 = new DataDynamics.ActiveReports.Label();
            this.label3 = new DataDynamics.ActiveReports.Label();
            this.label4 = new DataDynamics.ActiveReports.Label();
            this.tbpComp = new DataDynamics.ActiveReports.TextBox();
            this.pLineGrp = new DataDynamics.ActiveReports.TextBox();
            this.pDate = new DataDynamics.ActiveReports.TextBox();
            this.label20 = new DataDynamics.ActiveReports.Label();
            this.label21 = new DataDynamics.ActiveReports.Label();
            this.reportInfo1 = new DataDynamics.ActiveReports.ReportInfo();
            this.reportInfo2 = new DataDynamics.ActiveReports.ReportInfo();
            this.label11 = new DataDynamics.ActiveReports.Label();
            this.label12 = new DataDynamics.ActiveReports.Label();
            this.label13 = new DataDynamics.ActiveReports.Label();
            this.label5 = new DataDynamics.ActiveReports.Label();
            this.label6 = new DataDynamics.ActiveReports.Label();
            this.txtPrintedSite = new DataDynamics.ActiveReports.TextBox();
            this.txtPrtDateTime = new DataDynamics.ActiveReports.TextBox();
            this.lblPrintedSite = new DataDynamics.ActiveReports.Label();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.textBox9 = new DataDynamics.ActiveReports.TextBox();
            this.textBox5 = new DataDynamics.ActiveReports.TextBox();
            this.textBox7 = new DataDynamics.ActiveReports.TextBox();
            this.textBox8 = new DataDynamics.ActiveReports.TextBox();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line5 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.line7 = new DataDynamics.ActiveReports.Line();
            this.line8 = new DataDynamics.ActiveReports.Line();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.textBox2 = new DataDynamics.ActiveReports.TextBox();
            this.line9 = new DataDynamics.ActiveReports.Line();
            this.line10 = new DataDynamics.ActiveReports.Line();
            this.line11 = new DataDynamics.ActiveReports.Line();
            this.line12 = new DataDynamics.ActiveReports.Line();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbpComp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pLineGrp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label20)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label21)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label12)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label13)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label5)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox9)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox5)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label1,
            this.label2,
            this.label3,
            this.label4,
            this.tbpComp,
            this.pLineGrp,
            this.pDate,
            this.label20,
            this.label21,
            this.reportInfo1,
            this.reportInfo2,
            this.label11,
            this.label12,
            this.label13,
            this.label5,
            this.label6,
            this.txtPrintedSite,
            this.txtPrtDateTime,
            this.lblPrintedSite});
            this.pageHeader.Height = 1.796417F;
            this.pageHeader.Name = "pageHeader";
            // 
            // label1
            // 
            this.label1.DataField = "=param: pCompGroupName + \"借貸總數表\"";
            this.label1.Height = 0.294F;
            this.label1.HyperLink = null;
            this.label1.Left = 0F;
            this.label1.Name = "label1";
            this.label1.Style = "font-family: PMingLiU; font-size: 16pt; font-weight: bold; text-align: center";
            this.label1.Text = "[@pCompGroupName] +借貸總數表";
            this.label1.Top = 0F;
            this.label1.Width = 6.231F;
            // 
            // label2
            // 
            this.label2.Height = 0.2F;
            this.label2.HyperLink = null;
            this.label2.Left = 0F;
            this.label2.Name = "label2";
            this.label2.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.label2.Text = "組別:";
            this.label2.Top = 0.427F;
            this.label2.Width = 0.531F;
            // 
            // label3
            // 
            this.label3.Height = 0.2F;
            this.label3.HyperLink = null;
            this.label3.Left = 0F;
            this.label3.Name = "label3";
            this.label3.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.label3.Text = "戶口:";
            this.label3.Top = 0.6269999F;
            this.label3.Width = 0.531F;
            // 
            // label4
            // 
            this.label4.Height = 0.2F;
            this.label4.HyperLink = null;
            this.label4.Left = 0F;
            this.label4.Name = "label4";
            this.label4.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.label4.Text = "公司:";
            this.label4.Top = 0.827F;
            this.label4.Width = 0.531F;
            // 
            // tbpComp
            // 
            this.tbpComp.DataField = "=param: pCompanies";
            this.tbpComp.Height = 0.4390002F;
            this.tbpComp.Left = 0.531F;
            this.tbpComp.Name = "tbpComp";
            this.tbpComp.Style = "font-family: PMingLiU";
            this.tbpComp.Text = "@pCompanies";
            this.tbpComp.Top = 0.827F;
            this.tbpComp.Width = 5.469F;
            // 
            // pLineGrp
            // 
            this.pLineGrp.DataField = "=param: pLineGrp";
            this.pLineGrp.Height = 0.2F;
            this.pLineGrp.Left = 0.531F;
            this.pLineGrp.Name = "pLineGrp";
            this.pLineGrp.OutputFormat = resources.GetString("pLineGrp.OutputFormat");
            this.pLineGrp.Style = "font-family: PMingLiU; vertical-align: middle";
            this.pLineGrp.Text = "@pLineGrp";
            this.pLineGrp.Top = 0.427F;
            this.pLineGrp.Width = 1.681F;
            // 
            // pDate
            // 
            this.pDate.DataField = "=param: pDate";
            this.pDate.Height = 0.2F;
            this.pDate.Left = 0.531F;
            this.pDate.Name = "pDate";
            this.pDate.Style = "font-family: PMingLiU; vertical-align: middle";
            this.pDate.Text = "@pDate";
            this.pDate.Top = 0.627F;
            this.pDate.Width = 1.681F;
            // 
            // label20
            // 
            this.label20.Height = 0.2F;
            this.label20.HyperLink = null;
            this.label20.Left = 4.009F;
            this.label20.Name = "label20";
            this.label20.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.label20.Text = "列印日期: ";
            this.label20.Top = 0.227F;
            this.label20.Width = 0.729F;
            // 
            // label21
            // 
            this.label21.Height = 0.2F;
            this.label21.HyperLink = null;
            this.label21.Left = 4.009F;
            this.label21.Name = "label21";
            this.label21.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.label21.Text = "頁數: ";
            this.label21.Top = 0.627F;
            this.label21.Width = 0.7289993F;
            // 
            // reportInfo1
            // 
            this.reportInfo1.FormatString = "{PageNumber} / {PageCount}";
            this.reportInfo1.Height = 0.2F;
            this.reportInfo1.Left = 4.752F;
            this.reportInfo1.MultiLine = false;
            this.reportInfo1.Name = "reportInfo1";
            this.reportInfo1.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.reportInfo1.Top = 0.627F;
            this.reportInfo1.Width = 1.247999F;
            // 
            // reportInfo2
            // 
            this.reportInfo2.FormatString = "{RunDateTime:yyyy-MM-dd HH:mm}";
            this.reportInfo2.Height = 0.2F;
            this.reportInfo2.Left = 2.761F;
            this.reportInfo2.MultiLine = false;
            this.reportInfo2.Name = "reportInfo2";
            this.reportInfo2.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.reportInfo2.Top = 0.514F;
            this.reportInfo2.Visible = false;
            this.reportInfo2.Width = 1.248F;
            // 
            // label11
            // 
            this.label11.Border.BottomColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label11.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label11.Border.LeftColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label11.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label11.Border.RightColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label11.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label11.Border.TopColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label11.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label11.Height = 0.2F;
            this.label11.HyperLink = null;
            this.label11.Left = 2.4F;
            this.label11.Name = "label11";
            this.label11.Style = "font-family: PMingLiU";
            this.label11.Text = "借貸額(萬)";
            this.label11.Top = 1.596F;
            this.label11.Width = 1.2F;
            // 
            // label12
            // 
            this.label12.Border.BottomColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label12.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label12.Border.LeftColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label12.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label12.Border.RightColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label12.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label12.Border.TopColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label12.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label12.Height = 0.2F;
            this.label12.HyperLink = null;
            this.label12.Left = 3.6F;
            this.label12.Name = "label12";
            this.label12.Style = "font-family: PMingLiU";
            this.label12.Text = "歸還額(萬)";
            this.label12.Top = 1.596F;
            this.label12.Width = 1.2F;
            // 
            // label13
            // 
            this.label13.Border.BottomColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label13.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label13.Border.LeftColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label13.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label13.Border.RightColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label13.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label13.Border.TopColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label13.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label13.Height = 0.2F;
            this.label13.HyperLink = null;
            this.label13.Left = 4.8F;
            this.label13.Name = "label13";
            this.label13.Style = "font-family: PMingLiU";
            this.label13.Text = "總額(萬)";
            this.label13.Top = 1.596F;
            this.label13.Width = 1.2F;
            // 
            // label5
            // 
            this.label5.Border.BottomColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label5.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label5.Border.LeftColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label5.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label5.Border.RightColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label5.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label5.Border.TopColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label5.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label5.Height = 0.2F;
            this.label5.HyperLink = null;
            this.label5.Left = 1.2F;
            this.label5.Name = "label5";
            this.label5.Style = "font-family: PMingLiU";
            this.label5.Text = "名稱";
            this.label5.Top = 1.596F;
            this.label5.Width = 1.2F;
            // 
            // label6
            // 
            this.label6.Border.BottomColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label6.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Border.LeftColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label6.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Border.RightColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label6.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Border.TopColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label6.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Height = 0.2F;
            this.label6.HyperLink = null;
            this.label6.Left = 0F;
            this.label6.Name = "label6";
            this.label6.Style = "font-family: PMingLiU";
            this.label6.Text = "代理號碼";
            this.label6.Top = 1.596F;
            this.label6.Width = 1.2F;
            // 
            // txtPrintedSite
            // 
            this.txtPrintedSite.DataField = "=param:pPrtSiteCName";
            this.txtPrintedSite.Height = 0.2F;
            this.txtPrintedSite.Left = 4.738F;
            this.txtPrintedSite.Name = "txtPrintedSite";
            this.txtPrintedSite.Style = "font-family: PMingLiU";
            this.txtPrintedSite.Text = "@pPrtSiteCName";
            this.txtPrintedSite.Top = 0.427F;
            this.txtPrintedSite.Width = 1.257001F;
            // 
            // txtPrtDateTime
            // 
            this.txtPrtDateTime.DataField = "=param:pPrtDateTime";
            this.txtPrtDateTime.Height = 0.2F;
            this.txtPrtDateTime.Left = 4.738F;
            this.txtPrtDateTime.Name = "txtPrtDateTime";
            this.txtPrtDateTime.Style = "font-family: PMingLiU";
            this.txtPrtDateTime.Text = "@pPrtDateTime";
            this.txtPrtDateTime.Top = 0.227F;
            this.txtPrtDateTime.Width = 1.257F;
            // 
            // lblPrintedSite
            // 
            this.lblPrintedSite.Height = 0.2F;
            this.lblPrintedSite.HyperLink = null;
            this.lblPrintedSite.Left = 4.009F;
            this.lblPrintedSite.Name = "lblPrintedSite";
            this.lblPrintedSite.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle; ddo-char-set: 1" +
    "";
            this.lblPrintedSite.Text = "列印地點: ";
            this.lblPrintedSite.Top = 0.427F;
            this.lblPrintedSite.Width = 0.7289993F;
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.textBox9,
            this.textBox5,
            this.textBox7,
            this.textBox8,
            this.textBox1,
            this.line1,
            this.line2,
            this.line3,
            this.line4,
            this.line5,
            this.line6,
            this.line7,
            this.line8});
            this.detail.Height = 0.241F;
            this.detail.Name = "detail";
            // 
            // textBox9
            // 
            this.textBox9.DataField = "rAgentCName";
            this.textBox9.Height = 0.241F;
            this.textBox9.Left = 1.2F;
            this.textBox9.Name = "textBox9";
            this.textBox9.Style = "font-family: PMingLiU";
            this.textBox9.Text = "rAgentCName";
            this.textBox9.Top = 0F;
            this.textBox9.Width = 1.2F;
            // 
            // textBox5
            // 
            this.textBox5.DataField = "= rCrdAmt/ 10000";
            this.textBox5.Height = 0.241F;
            this.textBox5.Left = 2.4F;
            this.textBox5.Name = "textBox5";
            this.textBox5.OutputFormat = resources.GetString("textBox5.OutputFormat");
            this.textBox5.Style = "font-family: PMingLiU; text-align: right";
            this.textBox5.Text = "rCrdAmt";
            this.textBox5.Top = 0F;
            this.textBox5.Width = 1.2F;
            // 
            // textBox7
            // 
            this.textBox7.DataField = "=rDebAmt / 10000";
            this.textBox7.Height = 0.241F;
            this.textBox7.Left = 3.596F;
            this.textBox7.Name = "textBox7";
            this.textBox7.OutputFormat = resources.GetString("textBox7.OutputFormat");
            this.textBox7.Style = "font-family: PMingLiU; text-align: right";
            this.textBox7.Text = "rDebAmt";
            this.textBox7.Top = 0F;
            this.textBox7.Width = 1.204F;
            // 
            // textBox8
            // 
            this.textBox8.DataField = "rAmount";
            this.textBox8.Height = 0.241F;
            this.textBox8.Left = 4.8F;
            this.textBox8.Name = "textBox8";
            this.textBox8.OutputFormat = resources.GetString("textBox8.OutputFormat");
            this.textBox8.Style = "font-family: PMingLiU; text-align: right";
            this.textBox8.Text = "rAmount";
            this.textBox8.Top = 0F;
            this.textBox8.Width = 1.200001F;
            // 
            // textBox1
            // 
            this.textBox1.DataField = "rAgentCode";
            this.textBox1.Height = 0.241F;
            this.textBox1.Left = 0F;
            this.textBox1.Name = "textBox1";
            this.textBox1.Style = "font-family: PMingLiU";
            this.textBox1.SummaryGroup = "groupHeader1";
            this.textBox1.Text = "rAgentCode";
            this.textBox1.Top = 0F;
            this.textBox1.Width = 1.2F;
            // 
            // line1
            // 
            this.line1.AnchorBottom = true;
            this.line1.Height = 0.241F;
            this.line1.Left = 0F;
            this.line1.LineColor = System.Drawing.Color.LightGray;
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0F;
            this.line1.Width = 0F;
            this.line1.X1 = 0F;
            this.line1.X2 = 0F;
            this.line1.Y1 = 0F;
            this.line1.Y2 = 0.241F;
            // 
            // line2
            // 
            this.line2.AnchorBottom = true;
            this.line2.Height = 0.241F;
            this.line2.Left = 1.2F;
            this.line2.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0F;
            this.line2.Width = 0F;
            this.line2.X1 = 1.2F;
            this.line2.X2 = 1.2F;
            this.line2.Y1 = 0F;
            this.line2.Y2 = 0.241F;
            // 
            // line3
            // 
            this.line3.AnchorBottom = true;
            this.line3.Height = 0.241F;
            this.line3.Left = 2.4F;
            this.line3.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0F;
            this.line3.Width = 0F;
            this.line3.X1 = 2.4F;
            this.line3.X2 = 2.4F;
            this.line3.Y1 = 0F;
            this.line3.Y2 = 0.241F;
            // 
            // line4
            // 
            this.line4.AnchorBottom = true;
            this.line4.Height = 0.241F;
            this.line4.Left = 3.596F;
            this.line4.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0F;
            this.line4.Width = 0F;
            this.line4.X1 = 3.596F;
            this.line4.X2 = 3.596F;
            this.line4.Y1 = 0F;
            this.line4.Y2 = 0.241F;
            // 
            // line5
            // 
            this.line5.AnchorBottom = true;
            this.line5.Height = 0.241F;
            this.line5.Left = 4.8F;
            this.line5.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line5.LineWeight = 1F;
            this.line5.Name = "line5";
            this.line5.Top = 0F;
            this.line5.Width = 0F;
            this.line5.X1 = 4.8F;
            this.line5.X2 = 4.8F;
            this.line5.Y1 = 0F;
            this.line5.Y2 = 0.241F;
            // 
            // line6
            // 
            this.line6.AnchorBottom = true;
            this.line6.Height = 0.241F;
            this.line6.Left = 6F;
            this.line6.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0F;
            this.line6.Width = 0F;
            this.line6.X1 = 6F;
            this.line6.X2 = 6F;
            this.line6.Y1 = 0F;
            this.line6.Y2 = 0.241F;
            // 
            // line7
            // 
            this.line7.AnchorBottom = true;
            this.line7.Height = 0F;
            this.line7.Left = 0F;
            this.line7.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line7.LineWeight = 1F;
            this.line7.Name = "line7";
            this.line7.Top = 0F;
            this.line7.Width = 6F;
            this.line7.X1 = 0F;
            this.line7.X2 = 6F;
            this.line7.Y1 = 0F;
            this.line7.Y2 = 0F;
            // 
            // line8
            // 
            this.line8.AnchorBottom = true;
            this.line8.Height = 0F;
            this.line8.Left = 0F;
            this.line8.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line8.LineWeight = 1F;
            this.line8.Name = "line8";
            this.line8.Top = 0.241F;
            this.line8.Width = 6F;
            this.line8.X1 = 0F;
            this.line8.X2 = 6F;
            this.line8.Y1 = 0.241F;
            this.line8.Y2 = 0.241F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // groupHeader1
            // 
            this.groupHeader1.Height = 0F;
            this.groupHeader1.Name = "groupHeader1";
            // 
            // groupFooter1
            // 
            this.groupFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.textBox2,
            this.line9,
            this.line10,
            this.line11,
            this.line12});
            this.groupFooter1.Height = 0.2F;
            this.groupFooter1.Name = "groupFooter1";
            // 
            // textBox2
            // 
            this.textBox2.DataField = "rAmount";
            this.textBox2.Height = 0.241F;
            this.textBox2.Left = 4.8F;
            this.textBox2.Name = "textBox2";
            this.textBox2.OutputFormat = resources.GetString("textBox2.OutputFormat");
            this.textBox2.Style = "font-family: PMingLiU; text-align: right";
            this.textBox2.SummaryGroup = "groupHeader1";
            this.textBox2.SummaryRunning = DataDynamics.ActiveReports.SummaryRunning.Group;
            this.textBox2.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox2.Text = "rAmount";
            this.textBox2.Top = 0F;
            this.textBox2.Width = 1.200001F;
            // 
            // line9
            // 
            this.line9.AnchorBottom = true;
            this.line9.Height = 0F;
            this.line9.Left = 0F;
            this.line9.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line9.LineWeight = 1F;
            this.line9.Name = "line9";
            this.line9.Top = 0.241F;
            this.line9.Width = 6F;
            this.line9.X1 = 0F;
            this.line9.X2 = 6F;
            this.line9.Y1 = 0.241F;
            this.line9.Y2 = 0.241F;
            // 
            // line10
            // 
            this.line10.AnchorBottom = true;
            this.line10.Height = 0.2F;
            this.line10.Left = 6F;
            this.line10.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line10.LineWeight = 1F;
            this.line10.Name = "line10";
            this.line10.Top = 0F;
            this.line10.Width = 0F;
            this.line10.X1 = 6F;
            this.line10.X2 = 6F;
            this.line10.Y1 = 0F;
            this.line10.Y2 = 0.2F;
            // 
            // line11
            // 
            this.line11.AnchorBottom = true;
            this.line11.Height = 0.2F;
            this.line11.Left = 4.8F;
            this.line11.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line11.LineWeight = 1F;
            this.line11.Name = "line11";
            this.line11.Top = 0F;
            this.line11.Width = 0F;
            this.line11.X1 = 4.8F;
            this.line11.X2 = 4.8F;
            this.line11.Y1 = 0F;
            this.line11.Y2 = 0.2F;
            // 
            // line12
            // 
            this.line12.AnchorBottom = true;
            this.line12.Height = 0.2F;
            this.line12.Left = 0F;
            this.line12.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line12.LineWeight = 1F;
            this.line12.Name = "line12";
            this.line12.Top = 0F;
            this.line12.Width = 0F;
            this.line12.X1 = 0F;
            this.line12.X2 = 0F;
            this.line12.Y1 = 0F;
            this.line12.Y2 = 0.2F;
            // 
            // AtRptIOU2
            // 
            this.MasterReport = false;
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 6.230917F;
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
            ((System.ComponentModel.ISupportInitialize)(this.label2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbpComp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pLineGrp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label20)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label21)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label12)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label13)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label5)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox9)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox5)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.Label label1;
        private DataDynamics.ActiveReports.Label label2;
        private DataDynamics.ActiveReports.Label label3;
        private DataDynamics.ActiveReports.Label label4;
        private DataDynamics.ActiveReports.TextBox tbpComp;
        private DataDynamics.ActiveReports.TextBox pLineGrp;
        private DataDynamics.ActiveReports.TextBox pDate;
        private DataDynamics.ActiveReports.Label label20;
        private DataDynamics.ActiveReports.Label label21;
        private DataDynamics.ActiveReports.ReportInfo reportInfo1;
        private DataDynamics.ActiveReports.ReportInfo reportInfo2;
        private DataDynamics.ActiveReports.Label label11;
        private DataDynamics.ActiveReports.Label label12;
        private DataDynamics.ActiveReports.Label label13;
        private DataDynamics.ActiveReports.Label label5;
        private DataDynamics.ActiveReports.Label label6;
        private DataDynamics.ActiveReports.TextBox textBox9;
        private DataDynamics.ActiveReports.TextBox textBox5;
        private DataDynamics.ActiveReports.TextBox textBox7;
        private DataDynamics.ActiveReports.TextBox textBox8;
        private DataDynamics.ActiveReports.TextBox textBox1;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.Line line2;
        private DataDynamics.ActiveReports.Line line3;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.Line line5;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.Line line7;
        private DataDynamics.ActiveReports.Line line8;
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.TextBox textBox2;
        private DataDynamics.ActiveReports.Line line9;
        private DataDynamics.ActiveReports.Line line10;
        private DataDynamics.ActiveReports.Line line11;
		private DataDynamics.ActiveReports.Line line12;
        private DataDynamics.ActiveReports.TextBox txtPrintedSite;
        private DataDynamics.ActiveReports.TextBox txtPrtDateTime;
        private DataDynamics.ActiveReports.Label lblPrintedSite;
    }
}
