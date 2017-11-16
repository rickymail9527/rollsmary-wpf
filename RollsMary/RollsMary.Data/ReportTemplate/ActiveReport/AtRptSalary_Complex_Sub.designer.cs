namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptChipTran2_Sub.
    /// </summary>
    partial class AtRptSalary_Complex_Sub {
        private DataDynamics.ActiveReports.PageHeader pageHeader;
        private DataDynamics.ActiveReports.Detail detail;
        private DataDynamics.ActiveReports.PageFooter pageFooter;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        protected override void Dispose(bool disposing) {
            if (disposing) {
            }
            base.Dispose(disposing);
        }

        #region ActiveReport Designer generated code
        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent() {
            this.pageHeader = new DataDynamics.ActiveReports.PageHeader();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.txtTypeDesc = new DataDynamics.ActiveReports.TextBox();
            this.textBox10 = new DataDynamics.ActiveReports.TextBox();
            this.txtRate = new DataDynamics.ActiveReports.TextBox();
            this.txtFrCurrCName = new DataDynamics.ActiveReports.TextBox();
            this.txtToCurrCName = new DataDynamics.ActiveReports.TextBox();
            this.txtLocationNameLst = new DataDynamics.ActiveReports.TextBox();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.line13 = new DataDynamics.ActiveReports.Line();
            this.line14 = new DataDynamics.ActiveReports.Line();
            this.line15 = new DataDynamics.ActiveReports.Line();
            this.line16 = new DataDynamics.ActiveReports.Line();
            this.line17 = new DataDynamics.ActiveReports.Line();
            this.line19 = new DataDynamics.ActiveReports.Line();
            this.line8 = new DataDynamics.ActiveReports.Line();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.lblRate = new DataDynamics.ActiveReports.Label();
            this.label4 = new DataDynamics.ActiveReports.Label();
            this.label3 = new DataDynamics.ActiveReports.Label();
            this.textBox12 = new DataDynamics.ActiveReports.TextBox();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.line7 = new DataDynamics.ActiveReports.Line();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line5 = new DataDynamics.ActiveReports.Line();
            this.line10 = new DataDynamics.ActiveReports.Line();
            this.line11 = new DataDynamics.ActiveReports.Line();
            this.line18 = new DataDynamics.ActiveReports.Line();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            this.line23 = new DataDynamics.ActiveReports.Line();
            this.line32 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            ((System.ComponentModel.ISupportInitialize)(this.txtTypeDesc)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtRate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtFrCurrCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtToCurrCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLocationNameLst)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblRate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox12)).BeginInit();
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
            this.txtTypeDesc,
            this.textBox10,
            this.txtRate,
            this.txtFrCurrCName,
            this.txtToCurrCName,
            this.txtLocationNameLst,
            this.line2,
            this.line13,
            this.line14,
            this.line15,
            this.line16,
            this.line17,
            this.line19,
            this.line8});
            this.detail.Height = 0.215F;
            this.detail.KeepTogether = true;
            this.detail.Name = "detail";
            // 
            // txtTypeDesc
            // 
            this.txtTypeDesc.DataField = "wTypeDesc";
            this.txtTypeDesc.Height = 0.2F;
            this.txtTypeDesc.Left = 0F;
            this.txtTypeDesc.Name = "txtTypeDesc";
            this.txtTypeDesc.Style = "font-family: PMingLiU";
            this.txtTypeDesc.Text = "wTypeDesc";
            this.txtTypeDesc.Top = 0F;
            this.txtTypeDesc.Width = 0.8000002F;
            // 
            // textBox10
            // 
            this.textBox10.DataField = "wType";
            this.textBox10.Height = 0.2F;
            this.textBox10.Left = 5.145F;
            this.textBox10.Name = "textBox10";
            this.textBox10.Style = "font-family: PMingLiU";
            this.textBox10.Text = "wType";
            this.textBox10.Top = 0F;
            this.textBox10.Visible = false;
            this.textBox10.Width = 0.9999998F;
            // 
            // txtRate
            // 
            this.txtRate.DataField = "wRate";
            this.txtRate.Height = 0.2F;
            this.txtRate.Left = 3.2F;
            this.txtRate.Name = "txtRate";
            this.txtRate.OutputFormat = "#,##0.0#####";
            this.txtRate.Style = "font-family: PMingLiU; text-align: right";
            this.txtRate.Text = "wRate";
            this.txtRate.Top = 0F;
            this.txtRate.Width = 0.8000002F;
            // 
            // txtFrCurrCName
            // 
            this.txtFrCurrCName.DataField = "wFrCurrCName";
            this.txtFrCurrCName.Height = 0.2F;
            this.txtFrCurrCName.Left = 2.035F;
            this.txtFrCurrCName.Name = "txtFrCurrCName";
            this.txtFrCurrCName.Style = "font-family: PMingLiU";
            this.txtFrCurrCName.Text = "wFrCurrCName";
            this.txtFrCurrCName.Top = 0F;
            this.txtFrCurrCName.Width = 0.56F;
            // 
            // txtToCurrCName
            // 
            this.txtToCurrCName.DataField = "wToCurrCName";
            this.txtToCurrCName.Height = 0.2F;
            this.txtToCurrCName.Left = 2.595F;
            this.txtToCurrCName.Name = "txtToCurrCName";
            this.txtToCurrCName.Style = "font-family: PMingLiU";
            this.txtToCurrCName.Text = "wToCurrCName";
            this.txtToCurrCName.Top = 0F;
            this.txtToCurrCName.Width = 0.6050001F;
            // 
            // txtLocationNameLst
            // 
            this.txtLocationNameLst.DataField = "wLocationNameLst";
            this.txtLocationNameLst.Height = 0.2F;
            this.txtLocationNameLst.Left = 0.8F;
            this.txtLocationNameLst.Name = "txtLocationNameLst";
            this.txtLocationNameLst.Style = "font-family: PMingLiU";
            this.txtLocationNameLst.Text = "wLocationNameLst";
            this.txtLocationNameLst.Top = 0F;
            this.txtLocationNameLst.Width = 1.235F;
            // 
            // line2
            // 
            this.line2.AnchorBottom = true;
            this.line2.Height = 0F;
            this.line2.Left = 0F;
            this.line2.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0.2F;
            this.line2.Width = 4F;
            this.line2.X1 = 0F;
            this.line2.X2 = 4F;
            this.line2.Y1 = 0.2F;
            this.line2.Y2 = 0.2F;
            // 
            // line13
            // 
            this.line13.AnchorBottom = true;
            this.line13.Height = 0.2F;
            this.line13.Left = 4F;
            this.line13.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line13.LineWeight = 1F;
            this.line13.Name = "line13";
            this.line13.Top = 0F;
            this.line13.Width = 0F;
            this.line13.X1 = 4F;
            this.line13.X2 = 4F;
            this.line13.Y1 = 0F;
            this.line13.Y2 = 0.2F;
            // 
            // line14
            // 
            this.line14.AnchorBottom = true;
            this.line14.Height = 0.2F;
            this.line14.Left = 3.2F;
            this.line14.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line14.LineWeight = 1F;
            this.line14.Name = "line14";
            this.line14.Top = 0F;
            this.line14.Width = 0F;
            this.line14.X1 = 3.2F;
            this.line14.X2 = 3.2F;
            this.line14.Y1 = 0F;
            this.line14.Y2 = 0.2F;
            // 
            // line15
            // 
            this.line15.AnchorBottom = true;
            this.line15.Height = 0.2F;
            this.line15.Left = 2.595F;
            this.line15.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line15.LineWeight = 1F;
            this.line15.Name = "line15";
            this.line15.Top = 0F;
            this.line15.Width = 0F;
            this.line15.X1 = 2.595F;
            this.line15.X2 = 2.595F;
            this.line15.Y1 = 0F;
            this.line15.Y2 = 0.2F;
            // 
            // line16
            // 
            this.line16.AnchorBottom = true;
            this.line16.Height = 0.215F;
            this.line16.Left = 0.8F;
            this.line16.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line16.LineWeight = 1F;
            this.line16.Name = "line16";
            this.line16.Top = 0F;
            this.line16.Width = 0F;
            this.line16.X1 = 0.8F;
            this.line16.X2 = 0.8F;
            this.line16.Y1 = 0F;
            this.line16.Y2 = 0.215F;
            // 
            // line17
            // 
            this.line17.AnchorBottom = true;
            this.line17.Height = 0.2F;
            this.line17.Left = 0F;
            this.line17.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line17.LineWeight = 1F;
            this.line17.Name = "line17";
            this.line17.Top = 0F;
            this.line17.Width = 0F;
            this.line17.X1 = 0F;
            this.line17.X2 = 0F;
            this.line17.Y1 = 0F;
            this.line17.Y2 = 0.2F;
            // 
            // line19
            // 
            this.line19.AnchorBottom = true;
            this.line19.Height = 0.2F;
            this.line19.Left = 2.595F;
            this.line19.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line19.LineWeight = 1F;
            this.line19.Name = "line19";
            this.line19.Top = 0F;
            this.line19.Width = 0F;
            this.line19.X1 = 2.595F;
            this.line19.X2 = 2.595F;
            this.line19.Y1 = 0F;
            this.line19.Y2 = 0.2F;
            // 
            // line8
            // 
            this.line8.AnchorBottom = true;
            this.line8.Height = 0.2F;
            this.line8.Left = 2.035F;
            this.line8.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line8.LineWeight = 1F;
            this.line8.Name = "line8";
            this.line8.Top = 0.015F;
            this.line8.Width = 0F;
            this.line8.X1 = 2.035F;
            this.line8.X2 = 2.035F;
            this.line8.Y1 = 0.015F;
            this.line8.Y2 = 0.215F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            this.pageFooter.Visible = false;
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.lblRate,
            this.label4,
            this.label3,
            this.textBox12,
            this.line6,
            this.line7,
            this.line1,
            this.line4,
            this.line5,
            this.line10,
            this.line11,
            this.line18,
            this.line3});
            this.reportHeader1.Height = 0.4089445F;
            this.reportHeader1.Name = "reportHeader1";
            // 
            // lblRate
            // 
            this.lblRate.Height = 0.2F;
            this.lblRate.HyperLink = null;
            this.lblRate.Left = 3.2F;
            this.lblRate.Name = "lblRate";
            this.lblRate.Style = "font-family: Microsoft Sans Serif; font-size: 8.25pt; font-weight: bold; text-ali" +
    "gn: center; ddo-char-set: 0";
            this.lblRate.Text = "匯率";
            this.lblRate.Top = 0.187F;
            this.lblRate.Width = 0.8F;
            // 
            // label4
            // 
            this.label4.Height = 0.2F;
            this.label4.HyperLink = null;
            this.label4.Left = 2.595F;
            this.label4.Name = "label4";
            this.label4.Style = "font-family: Microsoft Sans Serif; font-size: 8.25pt; font-weight: bold; text-ali" +
    "gn: center; ddo-char-set: 0";
            this.label4.Text = "貨幣(到)";
            this.label4.Top = 0.187F;
            this.label4.Width = 0.6050001F;
            // 
            // label3
            // 
            this.label3.Height = 0.2F;
            this.label3.HyperLink = null;
            this.label3.Left = 2.035F;
            this.label3.Name = "label3";
            this.label3.Style = "font-family: Microsoft Sans Serif; font-size: 8.25pt; font-weight: bold; text-ali" +
    "gn: center; ddo-char-set: 0";
            this.label3.Text = "貨幣(由)";
            this.label3.Top = 0.187F;
            this.label3.Width = 0.56F;
            // 
            // textBox12
            // 
            this.textBox12.Height = 0.2F;
            this.textBox12.Left = 0.8000002F;
            this.textBox12.Name = "textBox12";
            this.textBox12.OutputFormat = "";
            this.textBox12.Style = "font-family: PMingLiU; font-size: 8.25pt; font-weight: bold; text-align: center; " +
    "ddo-char-set: 0";
            this.textBox12.Text = "地區";
            this.textBox12.Top = 0.187F;
            this.textBox12.Width = 1.235F;
            // 
            // line6
            // 
            this.line6.AnchorBottom = true;
            this.line6.Height = 0.283F;
            this.line6.Left = 2.595F;
            this.line6.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0.104F;
            this.line6.Width = 0F;
            this.line6.X1 = 2.595F;
            this.line6.X2 = 2.595F;
            this.line6.Y1 = 0.104F;
            this.line6.Y2 = 0.387F;
            // 
            // line7
            // 
            this.line7.AnchorBottom = true;
            this.line7.Height = 0.2F;
            this.line7.Left = 3.2F;
            this.line7.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line7.LineWeight = 1F;
            this.line7.Name = "line7";
            this.line7.Top = 0.187F;
            this.line7.Width = 0F;
            this.line7.X1 = 3.2F;
            this.line7.X2 = 3.2F;
            this.line7.Y1 = 0.187F;
            this.line7.Y2 = 0.387F;
            // 
            // line1
            // 
            this.line1.AnchorBottom = true;
            this.line1.Height = 0F;
            this.line1.Left = 0F;
            this.line1.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0.402F;
            this.line1.Width = 4F;
            this.line1.X1 = 0F;
            this.line1.X2 = 4F;
            this.line1.Y1 = 0.402F;
            this.line1.Y2 = 0.402F;
            // 
            // line4
            // 
            this.line4.AnchorBottom = true;
            this.line4.Height = 0.283F;
            this.line4.Left = 4F;
            this.line4.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0.104F;
            this.line4.Width = 0F;
            this.line4.X1 = 4F;
            this.line4.X2 = 4F;
            this.line4.Y1 = 0.104F;
            this.line4.Y2 = 0.387F;
            // 
            // line5
            // 
            this.line5.AnchorBottom = true;
            this.line5.Height = 0.283F;
            this.line5.Left = 3.2F;
            this.line5.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line5.LineWeight = 1F;
            this.line5.Name = "line5";
            this.line5.Top = 0.104F;
            this.line5.Width = 0F;
            this.line5.X1 = 3.2F;
            this.line5.X2 = 3.2F;
            this.line5.Y1 = 0.104F;
            this.line5.Y2 = 0.387F;
            // 
            // line10
            // 
            this.line10.AnchorBottom = true;
            this.line10.Height = 0.283F;
            this.line10.Left = 2.035F;
            this.line10.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line10.LineWeight = 1F;
            this.line10.Name = "line10";
            this.line10.Top = 0.104F;
            this.line10.Width = 0F;
            this.line10.X1 = 2.035F;
            this.line10.X2 = 2.035F;
            this.line10.Y1 = 0.104F;
            this.line10.Y2 = 0.387F;
            // 
            // line11
            // 
            this.line11.AnchorBottom = true;
            this.line11.Height = 0.2F;
            this.line11.Left = 0.8F;
            this.line11.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line11.LineWeight = 1F;
            this.line11.Name = "line11";
            this.line11.Top = 0.187F;
            this.line11.Width = 0F;
            this.line11.X1 = 0.8F;
            this.line11.X2 = 0.8F;
            this.line11.Y1 = 0.187F;
            this.line11.Y2 = 0.387F;
            // 
            // line18
            // 
            this.line18.AnchorBottom = true;
            this.line18.Height = 0.283F;
            this.line18.Left = 0.8F;
            this.line18.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line18.LineWeight = 1F;
            this.line18.Name = "line18";
            this.line18.Top = 0.104F;
            this.line18.Width = 0F;
            this.line18.X1 = 0.8F;
            this.line18.X2 = 0.8F;
            this.line18.Y1 = 0.104F;
            this.line18.Y2 = 0.387F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.line23,
            this.line32});
            this.reportFooter1.Height = 0F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Visible = false;
            // 
            // line23
            // 
            this.line23.AnchorBottom = true;
            this.line23.Height = 0.2F;
            this.line23.Left = 0F;
            this.line23.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line23.LineWeight = 1F;
            this.line23.Name = "line23";
            this.line23.Top = 0F;
            this.line23.Width = 0F;
            this.line23.X1 = 0F;
            this.line23.X2 = 0F;
            this.line23.Y1 = 0F;
            this.line23.Y2 = 0.2F;
            // 
            // line32
            // 
            this.line32.AnchorBottom = true;
            this.line32.Height = 0.2F;
            this.line32.Left = 9F;
            this.line32.LineColor = System.Drawing.Color.FromArgb(((int)(((byte)(211)))), ((int)(((byte)(211)))), ((int)(((byte)(211)))));
            this.line32.LineWeight = 1F;
            this.line32.Name = "line32";
            this.line32.Top = 0F;
            this.line32.Width = 0F;
            this.line32.X1 = 9F;
            this.line32.X2 = 9F;
            this.line32.Y1 = 0F;
            this.line32.Y2 = 0.2F;
            // 
            // line3
            // 
            this.line3.Height = 0F;
            this.line3.Left = 0.8F;
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0.104F;
            this.line3.Width = 3.2F;
            this.line3.X1 = 0.8F;
            this.line3.X2 = 4F;
            this.line3.Y1 = 0.104F;
            this.line3.Y2 = 0.104F;
            // 
            // AtRptSalary_Complex_Sub
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 4.010001F;
            this.Sections.Add(this.reportHeader1);
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.pageFooter);
            this.Sections.Add(this.reportFooter1);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.txtTypeDesc)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtRate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtFrCurrCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtToCurrCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtLocationNameLst)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblRate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox12)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.Label label3;
        private DataDynamics.ActiveReports.Label label4;
        private DataDynamics.ActiveReports.Label lblRate;
        private DataDynamics.ActiveReports.TextBox txtTypeDesc;
        private DataDynamics.ActiveReports.TextBox textBox10;
        private DataDynamics.ActiveReports.TextBox txtRate;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.Line line7;
        private DataDynamics.ActiveReports.Line line23;
        private DataDynamics.ActiveReports.Line line32;
        private DataDynamics.ActiveReports.TextBox textBox12;
        private DataDynamics.ActiveReports.TextBox txtFrCurrCName;
        private DataDynamics.ActiveReports.TextBox txtToCurrCName;
        private DataDynamics.ActiveReports.TextBox txtLocationNameLst;
        private DataDynamics.ActiveReports.Line line2;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.Line line13;
        private DataDynamics.ActiveReports.Line line14;
        private DataDynamics.ActiveReports.Line line15;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.Line line5;
        private DataDynamics.ActiveReports.Line line10;
        private DataDynamics.ActiveReports.Line line11;
        private DataDynamics.ActiveReports.Line line16;
        private DataDynamics.ActiveReports.Line line17;
        private DataDynamics.ActiveReports.Line line18;
        private DataDynamics.ActiveReports.Line line19;
        private DataDynamics.ActiveReports.Line line8;
        private DataDynamics.ActiveReports.Line line3;
    }
}
