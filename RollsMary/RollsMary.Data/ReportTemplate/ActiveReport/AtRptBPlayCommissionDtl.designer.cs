namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptBPlayCommissionDtl.
    /// </summary>
    partial class AtRptBPlayCommissionDtl {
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
			this.label1 = new DataDynamics.ActiveReports.Label();
			this.label12 = new DataDynamics.ActiveReports.Label();
			this.detail = new DataDynamics.ActiveReports.Detail();
			this.wCompCName = new DataDynamics.ActiveReports.TextBox();
			this.wSettleDateTime = new DataDynamics.ActiveReports.TextBox();
			this.wRefNo = new DataDynamics.ActiveReports.TextBox();
			this.wRolling = new DataDynamics.ActiveReports.TextBox();
			this.textBox2 = new DataDynamics.ActiveReports.TextBox();
			this.wSettleCommission = new DataDynamics.ActiveReports.TextBox();
			this.wAgentCodeIn = new DataDynamics.ActiveReports.Label();
			this.wPassDays = new DataDynamics.ActiveReports.TextBox();
			this.wCurrCode = new DataDynamics.ActiveReports.TextBox();
			this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
			this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
			this.label16 = new DataDynamics.ActiveReports.Label();
			this.textBox6 = new DataDynamics.ActiveReports.TextBox();
			this.label2 = new DataDynamics.ActiveReports.Label();
			this.label3 = new DataDynamics.ActiveReports.Label();
			this.label4 = new DataDynamics.ActiveReports.Label();
			this.label5 = new DataDynamics.ActiveReports.Label();
			this.label15 = new DataDynamics.ActiveReports.Label();
			this.label17 = new DataDynamics.ActiveReports.Label();
			this.label18 = new DataDynamics.ActiveReports.Label();
			this.label19 = new DataDynamics.ActiveReports.Label();
			this.wSettleCurrCode = new DataDynamics.ActiveReports.TextBox();
			this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
			this.groupHeader2 = new DataDynamics.ActiveReports.GroupHeader();
			this.groupFooter2 = new DataDynamics.ActiveReports.GroupFooter();
			this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
			this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
			((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label12)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.wCompCName)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.wSettleDateTime)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.wRefNo)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.wRolling)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.wSettleCommission)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.wAgentCodeIn)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.wPassDays)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.wCurrCode)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label16)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox6)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label2)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label3)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label4)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label5)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label15)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label17)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label18)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label19)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.wSettleCurrCode)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
			// 
			// pageHeader
			// 
			this.pageHeader.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label1,
            this.label12});
			this.pageHeader.Height = 0.619F;
			this.pageHeader.Name = "pageHeader";
			this.pageHeader.Format += new System.EventHandler(this.pageHeader_Format);
			// 
			// label1
			// 
			this.label1.Height = 0.346F;
			this.label1.HyperLink = null;
			this.label1.Left = 0F;
			this.label1.Name = "label1";
			this.label1.Style = "font-family: PMingLiU; font-size: 16pt; font-weight: bold; text-align: center";
			this.label1.Text = "B數出佣明細報表";
			this.label1.Top = 0F;
			this.label1.Width = 8.888F;
			// 
			// label12
			// 
			this.label12.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label12.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label12.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label12.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label12.Height = 0.2589999F;
			this.label12.HyperLink = null;
			this.label12.Left = 6.566F;
			this.label12.Name = "label12";
			this.label12.Style = "font-family: PMingLiU; font-size: 9pt; font-weight: normal; text-align: center; v" +
    "ertical-align: middle; ddo-char-set: 1";
			this.label12.Text = "銀碼以(萬)為單位";
			this.label12.Top = 0.346F;
			this.label12.Width = 1.299F;
			// 
			// detail
			// 
			this.detail.ColumnSpacing = 0F;
			this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wCompCName,
            this.wSettleDateTime,
            this.wRefNo,
            this.wRolling,
            this.textBox2,
            this.wSettleCommission,
            this.wAgentCodeIn,
            this.wPassDays,
            this.wCurrCode});
			this.detail.Height = 0.3145833F;
			this.detail.KeepTogether = true;
			this.detail.Name = "detail";
			this.detail.Format += new System.EventHandler(this.detail_Format);
			// 
			// wCompCName
			// 
			this.wCompCName.DataField = "wCompCName";
			this.wCompCName.Height = 0.3F;
			this.wCompCName.Left = 0.6F;
			this.wCompCName.Name = "wCompCName";
			this.wCompCName.OutputFormat = "yy-MM-dd HH:mm";
			this.wCompCName.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 0, 1, 0);
			this.wCompCName.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
			this.wCompCName.Text = "wCompCName";
			this.wCompCName.Top = 0F;
			this.wCompCName.Width = 0.7750001F;
			// 
			// wSettleDateTime
			// 
			this.wSettleDateTime.DataField = "wSettleDateTime";
			this.wSettleDateTime.Height = 0.3F;
			this.wSettleDateTime.Left = 1.375F;
			this.wSettleDateTime.Name = "wSettleDateTime";
			this.wSettleDateTime.OutputFormat = "yy-MM-dd";
			this.wSettleDateTime.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
			this.wSettleDateTime.Text = "wSettleDateTime";
			this.wSettleDateTime.Top = 0F;
			this.wSettleDateTime.Width = 1.2F;
			// 
			// wRefNo
			// 
			this.wRefNo.DataField = "wRefNo";
			this.wRefNo.Height = 0.3F;
			this.wRefNo.Left = 2.575F;
			this.wRefNo.Name = "wRefNo";
			this.wRefNo.OutputFormat = "";
			this.wRefNo.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
			this.wRefNo.Text = "wRefNo";
			this.wRefNo.Top = 0F;
			this.wRefNo.Width = 1F;
			// 
			// wRolling
			// 
			this.wRolling.DataField = "wRolling";
			this.wRolling.Height = 0.3F;
			this.wRolling.Left = 3.575F;
			this.wRolling.Name = "wRolling";
			this.wRolling.OutputFormat = "#,##0.####萬;-#,##0.####萬";
			this.wRolling.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
			this.wRolling.Text = "wRolling";
			this.wRolling.Top = 0F;
			this.wRolling.Width = 1.305F;
			// 
			// textBox2
			// 
			this.textBox2.DataField = "wRatio";
			this.textBox2.Height = 0.3F;
			this.textBox2.Left = 4.88F;
			this.textBox2.Name = "textBox2";
			this.textBox2.OutputFormat = "";
			this.textBox2.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
			this.textBox2.Text = "wRatio";
			this.textBox2.Top = 0F;
			this.textBox2.Width = 0.71F;
			// 
			// wSettleCommission
			// 
			this.wSettleCommission.DataField = "wSettleCommission";
			this.wSettleCommission.Height = 0.3F;
			this.wSettleCommission.Left = 6.99F;
			this.wSettleCommission.Name = "wSettleCommission";
			this.wSettleCommission.OutputFormat = "#,##0.####萬;-#,##0.####萬";
			this.wSettleCommission.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
			this.wSettleCommission.Text = "wSettleCommission";
			this.wSettleCommission.Top = 0F;
			this.wSettleCommission.Width = 1F;
			// 
			// wAgentCodeIn
			// 
			this.wAgentCodeIn.DataField = "wAgentCodeIn";
			this.wAgentCodeIn.Height = 0.09400001F;
			this.wAgentCodeIn.HyperLink = null;
			this.wAgentCodeIn.Left = 0.167F;
			this.wAgentCodeIn.Name = "wAgentCodeIn";
			this.wAgentCodeIn.Style = "";
			this.wAgentCodeIn.Text = "";
			this.wAgentCodeIn.Top = 0.22F;
			this.wAgentCodeIn.Visible = false;
			this.wAgentCodeIn.Width = 0F;
			// 
			// wPassDays
			// 
			this.wPassDays.DataField = "wShareRatio";
			this.wPassDays.Height = 0.3F;
			this.wPassDays.Left = 5.59F;
			this.wPassDays.Name = "wPassDays";
			this.wPassDays.OutputFormat = "";
			this.wPassDays.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
			this.wPassDays.Text = "wShareRatio";
			this.wPassDays.Top = 0F;
			this.wPassDays.Width = 0.7000003F;
			// 
			// wCurrCode
			// 
			this.wCurrCode.DataField = "wCommRate";
			this.wCurrCode.Height = 0.3F;
			this.wCurrCode.Left = 6.29F;
			this.wCurrCode.Name = "wCurrCode";
			this.wCurrCode.OutputFormat = "";
			this.wCurrCode.Style = "font-family: PMingLiU; font-size: 9pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 0";
			this.wCurrCode.Text = "wCommRate";
			this.wCurrCode.Top = 0F;
			this.wCurrCode.Width = 0.6999998F;
			// 
			// pageFooter
			// 
			this.pageFooter.Height = 0F;
			this.pageFooter.Name = "pageFooter";
			// 
			// groupHeader1
			// 
			this.groupHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label16,
            this.textBox6});
			this.groupHeader1.DataField = "wLocationGrp";
			this.groupHeader1.Height = 0.2104167F;
			this.groupHeader1.Name = "groupHeader1";
			// 
			// label16
			// 
			this.label16.Height = 0.2F;
			this.label16.HyperLink = null;
			this.label16.Left = 0F;
			this.label16.Name = "label16";
			this.label16.Style = "background-color: White; font-family: PMingLiU; text-align: left";
			this.label16.Text = "地區:";
			this.label16.Top = -5.960464E-08F;
			this.label16.Width = 0.6F;
			// 
			// textBox6
			// 
			this.textBox6.DataField = "wLocationGrpCName";
			this.textBox6.Height = 0.2F;
			this.textBox6.Left = 0.6F;
			this.textBox6.Name = "textBox6";
			this.textBox6.Style = "background-color: White; font-family: PMingLiU";
			this.textBox6.Text = "wLocationGrpCName";
			this.textBox6.Top = 0F;
			this.textBox6.Width = 3.366F;
			// 
			// label2
			// 
			this.label2.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label2.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label2.Height = 0.3F;
			this.label2.HyperLink = null;
			this.label2.Left = 0.6F;
			this.label2.Name = "label2";
			this.label2.Style = "font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-align: center; ver" +
    "tical-align: bottom; ddo-char-set: 136";
			this.label2.Text = "場館";
			this.label2.Top = 0.25F;
			this.label2.Width = 0.7750001F;
			// 
			// label3
			// 
			this.label3.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label3.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label3.Height = 0.3F;
			this.label3.HyperLink = null;
			this.label3.Left = 1.375F;
			this.label3.Name = "label3";
			this.label3.Style = "font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-align: center; ver" +
    "tical-align: bottom; ddo-char-set: 136";
			this.label3.Text = "日期";
			this.label3.Top = 0.25F;
			this.label3.Width = 1.2F;
			// 
			// label4
			// 
			this.label4.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label4.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label4.Height = 0.3F;
			this.label4.HyperLink = null;
			this.label4.Left = 2.575F;
			this.label4.Name = "label4";
			this.label4.Style = "font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-align: center; ver" +
    "tical-align: bottom; ddo-char-set: 136";
			this.label4.Text = "編號";
			this.label4.Top = 0.25F;
			this.label4.Width = 1F;
			// 
			// label5
			// 
			this.label5.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label5.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label5.Height = 0.3F;
			this.label5.HyperLink = null;
			this.label5.Left = 3.575F;
			this.label5.Name = "label5";
			this.label5.Style = "font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-align: center; ver" +
    "tical-align: bottom; ddo-char-set: 136";
			this.label5.Text = "轉碼";
			this.label5.Top = 0.25F;
			this.label5.Width = 1.305F;
			// 
			// label15
			// 
			this.label15.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label15.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label15.Height = 0.3F;
			this.label15.HyperLink = null;
			this.label15.Left = 4.88F;
			this.label15.Name = "label15";
			this.label15.Style = "font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-align: center; ver" +
    "tical-align: bottom; ddo-char-set: 136";
			this.label15.Text = "佔成";
			this.label15.Top = 0.25F;
			this.label15.Width = 0.7100002F;
			// 
			// label17
			// 
			this.label17.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label17.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label17.Height = 0.3F;
			this.label17.HyperLink = null;
			this.label17.Left = 5.59F;
			this.label17.Name = "label17";
			this.label17.Style = "font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-align: center; ver" +
    "tical-align: bottom; ddo-char-set: 136";
			this.label17.Text = "免佣佔成";
			this.label17.Top = 0.25F;
			this.label17.Width = 0.7F;
			// 
			// label18
			// 
			this.label18.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label18.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label18.Height = 0.3F;
			this.label18.HyperLink = null;
			this.label18.Left = 6.29F;
			this.label18.Name = "label18";
			this.label18.Style = "font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-align: center; ver" +
    "tical-align: bottom; ddo-char-set: 136";
			this.label18.Text = "佣金率";
			this.label18.Top = 0.25F;
			this.label18.Width = 0.7F;
			// 
			// label19
			// 
			this.label19.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label19.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label19.Height = 0.3F;
			this.label19.HyperLink = null;
			this.label19.Left = 6.99F;
			this.label19.Name = "label19";
			this.label19.Style = "font-family: PMingLiU; font-size: 9pt; font-weight: bold; text-align: center; ver" +
    "tical-align: bottom; ddo-char-set: 136";
			this.label19.Text = "佣金";
			this.label19.Top = 0.25F;
			this.label19.Width = 1F;
			// 
			// wSettleCurrCode
			// 
			this.wSettleCurrCode.DataField = "wSettleCurrCode";
			this.wSettleCurrCode.Height = 0.25F;
			this.wSettleCurrCode.Left = 0.26F;
			this.wSettleCurrCode.Name = "wSettleCurrCode";
			this.wSettleCurrCode.OutputFormat = "";
			this.wSettleCurrCode.Style = "background-color: White; font-family: PMingLiU";
			this.wSettleCurrCode.Text = "wSettleCurrCode";
			this.wSettleCurrCode.Top = 0F;
			this.wSettleCurrCode.Width = 1.115F;
			// 
			// groupFooter1
			// 
			this.groupFooter1.CanGrow = false;
			this.groupFooter1.Height = 0.25F;
			this.groupFooter1.Name = "groupFooter1";
			this.groupFooter1.Format += new System.EventHandler(this.groupFooter1_Format);
			// 
			// groupHeader2
			// 
			this.groupHeader2.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wSettleCurrCode,
            this.label2,
            this.label3,
            this.label4,
            this.label5,
            this.label15,
            this.label17,
            this.label18,
            this.label19});
			this.groupHeader2.DataField = "wSettleCurrCode";
			this.groupHeader2.Height = 0.5625F;
			this.groupHeader2.Name = "groupHeader2";
			this.groupHeader2.Format += new System.EventHandler(this.groupHeader2_Format);
			// 
			// groupFooter2
			// 
			this.groupFooter2.Height = 0F;
			this.groupFooter2.Name = "groupFooter2";
			this.groupFooter2.Format += new System.EventHandler(this.groupFooter2_Format);
			// 
			// reportHeader1
			// 
			this.reportHeader1.Height = 0F;
			this.reportHeader1.Name = "reportHeader1";
			// 
			// reportFooter1
			// 
			this.reportFooter1.Height = 0F;
			this.reportFooter1.KeepTogether = true;
			this.reportFooter1.Name = "reportFooter1";
			this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
			// 
			// AtRptBPlayCommissionDtl
			// 
			this.PageSettings.PaperHeight = 11F;
			this.PageSettings.PaperWidth = 8.5F;
			this.PrintWidth = 8.12075F;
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
            "l; font-size: 10pt; color: Black", "Normal"));
			this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
			this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
			this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
			((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label12)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.wCompCName)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.wSettleDateTime)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.wRefNo)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.wRolling)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.wSettleCommission)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.wAgentCodeIn)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.wPassDays)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.wCurrCode)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label16)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox6)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label2)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label3)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label4)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label5)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label15)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label17)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label18)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label19)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.wSettleCurrCode)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.GroupHeader groupHeader1;
        private DataDynamics.ActiveReports.GroupFooter groupFooter1;
        private DataDynamics.ActiveReports.Label label1;
        private DataDynamics.ActiveReports.Label label16;
        private DataDynamics.ActiveReports.TextBox wCompCName;
        private DataDynamics.ActiveReports.TextBox wSettleCurrCode;
        private DataDynamics.ActiveReports.TextBox wSettleDateTime;
        private DataDynamics.ActiveReports.TextBox wRefNo;
        private DataDynamics.ActiveReports.TextBox wRolling;
        private DataDynamics.ActiveReports.TextBox textBox2;
        private DataDynamics.ActiveReports.TextBox wSettleCommission;
        private DataDynamics.ActiveReports.GroupHeader groupHeader2;
        private DataDynamics.ActiveReports.GroupFooter groupFooter2;
        private DataDynamics.ActiveReports.Label wAgentCodeIn;
        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox wPassDays;
        private DataDynamics.ActiveReports.TextBox textBox6;
        private DataDynamics.ActiveReports.TextBox wCurrCode;
        private DataDynamics.ActiveReports.Label label12;
        private DataDynamics.ActiveReports.Label label2;
        private DataDynamics.ActiveReports.Label label3;
        private DataDynamics.ActiveReports.Label label4;
        private DataDynamics.ActiveReports.Label label5;
        private DataDynamics.ActiveReports.Label label15;
        private DataDynamics.ActiveReports.Label label17;
        private DataDynamics.ActiveReports.Label label18;
        private DataDynamics.ActiveReports.Label label19;
    }
}
