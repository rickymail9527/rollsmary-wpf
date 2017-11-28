namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptIOU1.
    /// </summary>
    partial class AtRptIOU1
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
            this.label12 = new DataDynamics.ActiveReports.Label();
            this.label6 = new DataDynamics.ActiveReports.Label();
            this.label7 = new DataDynamics.ActiveReports.Label();
            this.label8 = new DataDynamics.ActiveReports.Label();
            this.label9 = new DataDynamics.ActiveReports.Label();
            this.label10 = new DataDynamics.ActiveReports.Label();
            this.label11 = new DataDynamics.ActiveReports.Label();
            this.label5 = new DataDynamics.ActiveReports.Label();
            this.label13 = new DataDynamics.ActiveReports.Label();
            this.label14 = new DataDynamics.ActiveReports.Label();
            this.txtPrintedSite = new DataDynamics.ActiveReports.TextBox();
            this.txtPrtDateTime = new DataDynamics.ActiveReports.TextBox();
            this.lblPrintedSite = new DataDynamics.ActiveReports.Label();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.subReport1 = new DataDynamics.ActiveReports.SubReport();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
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
            ((System.ComponentModel.ISupportInitialize)(this.label12)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label9)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label5)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label13)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label14)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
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
            this.label12,
            this.label6,
            this.label7,
            this.label8,
            this.label9,
            this.label10,
            this.label11,
            this.label5,
            this.label13,
            this.label14,
            this.txtPrintedSite,
            this.txtPrtDateTime,
            this.lblPrintedSite});
            this.pageHeader.Height = 1.636F;
            this.pageHeader.Name = "pageHeader";
            // 
            // label1
            // 
            this.label1.DataField = "=param: pCompGroupName + \"借貸細數表\"";
            this.label1.Height = 0.294F;
            this.label1.HyperLink = null;
            this.label1.Left = 0F;
            this.label1.Name = "label1";
            this.label1.Style = "font-family: PMingLiU; font-size: 16pt; font-weight: bold; text-align: center";
            this.label1.Text = "[@pCompGroupName ] + 借貸細數表";
            this.label1.Top = 0F;
            this.label1.Width = 8.302F;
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
            this.label2.Width = 0.406F;
            // 
            // label3
            // 
            this.label3.Height = 0.2F;
            this.label3.HyperLink = null;
            this.label3.Left = 0F;
            this.label3.Name = "label3";
            this.label3.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.label3.Text = "日期:";
            this.label3.Top = 0.627F;
            this.label3.Width = 0.406F;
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
            this.label4.Width = 0.406F;
            // 
            // tbpComp
            // 
            this.tbpComp.DataField = "=param: pCompanies";
            this.tbpComp.Height = 0.4390002F;
            this.tbpComp.Left = 0.406F;
            this.tbpComp.Name = "tbpComp";
            this.tbpComp.Style = "font-family: PMingLiU";
            this.tbpComp.Text = "@pCompanies";
            this.tbpComp.Top = 0.837F;
            this.tbpComp.Width = 7.584F;
            // 
            // pLineGrp
            // 
            this.pLineGrp.DataField = "=param: pLineGrp";
            this.pLineGrp.Height = 0.2F;
            this.pLineGrp.Left = 0.406F;
            this.pLineGrp.Name = "pLineGrp";
            this.pLineGrp.OutputFormat = "yyyy-MM-dd";
            this.pLineGrp.Style = "font-family: PMingLiU; vertical-align: middle";
            this.pLineGrp.Text = "@pLineGrp";
            this.pLineGrp.Top = 0.427F;
            this.pLineGrp.Width = 1.994F;
            // 
            // pDate
            // 
            this.pDate.DataField = "=param: pDate";
            this.pDate.Height = 0.2F;
            this.pDate.Left = 0.406F;
            this.pDate.MultiLine = false;
            this.pDate.Name = "pDate";
            this.pDate.Style = "font-family: PMingLiU; vertical-align: middle";
            this.pDate.Text = "@pDate";
            this.pDate.Top = 0.627F;
            this.pDate.Width = 1.994F;
            // 
            // label20
            // 
            this.label20.Height = 0.2F;
            this.label20.HyperLink = null;
            this.label20.Left = 5.999F;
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
            this.label21.Left = 5.999F;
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
            this.reportInfo1.Left = 6.742F;
            this.reportInfo1.MultiLine = false;
            this.reportInfo1.Name = "reportInfo1";
            this.reportInfo1.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.reportInfo1.Top = 0.627F;
            this.reportInfo1.Width = 1.248001F;
            // 
            // reportInfo2
            // 
            this.reportInfo2.FormatString = "{RunDateTime:yyyy-MM-dd HH:mm}";
            this.reportInfo2.Height = 0.2F;
            this.reportInfo2.Left = 4.148F;
            this.reportInfo2.MultiLine = false;
            this.reportInfo2.Name = "reportInfo2";
            this.reportInfo2.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.reportInfo2.Top = 0.427F;
            this.reportInfo2.Visible = false;
            this.reportInfo2.Width = 1.248F;
            // 
            // label12
            // 
            this.label12.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label12.Border.LeftColor = System.Drawing.Color.LightGray;
            this.label12.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label12.Border.RightColor = System.Drawing.Color.LightGray;
            this.label12.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label12.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label12.Height = 0.2F;
            this.label12.HyperLink = null;
            this.label12.Left = 6.399999F;
            this.label12.Name = "label12";
            this.label12.Style = "font-family: PMingLiU; font-weight: bold; vertical-align: middle";
            this.label12.Text = "歸還額(萬)";
            this.label12.Top = 1.436F;
            this.label12.Width = 0.8F;
            // 
            // label6
            // 
            this.label6.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Border.LeftColor = System.Drawing.Color.LightGray;
            this.label6.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Border.RightColor = System.Drawing.Color.LightGray;
            this.label6.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Height = 0.2F;
            this.label6.HyperLink = null;
            this.label6.Left = 0.8000005F;
            this.label6.Name = "label6";
            this.label6.Style = "font-family: PMingLiU; font-weight: bold; vertical-align: middle";
            this.label6.Text = "日期";
            this.label6.Top = 1.436F;
            this.label6.Width = 0.8F;
            // 
            // label7
            // 
            this.label7.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Border.LeftColor = System.Drawing.Color.LightGray;
            this.label7.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Border.RightColor = System.Drawing.Color.LightGray;
            this.label7.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Height = 0.2F;
            this.label7.HyperLink = null;
            this.label7.Left = 1.600001F;
            this.label7.Name = "label7";
            this.label7.Style = "font-family: PMingLiU; font-weight: bold; vertical-align: middle";
            this.label7.Text = "更";
            this.label7.Top = 1.436F;
            this.label7.Width = 0.8F;
            // 
            // label8
            // 
            this.label8.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label8.Border.LeftColor = System.Drawing.Color.LightGray;
            this.label8.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label8.Border.RightColor = System.Drawing.Color.LightGray;
            this.label8.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label8.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label8.Height = 0.2F;
            this.label8.HyperLink = null;
            this.label8.Left = 2.400001F;
            this.label8.Name = "label8";
            this.label8.Style = "font-family: PMingLiU; font-weight: bold; vertical-align: middle";
            this.label8.Text = "單號";
            this.label8.Top = 1.436F;
            this.label8.Width = 0.8F;
            // 
            // label9
            // 
            this.label9.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label9.Border.LeftColor = System.Drawing.Color.LightGray;
            this.label9.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label9.Border.RightColor = System.Drawing.Color.LightGray;
            this.label9.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label9.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label9.Height = 0.2F;
            this.label9.HyperLink = null;
            this.label9.Left = 3.200001F;
            this.label9.Name = "label9";
            this.label9.Style = "font-family: PMingLiU; font-weight: bold; vertical-align: middle";
            this.label9.Text = "公司名稱";
            this.label9.Top = 1.436F;
            this.label9.Width = 0.8F;
            // 
            // label10
            // 
            this.label10.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Border.LeftColor = System.Drawing.Color.LightGray;
            this.label10.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Border.RightColor = System.Drawing.Color.LightGray;
            this.label10.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Height = 0.2F;
            this.label10.HyperLink = null;
            this.label10.Left = 4.799999F;
            this.label10.Name = "label10";
            this.label10.Style = "font-family: PMingLiU; font-weight: bold; vertical-align: middle";
            this.label10.Text = "借貸類";
            this.label10.Top = 1.436F;
            this.label10.Width = 0.8F;
            // 
            // label11
            // 
            this.label11.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label11.Border.LeftColor = System.Drawing.Color.LightGray;
            this.label11.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label11.Border.RightColor = System.Drawing.Color.LightGray;
            this.label11.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label11.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label11.Height = 0.2F;
            this.label11.HyperLink = null;
            this.label11.Left = 5.6F;
            this.label11.Name = "label11";
            this.label11.Style = "font-family: PMingLiU; font-weight: bold; vertical-align: middle";
            this.label11.Text = "借貸額(萬)";
            this.label11.Top = 1.436F;
            this.label11.Width = 0.8F;
            // 
            // label5
            // 
            this.label5.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label5.Border.LeftColor = System.Drawing.Color.LightGray;
            this.label5.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label5.Border.RightColor = System.Drawing.Color.LightGray;
            this.label5.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label5.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label5.Height = 0.2F;
            this.label5.HyperLink = null;
            this.label5.Left = 4.768372E-07F;
            this.label5.Name = "label5";
            this.label5.Style = "font-family: PMingLiU; font-weight: bold; vertical-align: middle";
            this.label5.Text = "代理號碼";
            this.label5.Top = 1.436F;
            this.label5.Width = 0.8F;
            // 
            // label13
            // 
            this.label13.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label13.Border.LeftColor = System.Drawing.Color.LightGray;
            this.label13.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label13.Border.RightColor = System.Drawing.Color.LightGray;
            this.label13.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label13.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label13.Height = 0.2F;
            this.label13.HyperLink = null;
            this.label13.Left = 7.2F;
            this.label13.Name = "label13";
            this.label13.Style = "font-family: PMingLiU; font-weight: bold; vertical-align: middle";
            this.label13.Text = "總額(萬)";
            this.label13.Top = 1.436F;
            this.label13.Width = 0.8F;
            // 
            // label14
            // 
            this.label14.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label14.Border.LeftColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label14.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label14.Border.RightColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.label14.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label14.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label14.Height = 0.2F;
            this.label14.HyperLink = null;
            this.label14.Left = 4F;
            this.label14.Name = "label14";
            this.label14.Style = "font-family: PMingLiU; font-weight: bold; vertical-align: middle";
            this.label14.Text = "借貸人";
            this.label14.Top = 1.436F;
            this.label14.Width = 0.8F;
            // 
            // txtPrintedSite
            // 
            this.txtPrintedSite.DataField = "=param:pPrtSiteCName";
            this.txtPrintedSite.Height = 0.2F;
            this.txtPrintedSite.Left = 6.728F;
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
            this.txtPrtDateTime.Left = 6.728F;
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
            this.lblPrintedSite.Left = 5.999F;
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
            this.textBox1,
            this.subReport1,
            this.line1,
            this.line2,
            this.line4,
            this.line3,
            this.line6});
            this.detail.Height = 0.2F;
            this.detail.KeepTogether = true;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // textBox1
            // 
            this.textBox1.DataField = "rAgentCode";
            this.textBox1.Height = 0.262F;
            this.textBox1.Left = 0F;
            this.textBox1.Name = "textBox1";
            this.textBox1.Style = "font-family: PMingLiU";
            this.textBox1.SummaryGroup = "groupHeader1";
            this.textBox1.Text = "rAgentCode";
            this.textBox1.Top = 0F;
            this.textBox1.Width = 0.8F;
            // 
            // subReport1
            // 
            this.subReport1.CloseBorder = false;
            this.subReport1.Height = 0.262F;
            this.subReport1.Left = 0.8F;
            this.subReport1.Name = "subReport1";
            this.subReport1.Report = null;
            this.subReport1.ReportName = "subReport1";
            this.subReport1.Top = 0F;
            this.subReport1.Width = 7.2F;
            // 
            // line1
            // 
            this.line1.AnchorBottom = true;
            this.line1.Height = 0F;
            this.line1.Left = 0F;
            this.line1.LineColor = System.Drawing.Color.LightGray;
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0F;
            this.line1.Width = 7.2F;
            this.line1.X1 = 0F;
            this.line1.X2 = 7.2F;
            this.line1.Y1 = 0F;
            this.line1.Y2 = 0F;
            // 
            // line2
            // 
            this.line2.AnchorBottom = true;
            this.line2.Height = 0.262F;
            this.line2.Left = 0F;
            this.line2.LineColor = System.Drawing.Color.LightGray;
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0F;
            this.line2.Width = 0F;
            this.line2.X1 = 0F;
            this.line2.X2 = 0F;
            this.line2.Y1 = 0F;
            this.line2.Y2 = 0.262F;
            // 
            // line4
            // 
            this.line4.AnchorBottom = true;
            this.line4.Height = 0.262F;
            this.line4.Left = 0.8F;
            this.line4.LineColor = System.Drawing.Color.LightGray;
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0F;
            this.line4.Width = 0F;
            this.line4.X1 = 0.8F;
            this.line4.X2 = 0.8F;
            this.line4.Y1 = 0F;
            this.line4.Y2 = 0.262F;
            // 
            // line3
            // 
            this.line3.AnchorBottom = true;
            this.line3.Height = 0.262F;
            this.line3.Left = 8F;
            this.line3.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0F;
            this.line3.Width = 0F;
            this.line3.X1 = 8F;
            this.line3.X2 = 8F;
            this.line3.Y1 = 0F;
            this.line3.Y2 = 0.262F;
            // 
            // line6
            // 
            this.line6.AnchorBottom = true;
            this.line6.Height = 0F;
            this.line6.Left = 0F;
            this.line6.LineColor = System.Drawing.Color.LightGray;
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0.262F;
            this.line6.Width = 8F;
            this.line6.X1 = 0F;
            this.line6.X2 = 8F;
            this.line6.Y1 = 0.262F;
            this.line6.Y2 = 0.262F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // AtRptIOU1
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 7.990001F;
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.detail);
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
            ((System.ComponentModel.ISupportInitialize)(this.label12)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label9)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label5)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label13)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label14)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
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
        private DataDynamics.ActiveReports.Label label5;
        private DataDynamics.ActiveReports.Label label6;
        private DataDynamics.ActiveReports.Label label7;
        private DataDynamics.ActiveReports.Label label8;
        private DataDynamics.ActiveReports.Label label9;
        private DataDynamics.ActiveReports.Label label10;
        private DataDynamics.ActiveReports.Label label11;
        private DataDynamics.ActiveReports.Label label12;
        private DataDynamics.ActiveReports.Label label13;
        private DataDynamics.ActiveReports.TextBox textBox1;
        private DataDynamics.ActiveReports.SubReport subReport1;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.Line line2;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.Line line3;
        private DataDynamics.ActiveReports.Line line6;
		private DataDynamics.ActiveReports.Label label14;
        private DataDynamics.ActiveReports.TextBox txtPrintedSite;
        private DataDynamics.ActiveReports.TextBox txtPrtDateTime;
        private DataDynamics.ActiveReports.Label lblPrintedSite;
    }
}
