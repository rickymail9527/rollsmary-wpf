namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSalarySummaryLocalComplex.
    /// </summary>
    partial class AtRptSettleTranInstantV3_DrinkSub {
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
            this.wCompCName = new DataDynamics.ActiveReports.TextBox();
            this.wCurrCode = new DataDynamics.ActiveReports.TextBox();
            this.wC_Drink = new DataDynamics.ActiveReports.TextBox();
            this.wS_Drink = new DataDynamics.ActiveReports.TextBox();
            this.wI_Drink = new DataDynamics.ActiveReports.TextBox();
            this.wCI_Drink = new DataDynamics.ActiveReports.TextBox();
            this.wMI_Drink = new DataDynamics.ActiveReports.TextBox();
            this.wCurTotDrink = new DataDynamics.ActiveReports.TextBox();
            this.line46 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line5 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.line7 = new DataDynamics.ActiveReports.Line();
            this.line8 = new DataDynamics.ActiveReports.Line();
            this.line9 = new DataDynamics.ActiveReports.Line();
            this.line12 = new DataDynamics.ActiveReports.Line();
            this.line14 = new DataDynamics.ActiveReports.Line();
            this.wCageCodeIn = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.groupHeader2 = new DataDynamics.ActiveReports.GroupHeader();
            this.lblTotalDrink = new DataDynamics.ActiveReports.TextBox();
            this.lblMI_Drink = new DataDynamics.ActiveReports.TextBox();
            this.lblCI_Drink = new DataDynamics.ActiveReports.TextBox();
            this.lblI_Drink = new DataDynamics.ActiveReports.TextBox();
            this.lblS_Drink = new DataDynamics.ActiveReports.TextBox();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.lblHD1 = new DataDynamics.ActiveReports.TextBox();
            this.lblCurrCode = new DataDynamics.ActiveReports.TextBox();
            this.lblC_Drink = new DataDynamics.ActiveReports.TextBox();
            this.line10 = new DataDynamics.ActiveReports.Line();
            this.line11 = new DataDynamics.ActiveReports.Line();
            this.line19 = new DataDynamics.ActiveReports.Line();
            this.line20 = new DataDynamics.ActiveReports.Line();
            this.line31 = new DataDynamics.ActiveReports.Line();
            this.line32 = new DataDynamics.ActiveReports.Line();
            this.line33 = new DataDynamics.ActiveReports.Line();
            this.line62 = new DataDynamics.ActiveReports.Line();
            this.line13 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.groupFooter2 = new DataDynamics.ActiveReports.GroupFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.wCompCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurrCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wC_Drink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wS_Drink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wI_Drink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCI_Drink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wMI_Drink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurTotDrink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCageCodeIn)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblTotalDrink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblMI_Drink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCI_Drink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblI_Drink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblS_Drink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblHD1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCurrCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblC_Drink)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Height = 0F;
            this.pageHeader.Name = "pageHeader";
            this.pageHeader.Format += new System.EventHandler(this.pageHeader_Format);
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wCompCName,
            this.wCurrCode,
            this.wC_Drink,
            this.wS_Drink,
            this.wI_Drink,
            this.wCI_Drink,
            this.wMI_Drink,
            this.wCurTotDrink,
            this.line46,
            this.line3,
            this.line4,
            this.line5,
            this.line6,
            this.line7,
            this.line8,
            this.line9,
            this.line12,
            this.line14,
            this.wCageCodeIn});
            this.detail.Height = 0.2315834F;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // wCompCName
            // 
            this.wCompCName.DataField = "wCompCName";
            this.wCompCName.Height = 0.242F;
            this.wCompCName.Left = 0.08F;
            this.wCompCName.Name = "wCompCName";
            this.wCompCName.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wCompCName.Style = "font-size: 9pt; vertical-align: middle; white-space: nowrap; ddo-char-set: 1";
            this.wCompCName.Text = "wCompCName";
            this.wCompCName.Top = 0F;
            this.wCompCName.Width = 1.294F;
            // 
            // wCurrCode
            // 
            this.wCurrCode.DataField = "wCurrCode";
            this.wCurrCode.Height = 0.242F;
            this.wCurrCode.Left = 1.374F;
            this.wCurrCode.Name = "wCurrCode";
            this.wCurrCode.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wCurrCode.Style = "font-size: 9pt; text-align: center; vertical-align: middle; white-space: nowrap; " +
    "ddo-char-set: 1";
            this.wCurrCode.Text = "wCurrCode";
            this.wCurrCode.Top = 0F;
            this.wCurrCode.Width = 0.6300002F;
            // 
            // wC_Drink
            // 
            this.wC_Drink.DataField = "wC_Drink";
            this.wC_Drink.Height = 0.242F;
            this.wC_Drink.Left = 2.005F;
            this.wC_Drink.Name = "wC_Drink";
            this.wC_Drink.OutputFormat = "#,###.####;(#,###.####)";
            this.wC_Drink.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wC_Drink.Style = "font-size: 9pt; text-align: right; vertical-align: middle; white-space: nowrap; d" +
    "do-char-set: 1";
            this.wC_Drink.Text = "wC_Drink";
            this.wC_Drink.Top = 0F;
            this.wC_Drink.Width = 1.031F;
            // 
            // wS_Drink
            // 
            this.wS_Drink.DataField = "wS_Drink";
            this.wS_Drink.Height = 0.242F;
            this.wS_Drink.Left = 3.035F;
            this.wS_Drink.Name = "wS_Drink";
            this.wS_Drink.OutputFormat = "#,###.####;(#,###.####)";
            this.wS_Drink.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wS_Drink.Style = "font-size: 9pt; text-align: right; vertical-align: middle; white-space: nowrap; d" +
    "do-char-set: 1";
            this.wS_Drink.Text = "wS_Drink";
            this.wS_Drink.Top = 0F;
            this.wS_Drink.Width = 1.031F;
            // 
            // wI_Drink
            // 
            this.wI_Drink.DataField = "wI_Drink";
            this.wI_Drink.Height = 0.242F;
            this.wI_Drink.Left = 4.066F;
            this.wI_Drink.Name = "wI_Drink";
            this.wI_Drink.OutputFormat = "#,###.####;(#,###.####)";
            this.wI_Drink.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wI_Drink.Style = "font-size: 9pt; text-align: right; vertical-align: middle; white-space: nowrap; d" +
    "do-char-set: 1";
            this.wI_Drink.Text = "wI_Drink";
            this.wI_Drink.Top = 0F;
            this.wI_Drink.Width = 1.031F;
            // 
            // wCI_Drink
            // 
            this.wCI_Drink.DataField = "wCI_Drink";
            this.wCI_Drink.Height = 0.242F;
            this.wCI_Drink.Left = 5.09F;
            this.wCI_Drink.Name = "wCI_Drink";
            this.wCI_Drink.OutputFormat = "#,###.####;(#,###.####)";
            this.wCI_Drink.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wCI_Drink.Style = "font-size: 9pt; text-align: right; vertical-align: middle; white-space: nowrap; d" +
    "do-char-set: 1";
            this.wCI_Drink.Text = "wCI_Drink";
            this.wCI_Drink.Top = 0F;
            this.wCI_Drink.Width = 1.031F;
            // 
            // wMI_Drink
            // 
            this.wMI_Drink.DataField = "wMI_Drink";
            this.wMI_Drink.Height = 0.242F;
            this.wMI_Drink.Left = 6.114F;
            this.wMI_Drink.Name = "wMI_Drink";
            this.wMI_Drink.OutputFormat = "#,###.####;(#,###.####)";
            this.wMI_Drink.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wMI_Drink.Style = "font-size: 9pt; text-align: right; vertical-align: middle; white-space: nowrap; d" +
    "do-char-set: 1";
            this.wMI_Drink.Text = "wMI_Drink";
            this.wMI_Drink.Top = 0F;
            this.wMI_Drink.Width = 1.031F;
            // 
            // wCurTotDrink
            // 
            this.wCurTotDrink.DataField = "wCurTotDrink";
            this.wCurTotDrink.Height = 0.242F;
            this.wCurTotDrink.Left = 7.138F;
            this.wCurTotDrink.Name = "wCurTotDrink";
            this.wCurTotDrink.OutputFormat = "#,###.####;(#,###.####)";
            this.wCurTotDrink.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wCurTotDrink.Style = "font-size: 9pt; text-align: right; vertical-align: middle; white-space: nowrap; d" +
    "do-char-set: 1";
            this.wCurTotDrink.Text = "wCurTotDrink";
            this.wCurTotDrink.Top = 0F;
            this.wCurTotDrink.Width = 1.031F;
            // 
            // line46
            // 
            this.line46.Height = 0.24F;
            this.line46.Left = 0.08000001F;
            this.line46.LineWeight = 1F;
            this.line46.Name = "line46";
            this.line46.Top = 0F;
            this.line46.Width = 0F;
            this.line46.X1 = 0.08000001F;
            this.line46.X2 = 0.08000001F;
            this.line46.Y1 = 0F;
            this.line46.Y2 = 0.24F;
            // 
            // line3
            // 
            this.line3.Height = 0.24F;
            this.line3.Left = 1.374F;
            this.line3.LineWeight = 1F;
            this.line3.Name = "line3";
            this.line3.Top = 0F;
            this.line3.Width = 0F;
            this.line3.X1 = 1.374F;
            this.line3.X2 = 1.374F;
            this.line3.Y1 = 0F;
            this.line3.Y2 = 0.24F;
            // 
            // line4
            // 
            this.line4.Height = 0.24F;
            this.line4.Left = 2.005F;
            this.line4.LineWeight = 1F;
            this.line4.Name = "line4";
            this.line4.Top = 0F;
            this.line4.Width = 0F;
            this.line4.X1 = 2.005F;
            this.line4.X2 = 2.005F;
            this.line4.Y1 = 0F;
            this.line4.Y2 = 0.24F;
            // 
            // line5
            // 
            this.line5.Height = 0.24F;
            this.line5.Left = 4.066F;
            this.line5.LineWeight = 1F;
            this.line5.Name = "line5";
            this.line5.Top = 0F;
            this.line5.Width = 0F;
            this.line5.X1 = 4.066F;
            this.line5.X2 = 4.066F;
            this.line5.Y1 = 0F;
            this.line5.Y2 = 0.24F;
            // 
            // line6
            // 
            this.line6.Height = 0.24F;
            this.line6.Left = 3.035F;
            this.line6.LineWeight = 1F;
            this.line6.Name = "line6";
            this.line6.Top = 0F;
            this.line6.Width = 0F;
            this.line6.X1 = 3.035F;
            this.line6.X2 = 3.035F;
            this.line6.Y1 = 0F;
            this.line6.Y2 = 0.24F;
            // 
            // line7
            // 
            this.line7.Height = 0.24F;
            this.line7.Left = 5.09F;
            this.line7.LineWeight = 1F;
            this.line7.Name = "line7";
            this.line7.Top = 0F;
            this.line7.Width = 0F;
            this.line7.X1 = 5.09F;
            this.line7.X2 = 5.09F;
            this.line7.Y1 = 0F;
            this.line7.Y2 = 0.24F;
            // 
            // line8
            // 
            this.line8.Height = 0.24F;
            this.line8.Left = 6.114F;
            this.line8.LineWeight = 1F;
            this.line8.Name = "line8";
            this.line8.Top = 0F;
            this.line8.Width = 0F;
            this.line8.X1 = 6.114F;
            this.line8.X2 = 6.114F;
            this.line8.Y1 = 0F;
            this.line8.Y2 = 0.24F;
            // 
            // line9
            // 
            this.line9.Height = 0.24F;
            this.line9.Left = 7.138F;
            this.line9.LineWeight = 1F;
            this.line9.Name = "line9";
            this.line9.Top = 0F;
            this.line9.Width = 0F;
            this.line9.X1 = 7.138F;
            this.line9.X2 = 7.138F;
            this.line9.Y1 = 0F;
            this.line9.Y2 = 0.24F;
            // 
            // line12
            // 
            this.line12.Height = 0.24F;
            this.line12.Left = 8.162F;
            this.line12.LineWeight = 1F;
            this.line12.Name = "line12";
            this.line12.Top = 0F;
            this.line12.Width = 0F;
            this.line12.X1 = 8.162F;
            this.line12.X2 = 8.162F;
            this.line12.Y1 = 0F;
            this.line12.Y2 = 0.24F;
            // 
            // line14
            // 
            this.line14.Height = 0F;
            this.line14.Left = 0.08F;
            this.line14.LineWeight = 1F;
            this.line14.Name = "line14";
            this.line14.Top = 0.24F;
            this.line14.Width = 8.082F;
            this.line14.X1 = 8.162F;
            this.line14.X2 = 0.08F;
            this.line14.Y1 = 0.24F;
            this.line14.Y2 = 0.24F;
            // 
            // wCageCodeIn
            // 
            this.wCageCodeIn.DataField = "wCageCodeIn";
            this.wCageCodeIn.Height = 0.242F;
            this.wCageCodeIn.Left = 7.01F;
            this.wCageCodeIn.Name = "wCageCodeIn";
            this.wCageCodeIn.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 2, 0, 0);
            this.wCageCodeIn.Style = "font-size: 9pt; text-align: center; vertical-align: middle; white-space: nowrap; " +
    "ddo-char-set: 1";
            this.wCageCodeIn.Text = "wCageCodeIn";
            this.wCageCodeIn.Top = 0.437F;
            this.wCageCodeIn.Visible = false;
            this.wCageCodeIn.Width = 0.6300002F;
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
            this.groupFooter1.Height = 0F;
            this.groupFooter1.Name = "groupFooter1";
            // 
            // groupHeader2
            // 
            this.groupHeader2.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.lblTotalDrink,
            this.lblMI_Drink,
            this.lblCI_Drink,
            this.lblI_Drink,
            this.lblS_Drink,
            this.line1,
            this.lblHD1,
            this.lblCurrCode,
            this.lblC_Drink,
            this.line10,
            this.line11,
            this.line19,
            this.line20,
            this.line31,
            this.line32,
            this.line33,
            this.line62,
            this.line13,
            this.line2});
            this.groupHeader2.Height = 0.3020833F;
            this.groupHeader2.Name = "groupHeader2";
            this.groupHeader2.Format += new System.EventHandler(this.groupHeader2_Format);
            // 
            // lblTotalDrink
            // 
            this.lblTotalDrink.Height = 0.301F;
            this.lblTotalDrink.Left = 7.138F;
            this.lblTotalDrink.Name = "lblTotalDrink";
            this.lblTotalDrink.Style = "font-size: 12pt; text-align: center; vertical-align: middle";
            this.lblTotalDrink.Text = "積分合計";
            this.lblTotalDrink.Top = 0F;
            this.lblTotalDrink.Width = 1.024F;
            // 
            // lblMI_Drink
            // 
            this.lblMI_Drink.Height = 0.301F;
            this.lblMI_Drink.Left = 6.114F;
            this.lblMI_Drink.Name = "lblMI_Drink";
            this.lblMI_Drink.Style = "font-size: 12pt; text-align: center; vertical-align: middle";
            this.lblMI_Drink.Text = "(月息)積分";
            this.lblMI_Drink.Top = 0F;
            this.lblMI_Drink.Width = 1.024F;
            // 
            // lblCI_Drink
            // 
            this.lblCI_Drink.Height = 0.301F;
            this.lblCI_Drink.Left = 5.09F;
            this.lblCI_Drink.Name = "lblCI_Drink";
            this.lblCI_Drink.Style = "font-size: 12pt; text-align: center; vertical-align: middle";
            this.lblCI_Drink.Text = "(公司U)積分";
            this.lblCI_Drink.Top = 0F;
            this.lblCI_Drink.Width = 1.024F;
            // 
            // lblI_Drink
            // 
            this.lblI_Drink.Height = 0.301F;
            this.lblI_Drink.Left = 4.066F;
            this.lblI_Drink.Name = "lblI_Drink";
            this.lblI_Drink.Style = "font-size: 12pt; text-align: center; vertical-align: middle";
            this.lblI_Drink.Text = "(IOU)積分";
            this.lblI_Drink.Top = 0F;
            this.lblI_Drink.Width = 1.023999F;
            // 
            // lblS_Drink
            // 
            this.lblS_Drink.Height = 0.301F;
            this.lblS_Drink.Left = 3.035F;
            this.lblS_Drink.Name = "lblS_Drink";
            this.lblS_Drink.Style = "font-size: 12pt; text-align: center; vertical-align: middle";
            this.lblS_Drink.Text = "(股本)積分";
            this.lblS_Drink.Top = 0F;
            this.lblS_Drink.Width = 1.024F;
            // 
            // line1
            // 
            this.line1.Height = 0.301F;
            this.line1.Left = 7.138F;
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0F;
            this.line1.Width = 0F;
            this.line1.X1 = 7.138F;
            this.line1.X2 = 7.138F;
            this.line1.Y1 = 0F;
            this.line1.Y2 = 0.301F;
            // 
            // lblHD1
            // 
            this.lblHD1.Height = 0.301F;
            this.lblHD1.Left = 0.08F;
            this.lblHD1.Name = "lblHD1";
            this.lblHD1.Style = "font-size: 12pt; text-align: right";
            this.lblHD1.Text = null;
            this.lblHD1.Top = 0F;
            this.lblHD1.Width = 1.284F;
            // 
            // lblCurrCode
            // 
            this.lblCurrCode.Height = 0.301F;
            this.lblCurrCode.Left = 1.374F;
            this.lblCurrCode.Name = "lblCurrCode";
            this.lblCurrCode.Style = "font-size: 12pt; text-align: center; vertical-align: middle";
            this.lblCurrCode.Text = "貨幣";
            this.lblCurrCode.Top = 0F;
            this.lblCurrCode.Width = 0.6299999F;
            // 
            // lblC_Drink
            // 
            this.lblC_Drink.Height = 0.3010001F;
            this.lblC_Drink.Left = 2.005F;
            this.lblC_Drink.Name = "lblC_Drink";
            this.lblC_Drink.Style = "font-size: 12pt; text-align: center; vertical-align: middle";
            this.lblC_Drink.Text = "(現金)積分";
            this.lblC_Drink.Top = 0F;
            this.lblC_Drink.Width = 1.024F;
            // 
            // line10
            // 
            this.line10.Height = 0.301F;
            this.line10.Left = 0.08000001F;
            this.line10.LineWeight = 1F;
            this.line10.Name = "line10";
            this.line10.Top = 0F;
            this.line10.Width = 0F;
            this.line10.X1 = 0.08000001F;
            this.line10.X2 = 0.08000001F;
            this.line10.Y1 = 0F;
            this.line10.Y2 = 0.301F;
            // 
            // line11
            // 
            this.line11.Height = 0.301F;
            this.line11.Left = 1.374F;
            this.line11.LineWeight = 1F;
            this.line11.Name = "line11";
            this.line11.Top = 0F;
            this.line11.Width = 0F;
            this.line11.X1 = 1.374F;
            this.line11.X2 = 1.374F;
            this.line11.Y1 = 0F;
            this.line11.Y2 = 0.301F;
            // 
            // line19
            // 
            this.line19.Height = 0.301F;
            this.line19.Left = 2.004F;
            this.line19.LineWeight = 1F;
            this.line19.Name = "line19";
            this.line19.Top = 0F;
            this.line19.Width = 0F;
            this.line19.X1 = 2.004F;
            this.line19.X2 = 2.004F;
            this.line19.Y1 = 0F;
            this.line19.Y2 = 0.301F;
            // 
            // line20
            // 
            this.line20.Height = 0.301F;
            this.line20.Left = 3.035F;
            this.line20.LineWeight = 1F;
            this.line20.Name = "line20";
            this.line20.Top = 0F;
            this.line20.Width = 0F;
            this.line20.X1 = 3.035F;
            this.line20.X2 = 3.035F;
            this.line20.Y1 = 0F;
            this.line20.Y2 = 0.301F;
            // 
            // line31
            // 
            this.line31.Height = 0.3009999F;
            this.line31.Left = 4.066F;
            this.line31.LineWeight = 1F;
            this.line31.Name = "line31";
            this.line31.Top = 0F;
            this.line31.Width = 0F;
            this.line31.X1 = 4.066F;
            this.line31.X2 = 4.066F;
            this.line31.Y1 = 0F;
            this.line31.Y2 = 0.3009999F;
            // 
            // line32
            // 
            this.line32.Height = 0.3009999F;
            this.line32.Left = 5.09F;
            this.line32.LineWeight = 1F;
            this.line32.Name = "line32";
            this.line32.Top = 0F;
            this.line32.Width = 0F;
            this.line32.X1 = 5.09F;
            this.line32.X2 = 5.09F;
            this.line32.Y1 = 0F;
            this.line32.Y2 = 0.3009999F;
            // 
            // line33
            // 
            this.line33.Height = 0.3009999F;
            this.line33.Left = 6.114F;
            this.line33.LineWeight = 1F;
            this.line33.Name = "line33";
            this.line33.Top = 0F;
            this.line33.Width = 0F;
            this.line33.X1 = 6.114F;
            this.line33.X2 = 6.114F;
            this.line33.Y1 = 0F;
            this.line33.Y2 = 0.3009999F;
            // 
            // line62
            // 
            this.line62.Height = 0.301F;
            this.line62.Left = 8.162F;
            this.line62.LineWeight = 1F;
            this.line62.Name = "line62";
            this.line62.Top = 0F;
            this.line62.Width = 0F;
            this.line62.X1 = 8.162F;
            this.line62.X2 = 8.162F;
            this.line62.Y1 = 0F;
            this.line62.Y2 = 0.301F;
            // 
            // line13
            // 
            this.line13.Height = 0F;
            this.line13.Left = 0.07999992F;
            this.line13.LineWeight = 1F;
            this.line13.Name = "line13";
            this.line13.Top = 0F;
            this.line13.Width = 8.082F;
            this.line13.X1 = 8.162F;
            this.line13.X2 = 0.07999992F;
            this.line13.Y1 = 0F;
            this.line13.Y2 = 0F;
            // 
            // line2
            // 
            this.line2.Height = 0F;
            this.line2.Left = 0.07999992F;
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0.301F;
            this.line2.Width = 8.082001F;
            this.line2.X1 = 8.162001F;
            this.line2.X2 = 0.07999992F;
            this.line2.Y1 = 0.301F;
            this.line2.Y2 = 0.301F;
            // 
            // groupFooter2
            // 
            this.groupFooter2.Height = 0F;
            this.groupFooter2.Name = "groupFooter2";
            // 
            // reportHeader1
            // 
            this.reportHeader1.Height = 0F;
            this.reportHeader1.Name = "reportHeader1";
            this.reportHeader1.Format += new System.EventHandler(this.reportHeader1_Format);
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
            // 
            // AtRptSettleTranInstantV3_DrinkSub
            // 
            this.Culture = new System.Globalization.CultureInfo("zh-HK");
            this.PageSettings.Orientation = DataDynamics.ActiveReports.Document.PageOrientation.Landscape;
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 14.318F;
            this.Sections.Add(this.reportHeader1);
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.groupHeader1);
            this.Sections.Add(this.groupHeader2);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.groupFooter2);
            this.Sections.Add(this.groupFooter1);
            this.Sections.Add(this.pageFooter);
            this.Sections.Add(this.reportFooter1);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black; ddo-char-set: 186", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.wCompCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurrCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wC_Drink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wS_Drink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wI_Drink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCI_Drink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wMI_Drink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCurTotDrink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCageCodeIn)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblTotalDrink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblMI_Drink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCI_Drink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblI_Drink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblS_Drink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblHD1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblCurrCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblC_Drink)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion
        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.GroupHeader groupHeader2;
        private DataDynamics.ActiveReports.GroupFooter groupFooter2;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox lblMI_Drink;
        private DataDynamics.ActiveReports.TextBox lblCI_Drink;
        private DataDynamics.ActiveReports.TextBox lblI_Drink;
        private DataDynamics.ActiveReports.TextBox lblS_Drink;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.TextBox lblHD1;
        private DataDynamics.ActiveReports.TextBox lblCurrCode;
        private DataDynamics.ActiveReports.TextBox lblC_Drink;
        private DataDynamics.ActiveReports.Line line10;
        private DataDynamics.ActiveReports.Line line11;
        private DataDynamics.ActiveReports.Line line19;
        private DataDynamics.ActiveReports.Line line20;
        private DataDynamics.ActiveReports.Line line31;
        private DataDynamics.ActiveReports.Line line32;
        private DataDynamics.ActiveReports.Line line33;
        private DataDynamics.ActiveReports.Line line62;
        private DataDynamics.ActiveReports.TextBox wCompCName;
        private DataDynamics.ActiveReports.TextBox lblTotalDrink;
        private DataDynamics.ActiveReports.Line line13;
        private DataDynamics.ActiveReports.Line line2;
        private DataDynamics.ActiveReports.TextBox wCurrCode;
        private DataDynamics.ActiveReports.TextBox wC_Drink;
        private DataDynamics.ActiveReports.TextBox wS_Drink;
        private DataDynamics.ActiveReports.TextBox wI_Drink;
        private DataDynamics.ActiveReports.TextBox wCI_Drink;
        private DataDynamics.ActiveReports.TextBox wMI_Drink;
        private DataDynamics.ActiveReports.TextBox wCurTotDrink;
        private DataDynamics.ActiveReports.Line line46;
        private DataDynamics.ActiveReports.Line line3;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.Line line5;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.Line line7;
        private DataDynamics.ActiveReports.Line line8;
        private DataDynamics.ActiveReports.Line line9;
        private DataDynamics.ActiveReports.Line line12;
        private DataDynamics.ActiveReports.Line line14;
        private DataDynamics.ActiveReports.TextBox wCageCodeIn;
    }
}
