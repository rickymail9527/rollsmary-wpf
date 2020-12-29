namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptCounterBalSettleV2.
    /// </summary>
    partial class AtRptCounterBalSettleV2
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
            this.rAgentCode = new DataDynamics.ActiveReports.TextBox();
            this.textBox49 = new DataDynamics.ActiveReports.TextBox();
            this.rWinLoss = new DataDynamics.ActiveReports.TextBox();
            this.textBox50 = new DataDynamics.ActiveReports.TextBox();
            this.textBox51 = new DataDynamics.ActiveReports.TextBox();
            this.textBox52 = new DataDynamics.ActiveReports.TextBox();
            this.textBox53 = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.textBox37 = new DataDynamics.ActiveReports.TextBox();
            this.textBox38 = new DataDynamics.ActiveReports.TextBox();
            this.textBox39 = new DataDynamics.ActiveReports.TextBox();
            this.textBox40 = new DataDynamics.ActiveReports.TextBox();
            this.textBox41 = new DataDynamics.ActiveReports.TextBox();
            this.textBox47 = new DataDynamics.ActiveReports.TextBox();
            this.textBox48 = new DataDynamics.ActiveReports.TextBox();
            this.subReport1 = new DataDynamics.ActiveReports.SubReport();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.textBox56 = new DataDynamics.ActiveReports.TextBox();
            this.textBox57 = new DataDynamics.ActiveReports.TextBox();
            this.textBox58 = new DataDynamics.ActiveReports.TextBox();
            this.textBox59 = new DataDynamics.ActiveReports.TextBox();
            this.textBox60 = new DataDynamics.ActiveReports.TextBox();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.label1 = new DataDynamics.ActiveReports.Label();
            this.textBox42 = new DataDynamics.ActiveReports.TextBox();
            this.textBox43 = new DataDynamics.ActiveReports.TextBox();
            this.textBox44 = new DataDynamics.ActiveReports.TextBox();
            this.pLineGrp = new DataDynamics.ActiveReports.TextBox();
            this.pDate = new DataDynamics.ActiveReports.TextBox();
            this.pCompanies = new DataDynamics.ActiveReports.TextBox();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.textBox2 = new DataDynamics.ActiveReports.TextBox();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.rAgentCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox49)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.rWinLoss)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox50)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox51)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox52)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox53)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox37)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox38)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox39)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox40)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox41)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox47)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox48)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox56)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox57)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox58)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox59)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox60)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox42)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox43)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox44)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pLineGrp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.pCompanies)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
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
            this.rAgentCode,
            this.textBox49,
            this.rWinLoss,
            this.textBox50,
            this.textBox51,
            this.textBox52,
            this.textBox53});
            this.detail.Height = 0.2F;
            this.detail.Name = "detail";
            // 
            // rAgentCode
            // 
            this.rAgentCode.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.rAgentCode.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.rAgentCode.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.rAgentCode.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.rAgentCode.DataField = "rAgentCode";
            this.rAgentCode.Height = 0.2F;
            this.rAgentCode.Left = 0.093F;
            this.rAgentCode.Name = "rAgentCode";
            this.rAgentCode.OutputFormat = "";
            this.rAgentCode.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: left; ddo-char-set: 136";
            this.rAgentCode.Text = "\r\n";
            this.rAgentCode.Top = 0F;
            this.rAgentCode.Width = 1.157F;
            // 
            // textBox49
            // 
            this.textBox49.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox49.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox49.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox49.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox49.DataField = "rAgentCName";
            this.textBox49.Height = 0.2F;
            this.textBox49.Left = 1.25F;
            this.textBox49.Name = "textBox49";
            this.textBox49.OutputFormat = "";
            this.textBox49.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: left; ddo-char-set: 136";
            this.textBox49.Text = null;
            this.textBox49.Top = 0F;
            this.textBox49.Width = 1.187F;
            // 
            // rWinLoss
            // 
            this.rWinLoss.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.rWinLoss.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.rWinLoss.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.rWinLoss.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.rWinLoss.DataField = "rShift1RollAmt";
            this.rWinLoss.Height = 0.2F;
            this.rWinLoss.Left = 2.437F;
            this.rWinLoss.Name = "rWinLoss";
            this.rWinLoss.OutputFormat = "###,##0.####;-###,##0.####";
            this.rWinLoss.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: right; ddo-char-set: 136";
            this.rWinLoss.Text = null;
            this.rWinLoss.Top = 0F;
            this.rWinLoss.Width = 0.8230001F;
            // 
            // textBox50
            // 
            this.textBox50.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox50.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox50.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox50.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox50.DataField = "rShift2RollAmt";
            this.textBox50.Height = 0.2F;
            this.textBox50.Left = 3.26F;
            this.textBox50.Name = "textBox50";
            this.textBox50.OutputFormat = "###,##0.####;-###,##0.####";
            this.textBox50.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: right; ddo-char-set: 136";
            this.textBox50.Text = null;
            this.textBox50.Top = 0F;
            this.textBox50.Width = 0.8230003F;
            // 
            // textBox51
            // 
            this.textBox51.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox51.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox51.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox51.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox51.DataField = "rShift3RollAmt";
            this.textBox51.Height = 0.2F;
            this.textBox51.Left = 4.083F;
            this.textBox51.Name = "textBox51";
            this.textBox51.OutputFormat = "###,##0.####;-###,##0.####";
            this.textBox51.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: right; ddo-char-set: 136";
            this.textBox51.Text = null;
            this.textBox51.Top = 0F;
            this.textBox51.Width = 0.8229998F;
            // 
            // textBox52
            // 
            this.textBox52.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox52.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox52.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox52.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox52.DataField = "rRollTodayAmt";
            this.textBox52.Height = 0.2F;
            this.textBox52.Left = 4.906F;
            this.textBox52.Name = "textBox52";
            this.textBox52.OutputFormat = "###,##0.####;-###,##0.####";
            this.textBox52.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: right; ddo-char-set: 136";
            this.textBox52.Text = null;
            this.textBox52.Top = 0F;
            this.textBox52.Width = 0.8540001F;
            // 
            // textBox53
            // 
            this.textBox53.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox53.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox53.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox53.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox53.DataField = "rRollTotAmt";
            this.textBox53.Height = 0.2F;
            this.textBox53.Left = 5.76F;
            this.textBox53.Name = "textBox53";
            this.textBox53.OutputFormat = "###,##0.####;-###,##0.####";
            this.textBox53.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: right; ddo-char-set: 136";
            this.textBox53.Text = null;
            this.textBox53.Top = 0F;
            this.textBox53.Width = 0.875F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // groupHeader1
            // 
            this.groupHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.textBox37,
            this.textBox38,
            this.textBox39,
            this.textBox40,
            this.textBox41,
            this.textBox47,
            this.textBox48,
            this.subReport1});
            this.groupHeader1.Height = 2.275083F;
            this.groupHeader1.Name = "groupHeader1";
            this.groupHeader1.Format += new System.EventHandler(this.groupHeader1_Format);
            // 
            // textBox37
            // 
            this.textBox37.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox37.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox37.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox37.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox37.Height = 0.2F;
            this.textBox37.Left = 0.093F;
            this.textBox37.Name = "textBox37";
            this.textBox37.Style = "font-family: PMingLiU; text-align: center";
            this.textBox37.Text = "戶號";
            this.textBox37.Top = 2.073F;
            this.textBox37.Width = 1.157F;
            // 
            // textBox38
            // 
            this.textBox38.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox38.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox38.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox38.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox38.Height = 0.2F;
            this.textBox38.Left = 1.25F;
            this.textBox38.Name = "textBox38";
            this.textBox38.Style = "font-family: PMingLiU; text-align: center";
            this.textBox38.Text = "姓名";
            this.textBox38.Top = 2.075F;
            this.textBox38.Width = 1.187F;
            // 
            // textBox39
            // 
            this.textBox39.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox39.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox39.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox39.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox39.Height = 0.2F;
            this.textBox39.Left = 2.437F;
            this.textBox39.Name = "textBox39";
            this.textBox39.Style = "font-family: PMingLiU; text-align: center";
            this.textBox39.Text = "早更";
            this.textBox39.Top = 2.073F;
            this.textBox39.Width = 0.823F;
            // 
            // textBox40
            // 
            this.textBox40.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox40.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox40.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox40.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox40.Height = 0.2F;
            this.textBox40.Left = 3.26F;
            this.textBox40.Name = "textBox40";
            this.textBox40.Style = "font-family: PMingLiU; text-align: center";
            this.textBox40.Text = "中更";
            this.textBox40.Top = 2.073F;
            this.textBox40.Width = 0.823F;
            // 
            // textBox41
            // 
            this.textBox41.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox41.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox41.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox41.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox41.Height = 0.2F;
            this.textBox41.Left = 4.083F;
            this.textBox41.Name = "textBox41";
            this.textBox41.Style = "font-family: PMingLiU; text-align: center";
            this.textBox41.Text = "夜更";
            this.textBox41.Top = 2.073F;
            this.textBox41.Width = 0.823F;
            // 
            // textBox47
            // 
            this.textBox47.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox47.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox47.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox47.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox47.Height = 0.2F;
            this.textBox47.Left = 4.906F;
            this.textBox47.Name = "textBox47";
            this.textBox47.Style = "font-family: PMingLiU; text-align: center";
            this.textBox47.Text = "本日轉碼";
            this.textBox47.Top = 2.073F;
            this.textBox47.Width = 0.8540001F;
            // 
            // textBox48
            // 
            this.textBox48.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox48.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox48.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox48.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox48.Height = 0.2F;
            this.textBox48.Left = 5.76F;
            this.textBox48.Name = "textBox48";
            this.textBox48.Style = "font-family: PMingLiU; text-align: center";
            this.textBox48.Text = "轉碼月結";
            this.textBox48.Top = 2.073F;
            this.textBox48.Width = 0.875F;
            // 
            // subReport1
            // 
            this.subReport1.CloseBorder = false;
            this.subReport1.Height = 1.96875F;
            this.subReport1.Left = 0.187F;
            this.subReport1.Name = "subReport1";
            this.subReport1.Report = null;
            this.subReport1.ReportName = "subReport1";
            this.subReport1.Top = 0.03125F;
            this.subReport1.Width = 5.82325F;
            // 
            // groupFooter1
            // 
            this.groupFooter1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.textBox56,
            this.textBox57,
            this.textBox58,
            this.textBox59,
            this.textBox60});
            this.groupFooter1.Height = 0.28125F;
            this.groupFooter1.Name = "groupFooter1";
            // 
            // textBox56
            // 
            this.textBox56.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox56.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox56.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox56.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox56.DataField = "rShift1RollAmt";
            this.textBox56.Height = 0.2F;
            this.textBox56.Left = 2.437F;
            this.textBox56.Name = "textBox56";
            this.textBox56.OutputFormat = "###,##0.####;-###,##0.####";
            this.textBox56.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: right; ddo-char-set: 136";
            this.textBox56.SummaryGroup = "groupHeader1";
            this.textBox56.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox56.Text = null;
            this.textBox56.Top = 0F;
            this.textBox56.Width = 0.823F;
            // 
            // textBox57
            // 
            this.textBox57.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox57.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox57.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox57.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox57.DataField = "rShift2RollAmt";
            this.textBox57.Height = 0.2F;
            this.textBox57.Left = 3.26F;
            this.textBox57.Name = "textBox57";
            this.textBox57.OutputFormat = "###,##0.####;-###,##0.####";
            this.textBox57.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: right; ddo-char-set: 136";
            this.textBox57.SummaryGroup = "groupHeader1";
            this.textBox57.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox57.Text = null;
            this.textBox57.Top = 0F;
            this.textBox57.Width = 0.823F;
            // 
            // textBox58
            // 
            this.textBox58.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox58.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox58.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox58.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox58.DataField = "rShift3RollAmt";
            this.textBox58.Height = 0.2F;
            this.textBox58.Left = 4.083001F;
            this.textBox58.Name = "textBox58";
            this.textBox58.OutputFormat = "###,##0.####;-###,##0.####";
            this.textBox58.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: right; ddo-char-set: 136";
            this.textBox58.SummaryGroup = "groupHeader1";
            this.textBox58.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox58.Text = null;
            this.textBox58.Top = 0F;
            this.textBox58.Width = 0.823F;
            // 
            // textBox59
            // 
            this.textBox59.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox59.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox59.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox59.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox59.DataField = "rRollTodayAmt";
            this.textBox59.Height = 0.2F;
            this.textBox59.Left = 4.906F;
            this.textBox59.Name = "textBox59";
            this.textBox59.OutputFormat = "###,##0.####;-###,##0.####";
            this.textBox59.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: right; ddo-char-set: 136";
            this.textBox59.SummaryGroup = "groupHeader1";
            this.textBox59.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox59.Text = null;
            this.textBox59.Top = 0F;
            this.textBox59.Width = 0.854F;
            // 
            // textBox60
            // 
            this.textBox60.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox60.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox60.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox60.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox60.DataField = "rRollTotAmt";
            this.textBox60.Height = 0.2F;
            this.textBox60.Left = 5.76F;
            this.textBox60.Name = "textBox60";
            this.textBox60.OutputFormat = "###,##0.####;-###,##0.####";
            this.textBox60.Style = "font-family: PMingLiU; font-size: 8.25pt; text-align: right; ddo-char-set: 136";
            this.textBox60.SummaryGroup = "groupHeader1";
            this.textBox60.SummaryType = DataDynamics.ActiveReports.SummaryType.SubTotal;
            this.textBox60.Text = null;
            this.textBox60.Top = 0F;
            this.textBox60.Width = 0.875F;
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label1,
            this.textBox42,
            this.textBox43,
            this.textBox44,
            this.pLineGrp,
            this.pDate,
            this.pCompanies,
            this.textBox1,
            this.textBox2});
            this.reportHeader1.Height = 1.270833F;
            this.reportHeader1.Name = "reportHeader1";
            // 
            // label1
            // 
            this.label1.DataField = "=param:pCompGroupName + \"三更結算表\"";
            this.label1.Height = 0.377F;
            this.label1.HyperLink = null;
            this.label1.Left = 0F;
            this.label1.Name = "label1";
            this.label1.Style = "font-family: PMingLiU; font-size: 20pt; text-align: center";
            this.label1.Text = "[@pCompGroupName] + 三更結算表";
            this.label1.Top = 0F;
            this.label1.Width = 6.010249F;
            // 
            // textBox42
            // 
            this.textBox42.Height = 0.2F;
            this.textBox42.Left = 5.960464E-08F;
            this.textBox42.Name = "textBox42";
            this.textBox42.Style = "font-family: PMingLiU; text-align: right";
            this.textBox42.Text = "組別:";
            this.textBox42.Top = 0.377F;
            this.textBox42.Width = 0.687F;
            // 
            // textBox43
            // 
            this.textBox43.Height = 0.2F;
            this.textBox43.Left = 5.960464E-08F;
            this.textBox43.Name = "textBox43";
            this.textBox43.Style = "font-family: PMingLiU; text-align: right";
            this.textBox43.Text = "日期:";
            this.textBox43.Top = 0.5770001F;
            this.textBox43.Width = 0.687F;
            // 
            // textBox44
            // 
            this.textBox44.Height = 0.2F;
            this.textBox44.Left = 0F;
            this.textBox44.Name = "textBox44";
            this.textBox44.Style = "font-family: PMingLiU; text-align: right";
            this.textBox44.Text = "公司:";
            this.textBox44.Top = 0.7769998F;
            this.textBox44.Width = 0.687F;
            // 
            // pLineGrp
            // 
            this.pLineGrp.DataField = "=param: pLineGrp";
            this.pLineGrp.Height = 0.2F;
            this.pLineGrp.Left = 0.78025F;
            this.pLineGrp.Name = "pLineGrp";
            this.pLineGrp.Style = "vertical-align: middle";
            this.pLineGrp.Text = "@pLineGrp";
            this.pLineGrp.Top = 0.377F;
            this.pLineGrp.Width = 1.458F;
            // 
            // pDate
            // 
            this.pDate.DataField = "=param: pDate";
            this.pDate.Height = 0.2F;
            this.pDate.Left = 0.78025F;
            this.pDate.Name = "pDate";
            this.pDate.OutputFormat = "yyyy-MM-dd";
            this.pDate.Style = "vertical-align: middle";
            this.pDate.Text = "@pDate";
            this.pDate.Top = 0.5770001F;
            this.pDate.Width = 1.458F;
            // 
            // pCompanies
            // 
            this.pCompanies.DataField = "=param:pCompanies";
            this.pCompanies.Height = 0.4390002F;
            this.pCompanies.Left = 0.78025F;
            this.pCompanies.Name = "pCompanies";
            this.pCompanies.Text = "@pCompanies";
            this.pCompanies.Top = 0.7769998F;
            this.pCompanies.Width = 4.895F;
            // 
            // textBox1
            // 
            this.textBox1.Height = 0.2F;
            this.textBox1.Left = 2.573F;
            this.textBox1.Name = "textBox1";
            this.textBox1.Style = "font-family: PMingLiU; text-align: right";
            this.textBox1.Text = "碼類:";
            this.textBox1.Top = 0.577F;
            this.textBox1.Width = 0.687F;
            // 
            // textBox2
            // 
            this.textBox2.DataField = "=param: pChipCode";
            this.textBox2.Height = 0.2F;
            this.textBox2.Left = 3.35325F;
            this.textBox2.Name = "textBox2";
            this.textBox2.OutputFormat = "yyyy-MM-dd";
            this.textBox2.Style = "vertical-align: middle";
            this.textBox2.Text = "@pChipCode";
            this.textBox2.Top = 0.577F;
            this.textBox2.Width = 1.458F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.Name = "reportFooter1";
            // 
            // AtRptCounterBalSettleV2
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 6.801917F;
            this.Sections.Add(this.reportHeader1);
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.groupHeader1);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.groupFooter1);
            this.Sections.Add(this.pageFooter);
            this.Sections.Add(this.reportFooter1);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.rAgentCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox49)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.rWinLoss)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox50)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox51)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox52)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox53)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox37)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox38)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox39)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox40)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox41)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox47)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox48)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox56)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox57)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox58)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox59)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox60)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox42)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox43)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox44)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pLineGrp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.pCompanies)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.TextBox textBox37;
        private DataDynamics.ActiveReports.TextBox textBox38;
        private DataDynamics.ActiveReports.TextBox textBox39;
        private DataDynamics.ActiveReports.TextBox textBox40;
        private DataDynamics.ActiveReports.TextBox textBox41;
        private DataDynamics.ActiveReports.TextBox textBox47;
        private DataDynamics.ActiveReports.TextBox textBox48;
        private DataDynamics.ActiveReports.TextBox rAgentCode;
        private DataDynamics.ActiveReports.TextBox textBox49;
        private DataDynamics.ActiveReports.TextBox rWinLoss;
        private DataDynamics.ActiveReports.TextBox textBox50;
        private DataDynamics.ActiveReports.TextBox textBox51;
        private DataDynamics.ActiveReports.TextBox textBox52;
        private DataDynamics.ActiveReports.TextBox textBox53;
        private DataDynamics.ActiveReports.TextBox textBox56;
        private DataDynamics.ActiveReports.TextBox textBox57;
        private DataDynamics.ActiveReports.TextBox textBox58;
        private DataDynamics.ActiveReports.TextBox textBox59;
        private DataDynamics.ActiveReports.TextBox textBox60;
        private DataDynamics.ActiveReports.SubReport subReport1;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.Label label1;
        private DataDynamics.ActiveReports.TextBox textBox42;
        private DataDynamics.ActiveReports.TextBox textBox43;
        private DataDynamics.ActiveReports.TextBox textBox44;
        private DataDynamics.ActiveReports.TextBox pLineGrp;
        private DataDynamics.ActiveReports.TextBox pDate;
        private DataDynamics.ActiveReports.TextBox pCompanies;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox textBox1;
        private DataDynamics.ActiveReports.TextBox textBox2;
    }
}
