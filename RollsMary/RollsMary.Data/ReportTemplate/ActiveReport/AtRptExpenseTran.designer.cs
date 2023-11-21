using RollsMary.Share.Global.Constants;
namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptExpenseTran.
    /// </summary>
    partial class AtRptExpenseTran {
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
            this.wDate = new DataDynamics.ActiveReports.TextBox();
            this.wCompCName = new DataDynamics.ActiveReports.TextBox();
            this.wAgentCode = new DataDynamics.ActiveReports.TextBox();
            this.wCustName = new DataDynamics.ActiveReports.TextBox();
            this.wVoucherNo = new DataDynamics.ActiveReports.TextBox();
            this.wExpDesc = new DataDynamics.ActiveReports.TextBox();
            this.wUnit = new DataDynamics.ActiveReports.TextBox();
            this.wAmount = new DataDynamics.ActiveReports.TextBox();
            this.wVoucherDt = new DataDynamics.ActiveReports.TextBox();
            this.wRemark = new DataDynamics.ActiveReports.TextBox();
            this.wRoomNo = new DataDynamics.ActiveReports.TextBox();
            this.wUpdCName = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.label1 = new DataDynamics.ActiveReports.Label();
            this.label20 = new DataDynamics.ActiveReports.Label();
            this.reportInfo2 = new DataDynamics.ActiveReports.ReportInfo();
            this.tbpComp = new DataDynamics.ActiveReports.TextBox();
            this.label4 = new DataDynamics.ActiveReports.Label();
            this.label10 = new DataDynamics.ActiveReports.Label();
            this.label16 = new DataDynamics.ActiveReports.Label();
            this.label15 = new DataDynamics.ActiveReports.Label();
            this.label13 = new DataDynamics.ActiveReports.Label();
            this.label12 = new DataDynamics.ActiveReports.Label();
            this.label11 = new DataDynamics.ActiveReports.Label();
            this.label9 = new DataDynamics.ActiveReports.Label();
            this.label2 = new DataDynamics.ActiveReports.Label();
            this.label6 = new DataDynamics.ActiveReports.Label();
            this.label7 = new DataDynamics.ActiveReports.Label();
            this.label17 = new DataDynamics.ActiveReports.Label();
            this.label25 = new DataDynamics.ActiveReports.Label();
            this.txtPrtDateTime = new DataDynamics.ActiveReports.TextBox();
            this.txtPrintedSite = new DataDynamics.ActiveReports.TextBox();
            this.lblPrintedSite = new DataDynamics.ActiveReports.Label();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.wDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCompCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCustName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wVoucherNo)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wExpDesc)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUnit)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAmount)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wVoucherDt)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRemark)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomNo)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUpdCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label20)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbpComp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label16)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label15)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label13)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label12)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label9)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label17)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label25)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).BeginInit();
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
            this.wDate,
            this.wCompCName,
            this.wAgentCode,
            this.wCustName,
            this.wVoucherNo,
            this.wExpDesc,
            this.wUnit,
            this.wAmount,
            this.wVoucherDt,
            this.wRemark,
            this.wRoomNo,
            this.wUpdCName});
            this.detail.Height = 0.2220833F;
            this.detail.Name = "detail";
            // 
            // wDate
            // 
            this.wDate.DataField = "wDate";
            this.wDate.Height = 0.2F;
            this.wDate.Left = 0F;
            this.wDate.Name = "wDate";
            this.wDate.OutputFormat = "yy-MM-dd";
            this.wDate.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 0, 1, 0);
            this.wDate.Style = "font-family: Arial; text-align: right; vertical-align: middle";
            this.wDate.Text = "wDate";
            this.wDate.Top = 0F;
            this.wDate.Width = 0.7090001F;
            // 
            // wCompCName
            // 
            this.wCompCName.DataField = "wCompCName";
            this.wCompCName.Height = 0.2F;
            this.wCompCName.Left = 0.7089991F;
            this.wCompCName.Name = "wCompCName";
            this.wCompCName.OutputFormat = "";
            this.wCompCName.Style = "vertical-align: middle";
            this.wCompCName.Text = "wCompCName";
            this.wCompCName.Top = 0F;
            this.wCompCName.Width = 0.5310001F;
            // 
            // wAgentCode
            // 
            this.wAgentCode.DataField = "wAgentCode";
            this.wAgentCode.Height = 0.2F;
            this.wAgentCode.Left = 1.239999F;
            this.wAgentCode.Name = "wAgentCode";
            this.wAgentCode.OutputFormat = "";
            this.wAgentCode.Style = "vertical-align: middle";
            this.wAgentCode.Text = "wAgentCode";
            this.wAgentCode.Top = 0F;
            this.wAgentCode.Width = 0.677001F;
            // 
            // wCustName
            // 
            this.wCustName.DataField = "wCustName";
            this.wCustName.Height = 0.2F;
            this.wCustName.Left = 1.916999F;
            this.wCustName.Name = "wCustName";
            this.wCustName.OutputFormat = "";
            this.wCustName.Style = "vertical-align: middle";
            this.wCustName.Text = "wCustName";
            this.wCustName.Top = 2.384186E-07F;
            this.wCustName.Width = 0.6660001F;
            // 
            // wVoucherNo
            // 
            this.wVoucherNo.DataField = "wVoucherNo";
            this.wVoucherNo.Height = 0.2F;
            this.wVoucherNo.Left = 2.593999F;
            this.wVoucherNo.Name = "wVoucherNo";
            this.wVoucherNo.OutputFormat = "";
            this.wVoucherNo.Style = "vertical-align: middle";
            this.wVoucherNo.Text = "wVoucherNo";
            this.wVoucherNo.Top = 2.477318E-07F;
            this.wVoucherNo.Width = 0.8339986F;
            // 
            // wExpDesc
            // 
            this.wExpDesc.DataField = "wExpDesc";
            this.wExpDesc.Height = 0.2F;
            this.wExpDesc.Left = 3.438999F;
            this.wExpDesc.Name = "wExpDesc";
            this.wExpDesc.OutputFormat = "";
            this.wExpDesc.Style = "vertical-align: middle";
            this.wExpDesc.Text = "wExpDesc";
            this.wExpDesc.Top = 4.93601E-08F;
            this.wExpDesc.Width = 1.086001F;
            // 
            // wUnit
            // 
            this.wUnit.DataField = "wUnit";
            this.wUnit.Height = 0.2F;
            this.wUnit.Left = 4.522F;
            this.wUnit.Name = "wUnit";
            this.wUnit.OutputFormat = ConstantString.STR_AMT_FORMAT;
            this.wUnit.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.wUnit.Text = "wUnit";
            this.wUnit.Top = 0F;
            this.wUnit.Width = 0.5719999F;
            // 
            // wAmount
            // 
            this.wAmount.DataField = "wAmount";
            this.wAmount.Height = 0.2F;
            this.wAmount.Left = 5.094F;
            this.wAmount.Name = "wAmount";
            this.wAmount.OutputFormat = "#,##0.00";
            this.wAmount.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.wAmount.Text = "wAmount";
            this.wAmount.Top = 2.384186E-07F;
            this.wAmount.Width = 0.8430003F;
            // 
            // wVoucherDt
            // 
            this.wVoucherDt.DataField = "wVoucherDt";
            this.wVoucherDt.Height = 0.2F;
            this.wVoucherDt.Left = 5.947001F;
            this.wVoucherDt.Name = "wVoucherDt";
            this.wVoucherDt.OutputFormat = "yy-MM-dd";
            this.wVoucherDt.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 0, 1, 0);
            this.wVoucherDt.Style = "font-family: Arial; text-align: right; vertical-align: middle";
            this.wVoucherDt.Text = "wVoucherDt";
            this.wVoucherDt.Top = 2.291054E-07F;
            this.wVoucherDt.Width = 0.854F;
            // 
            // wRemark
            // 
            this.wRemark.DataField = "wRemark";
            this.wRemark.Height = 0.2F;
            this.wRemark.Left = 8.509002F;
            this.wRemark.Name = "wRemark";
            this.wRemark.OutputFormat = "";
            this.wRemark.Style = "vertical-align: middle";
            this.wRemark.Text = "wRemark";
            this.wRemark.Top = 2.980233E-07F;
            this.wRemark.Width = 1.977974F;
            // 
            // wRoomNo
            // 
            this.wRoomNo.DataField = "wRoomNo";
            this.wRoomNo.Height = 0.2F;
            this.wRoomNo.Left = 6.801F;
            this.wRoomNo.Name = "wRoomNo";
            this.wRoomNo.OutputFormat = "";
            this.wRoomNo.Style = "vertical-align: middle";
            this.wRoomNo.Text = "wRoomNo";
            this.wRoomNo.Top = 1.695007E-07F;
            this.wRoomNo.Width = 0.8540001F;
            // 
            // wUpdCName
            // 
            this.wUpdCName.DataField = "wUpdCName";
            this.wUpdCName.Height = 0.2F;
            this.wUpdCName.Left = 7.655F;
            this.wUpdCName.Name = "wUpdCName";
            this.wUpdCName.OutputFormat = "";
            this.wUpdCName.Style = "vertical-align: middle";
            this.wUpdCName.Text = "wUpdCName";
            this.wUpdCName.Top = 1.695007E-07F;
            this.wUpdCName.Width = 0.854F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label1,
            this.label20,
            this.reportInfo2,
            this.tbpComp,
            this.label4,
            this.label10,
            this.label16,
            this.label15,
            this.label13,
            this.label12,
            this.label11,
            this.label9,
            this.label2,
            this.label6,
            this.label7,
            this.label17,
            this.label25,
            this.txtPrtDateTime,
            this.txtPrintedSite,
            this.lblPrintedSite});
            this.reportHeader1.Height = 0.7890002F;
            this.reportHeader1.Name = "reportHeader1";
            // 
            // label1
            // 
            this.label1.DataField = "=param:pCompGroupName + \"消費記錄報表\"";
            this.label1.Height = 0.346F;
            this.label1.HyperLink = null;
            this.label1.Left = 0F;
            this.label1.Name = "label1";
            this.label1.Style = "font-family: PMingLiU; font-size: 16pt; font-weight: bold; text-align: center";
            this.label1.Text = "[@pCompGroupName] +消費記錄報表";
            this.label1.Top = 0F;
            this.label1.Width = 10.487F;
            // 
            // label20
            // 
            this.label20.Height = 0.2F;
            this.label20.HyperLink = null;
            this.label20.Left = 8.493F;
            this.label20.Name = "label20";
            this.label20.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
            this.label20.Text = "列印日期: ";
            this.label20.Top = 0.346F;
            this.label20.Width = 0.7330008F;
            // 
            // reportInfo2
            // 
            this.reportInfo2.FormatString = "{RunDateTime:yyyy-MM-dd HH:mm}";
            this.reportInfo2.Height = 0.2F;
            this.reportInfo2.Left = 2.309F;
            this.reportInfo2.MultiLine = false;
            this.reportInfo2.Name = "reportInfo2";
            this.reportInfo2.Style = "font-family: Arial; text-align: right; vertical-align: middle";
            this.reportInfo2.Top = 0.146F;
            this.reportInfo2.Visible = false;
            this.reportInfo2.Width = 0.8759995F;
            // 
            // tbpComp
            // 
            this.tbpComp.DataField = "=param: pCompanies";
            this.tbpComp.Height = 0.2F;
            this.tbpComp.Left = 0.406F;
            this.tbpComp.Name = "tbpComp";
            this.tbpComp.Text = "@pComp";
            this.tbpComp.Top = 0.346F;
            this.tbpComp.Width = 6.103001F;
            // 
            // label4
            // 
            this.label4.Height = 0.2F;
            this.label4.HyperLink = null;
            this.label4.Left = 0F;
            this.label4.Name = "label4";
            this.label4.Style = "font-family: PMingLiU; text-align: left; vertical-align: middle";
            this.label4.Text = "公司:";
            this.label4.Top = 0.346F;
            this.label4.Width = 0.406F;
            // 
            // label10
            // 
            this.label10.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label10.Height = 0.2F;
            this.label10.HyperLink = null;
            this.label10.Left = 0.7090012F;
            this.label10.Name = "label10";
            this.label10.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; ddo-char-set: 0";
            this.label10.Text = "公司";
            this.label10.Top = 0.589F;
            this.label10.Width = 0.5309998F;
            // 
            // label16
            // 
            this.label16.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label16.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label16.Height = 0.2F;
            this.label16.HyperLink = null;
            this.label16.Left = 5.950001F;
            this.label16.Name = "label16";
            this.label16.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; text-align: left; ddo-" +
    "char-set: 0";
            this.label16.Text = "單日期";
            this.label16.Top = 0.589F;
            this.label16.Width = 0.8540007F;
            // 
            // label15
            // 
            this.label15.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label15.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label15.Height = 0.2F;
            this.label15.HyperLink = null;
            this.label15.Left = 5.097F;
            this.label15.Name = "label15";
            this.label15.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; text-align: left; ddo-" +
    "char-set: 0";
            this.label15.Text = "總額";
            this.label15.Top = 0.589F;
            this.label15.Width = 0.8430001F;
            // 
            // label13
            // 
            this.label13.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label13.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label13.Height = 0.2F;
            this.label13.HyperLink = null;
            this.label13.Left = 4.525F;
            this.label13.Name = "label13";
            this.label13.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; text-align: left; ddo-" +
    "char-set: 0";
            this.label13.Text = "數量";
            this.label13.Top = 0.589F;
            this.label13.Width = 0.5720001F;
            // 
            // label12
            // 
            this.label12.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label12.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label12.Height = 0.2F;
            this.label12.HyperLink = null;
            this.label12.Left = 3.439001F;
            this.label12.Name = "label12";
            this.label12.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; text-align: left; ddo-" +
    "char-set: 0";
            this.label12.Text = "消費";
            this.label12.Top = 0.589F;
            this.label12.Width = 1.083F;
            // 
            // label11
            // 
            this.label11.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label11.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label11.Height = 0.2F;
            this.label11.HyperLink = null;
            this.label11.Left = 2.605001F;
            this.label11.Name = "label11";
            this.label11.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; ddo-char-set: 0";
            this.label11.Text = "單編號";
            this.label11.Top = 0.589F;
            this.label11.Width = 0.8339986F;
            // 
            // label9
            // 
            this.label9.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label9.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label9.Height = 0.2F;
            this.label9.HyperLink = null;
            this.label9.Left = 1.917001F;
            this.label9.Name = "label9";
            this.label9.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; ddo-char-set: 0";
            this.label9.Text = "客人名稱";
            this.label9.Top = 0.589F;
            this.label9.Width = 0.677F;
            // 
            // label2
            // 
            this.label2.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label2.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label2.Height = 0.2F;
            this.label2.HyperLink = null;
            this.label2.Left = 1.240001F;
            this.label2.Name = "label2";
            this.label2.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; ddo-char-set: 0";
            this.label2.Text = "戶口號碼";
            this.label2.Top = 0.589F;
            this.label2.Width = 0.677001F;
            // 
            // label6
            // 
            this.label6.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label6.Height = 0.2F;
            this.label6.HyperLink = null;
            this.label6.Left = 8.512F;
            this.label6.Name = "label6";
            this.label6.Style = "font-family: PMingLiU; font-weight: bold";
            this.label6.Text = "備註";
            this.label6.Top = 0.589F;
            this.label6.Width = 1.978F;
            // 
            // label7
            // 
            this.label7.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label7.Height = 0.2F;
            this.label7.HyperLink = null;
            this.label7.Left = 0F;
            this.label7.Name = "label7";
            this.label7.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; ddo-char-set: 0";
            this.label7.Text = "日期";
            this.label7.Top = 0.589F;
            this.label7.Width = 0.7090012F;
            // 
            // label17
            // 
            this.label17.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label17.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label17.Height = 0.2F;
            this.label17.HyperLink = null;
            this.label17.Left = 6.804F;
            this.label17.Name = "label17";
            this.label17.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; text-align: left; ddo-" +
    "char-set: 0";
            this.label17.Text = "房號";
            this.label17.Top = 0.589F;
            this.label17.Width = 0.8540007F;
            // 
            // label25
            // 
            this.label25.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label25.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.label25.Height = 0.2F;
            this.label25.HyperLink = null;
            this.label25.Left = 7.658F;
            this.label25.Name = "label25";
            this.label25.Style = "font-family: PMingLiU; font-size: 10pt; font-weight: bold; text-align: left; ddo-" +
    "char-set: 0";
            this.label25.Text = "經手人";
            this.label25.Top = 0.589F;
            this.label25.Width = 0.8540007F;
            // 
            // txtPrtDateTime
            // 
            this.txtPrtDateTime.DataField = "=param:pPrtDateTime";
            this.txtPrtDateTime.Height = 0.2F;
            this.txtPrtDateTime.Left = 9.226001F;
            this.txtPrtDateTime.Name = "txtPrtDateTime";
            this.txtPrtDateTime.Style = "font-family: PMingLiU";
            this.txtPrtDateTime.Text = "@pPrtDateTime";
            this.txtPrtDateTime.Top = 0.346F;
            this.txtPrtDateTime.Width = 1.274999F;
            // 
            // txtPrintedSite
            // 
            this.txtPrintedSite.DataField = "=param:pPrtSiteCName";
            this.txtPrintedSite.Height = 0.2F;
            this.txtPrintedSite.Left = 9.226001F;
            this.txtPrintedSite.Name = "txtPrintedSite";
            this.txtPrintedSite.Style = "font-family: PMingLiU";
            this.txtPrintedSite.Text = "@pPrtSiteCName";
            this.txtPrintedSite.Top = 0.146F;
            this.txtPrintedSite.Width = 1.257001F;
            // 
            // lblPrintedSite
            // 
            this.lblPrintedSite.Height = 0.2F;
            this.lblPrintedSite.HyperLink = null;
            this.lblPrintedSite.Left = 8.497001F;
            this.lblPrintedSite.Name = "lblPrintedSite";
            this.lblPrintedSite.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle; ddo-char-set: 1" +
    "";
            this.lblPrintedSite.Text = "列印地點: ";
            this.lblPrintedSite.Top = 0.146F;
            this.lblPrintedSite.Width = 0.7289993F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.Name = "reportFooter1";
            // 
            // AtRptExpenseTran
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 10.50108F;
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
            ((System.ComponentModel.ISupportInitialize)(this.wDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCompCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCustName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wVoucherNo)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wExpDesc)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUnit)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAmount)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wVoucherDt)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRemark)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomNo)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUpdCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label20)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.reportInfo2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbpComp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label16)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label15)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label13)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label12)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label9)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label17)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label25)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrtDateTime)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.lblPrintedSite)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox wDate;
        private DataDynamics.ActiveReports.TextBox wCompCName;
        private DataDynamics.ActiveReports.TextBox wAgentCode;
        private DataDynamics.ActiveReports.TextBox wCustName;
        private DataDynamics.ActiveReports.TextBox wVoucherNo;
        private DataDynamics.ActiveReports.TextBox wExpDesc;
        private DataDynamics.ActiveReports.TextBox wUnit;
        private DataDynamics.ActiveReports.TextBox wAmount;
        private DataDynamics.ActiveReports.TextBox wVoucherDt;
        private DataDynamics.ActiveReports.TextBox wRemark;
        private DataDynamics.ActiveReports.TextBox wRoomNo;
        private DataDynamics.ActiveReports.TextBox wUpdCName;
        private DataDynamics.ActiveReports.Label label1;
        private DataDynamics.ActiveReports.Label label20;
        private DataDynamics.ActiveReports.ReportInfo reportInfo2;
        private DataDynamics.ActiveReports.TextBox tbpComp;
        private DataDynamics.ActiveReports.Label label4;
        private DataDynamics.ActiveReports.Label label10;
        private DataDynamics.ActiveReports.Label label16;
        private DataDynamics.ActiveReports.Label label15;
        private DataDynamics.ActiveReports.Label label13;
        private DataDynamics.ActiveReports.Label label12;
        private DataDynamics.ActiveReports.Label label11;
        private DataDynamics.ActiveReports.Label label9;
        private DataDynamics.ActiveReports.Label label2;
        private DataDynamics.ActiveReports.Label label6;
        private DataDynamics.ActiveReports.Label label7;
        private DataDynamics.ActiveReports.Label label17;
        private DataDynamics.ActiveReports.Label label25;
        private DataDynamics.ActiveReports.TextBox txtPrtDateTime;
        private DataDynamics.ActiveReports.TextBox txtPrintedSite;
        private DataDynamics.ActiveReports.Label lblPrintedSite;
    }
}
