using RollsMary.Share.Resources;
namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptHotelRoomReserved.
    /// </summary>
    partial class AtRptHotelRoomReserved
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
			this.pDate = new DataDynamics.ActiveReports.TextBox();
			this.reportInfo1 = new DataDynamics.ActiveReports.ReportInfo();
			this.label2 = new DataDynamics.ActiveReports.Label();
			this.label3 = new DataDynamics.ActiveReports.Label();
			this.label4 = new DataDynamics.ActiveReports.Label();
			this.label5 = new DataDynamics.ActiveReports.Label();
			this.label6 = new DataDynamics.ActiveReports.Label();
			this.label7 = new DataDynamics.ActiveReports.Label();
			this.label8 = new DataDynamics.ActiveReports.Label();
			this.label9 = new DataDynamics.ActiveReports.Label();
			this.label10 = new DataDynamics.ActiveReports.Label();
			this.label11 = new DataDynamics.ActiveReports.Label();
			this.label12 = new DataDynamics.ActiveReports.Label();
			this.detail = new DataDynamics.ActiveReports.Detail();
			this.tbRowId = new DataDynamics.ActiveReports.TextBox();
			this.textBox2 = new DataDynamics.ActiveReports.TextBox();
			this.textBox3 = new DataDynamics.ActiveReports.TextBox();
			this.textBox4 = new DataDynamics.ActiveReports.TextBox();
			this.textBox5 = new DataDynamics.ActiveReports.TextBox();
			this.textBox6 = new DataDynamics.ActiveReports.TextBox();
			this.textBox7 = new DataDynamics.ActiveReports.TextBox();
			this.textBox8 = new DataDynamics.ActiveReports.TextBox();
			this.textBox9 = new DataDynamics.ActiveReports.TextBox();
			this.textBox10 = new DataDynamics.ActiveReports.TextBox();
			this.textBox11 = new DataDynamics.ActiveReports.TextBox();
			this.line1 = new DataDynamics.ActiveReports.Line();
			this.line2 = new DataDynamics.ActiveReports.Line();
			this.line3 = new DataDynamics.ActiveReports.Line();
			this.line4 = new DataDynamics.ActiveReports.Line();
			this.line5 = new DataDynamics.ActiveReports.Line();
			this.line6 = new DataDynamics.ActiveReports.Line();
			this.line7 = new DataDynamics.ActiveReports.Line();
			this.line8 = new DataDynamics.ActiveReports.Line();
			this.line9 = new DataDynamics.ActiveReports.Line();
			this.line10 = new DataDynamics.ActiveReports.Line();
			this.line11 = new DataDynamics.ActiveReports.Line();
			this.line12 = new DataDynamics.ActiveReports.Line();
			this.line13 = new DataDynamics.ActiveReports.Line();
			this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
			((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.pDate)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label2)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label3)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label4)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label5)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label6)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label7)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label8)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label9)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label10)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label11)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.label12)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.tbRowId)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox3)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox4)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox5)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox6)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox7)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox8)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox9)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox10)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox11)).BeginInit();
			((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
			// 
			// pageHeader
			// 
			this.pageHeader.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.label1,
            this.pDate,
            this.reportInfo1,
            this.label2,
            this.label3,
            this.label4,
            this.label5,
            this.label6,
            this.label7,
            this.label8,
            this.label9,
            this.label10,
            this.label11,
            this.label12});
			this.pageHeader.Height = 0.8854167F;
			this.pageHeader.Name = "pageHeader";
			// 
			// label1
			// 
			this.label1.DataField = "=param:pCompGroupName + =param: pCompCName+ \"-- 每日戶口取房登記表\"";
			this.label1.Height = 0.294F;
			this.label1.HyperLink = null;
			this.label1.Left = 1.504F;
			this.label1.Name = "label1";
			this.label1.Style = "font-family: PMingLiU; font-size: 16pt; font-weight: bold; text-align: center";
			this.label1.Text = "[@pCompGroupName] +[@pCompCName] -- 每日戶口取房登記表";
			this.label1.Top = 0F;
			this.label1.Width = 7.029F;
			// 
			// pDate
			// 
			this.pDate.DataField = "=param: pDate";
			this.pDate.Height = 0.294F;
			this.pDate.Left = 0F;
			this.pDate.Name = "pDate";
			this.pDate.OutputFormat = "yyyy-MM-dd";
			this.pDate.Style = "vertical-align: middle";
			this.pDate.Text = "@pDate";
			this.pDate.Top = 0F;
			this.pDate.Width = 1.504F;
			// 
			// reportInfo1
			// 
			this.reportInfo1.FormatString = "P. {PageNumber} / {PageCount}";
			this.reportInfo1.Height = 0.294F;
			this.reportInfo1.Left = 8.533F;
			this.reportInfo1.MultiLine = false;
			this.reportInfo1.Name = "reportInfo1";
			this.reportInfo1.Style = "font-family: PMingLiU; text-align: right; vertical-align: middle";
			this.reportInfo1.Top = 0F;
			this.reportInfo1.Width = 1.467002F;
			// 
			// label2
			// 
			this.label2.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label2.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label2.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label2.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label2.Height = 0.2F;
			this.label2.HyperLink = null;
			this.label2.Left = 0F;
			this.label2.Name = "label2";
			this.label2.Style = "";
			this.label2.Text = "";
			this.label2.Top = 0.6850001F;
			this.label2.Width = 0.5F;
			// 
			// label3
			// 
			this.label3.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label3.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label3.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label3.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label3.Height = 0.2F;
			this.label3.HyperLink = null;
			this.label3.Left = 0.5F;
			this.label3.Name = "label3";
			this.label3.Style = "font-family: PMingLiU; text-align: right";
			this.label3.Text = "金額";
			this.label3.Top = 0.6850001F;
			this.label3.Width = 0.8F;
			// 
			// label4
			// 
			this.label4.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label4.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label4.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label4.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label4.Height = 0.2F;
			this.label4.HyperLink = null;
			this.label4.Left = 1.3F;
			this.label4.Name = "label4";
			this.label4.Style = "font-family: PMingLiU";
			this.label4.Text = "戶號";
			this.label4.Top = 0.6850001F;
			this.label4.Width = 0.8F;
			// 
			// label5
			// 
			this.label5.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label5.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label5.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label5.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label5.Height = 0.2F;
			this.label5.HyperLink = null;
			this.label5.Left = 2.1F;
			this.label5.Name = "label5";
			this.label5.Style = "font-family: PMingLiU";
			this.label5.Text = "戶名";
			this.label5.Top = 0.6850001F;
			this.label5.Width = 1F;
			// 
			// label6
			// 
			this.label6.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label6.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label6.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label6.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label6.Height = 0.2F;
			this.label6.HyperLink = null;
			this.label6.Left = 3.1F;
			this.label6.Name = "label6";
			this.label6.Style = "font-family: PMingLiU; text-align: center";
			this.label6.Text = "房號及單號";
			this.label6.Top = 0.6850001F;
			this.label6.Width = 0.8F;
			// 
			// label7
			// 
			this.label7.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label7.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label7.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label7.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label7.Height = 0.2F;
			this.label7.HyperLink = null;
			this.label7.Left = 3.9F;
			this.label7.Name = "label7";
			this.label7.Style = "font-family: PMingLiU; text-align: center";
			this.label7.Text = "類型";
			this.label7.Top = 0.6850001F;
			this.label7.Width = 0.8F;
			// 
			// label8
			// 
			this.label8.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label8.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label8.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label8.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label8.Height = 0.2F;
			this.label8.HyperLink = null;
			this.label8.Left = 4.7F;
			this.label8.Name = "label8";
			this.label8.Style = "font-family: PMingLiU; text-align: center";
			this.label8.Text = "IN OUT";
			this.label8.Top = 0.6850001F;
			this.label8.Width = 0.8F;
			// 
			// label9
			// 
			this.label9.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label9.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label9.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label9.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label9.Height = 0.2F;
			this.label9.HyperLink = null;
			this.label9.Left = 5.5F;
			this.label9.Name = "label9";
			this.label9.Style = "font-family: PMingLiU";
			this.label9.Text = "備註";
			this.label9.Top = 0.6850001F;
			this.label9.Width = 1.6F;
			// 
			// label10
			// 
			this.label10.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label10.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label10.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label10.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label10.Height = 0.2F;
			this.label10.HyperLink = null;
			this.label10.Left = 7.1F;
			this.label10.Name = "label10";
			this.label10.Style = "font-family: PMingLiU; text-align: center";
			this.label10.Text = "定時間 / 取時間";
			this.label10.Top = 0.6850001F;
			this.label10.Width = 1.2F;
			// 
			// label11
			// 
			this.label11.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label11.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label11.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label11.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label11.Height = 0.2F;
			this.label11.HyperLink = null;
			this.label11.Left = 8.3F;
			this.label11.Name = "label11";
			this.label11.Style = "font-family: PMingLiU; text-align: center";
			this.label11.Text = "經手人";
			this.label11.Top = 0.6850001F;
			this.label11.Width = 0.8F;
			// 
			// label12
			// 
			this.label12.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label12.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label12.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label12.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
			this.label12.Height = 0.2F;
			this.label12.HyperLink = null;
			this.label12.Left = 9.1F;
			this.label12.Name = "label12";
			this.label12.Style = "font-family: PMingLiU; text-align: center";
			this.label12.Text = "人客簽名";
			this.label12.Top = 0.6850001F;
			this.label12.Width = 0.8999996F;
			// 
			// detail
			// 
			this.detail.ColumnSpacing = 0F;
			this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.tbRowId,
            this.textBox2,
            this.textBox3,
            this.textBox4,
            this.textBox5,
            this.textBox6,
            this.textBox7,
            this.textBox8,
            this.textBox9,
            this.textBox10,
            this.textBox11,
            this.line1,
            this.line2,
            this.line3,
            this.line4,
            this.line5,
            this.line6,
            this.line7,
            this.line8,
            this.line9,
            this.line10,
            this.line11,
            this.line12,
            this.line13});
			this.detail.Height = 0.1979167F;
			this.detail.KeepTogether = true;
			this.detail.Name = "detail";
			this.detail.Format += new System.EventHandler(this.detail_Format);
			// 
			// tbRowId
			// 
			this.tbRowId.Height = 0.2F;
			this.tbRowId.Left = 0F;
			this.tbRowId.Name = "tbRowId";
			this.tbRowId.Style = "font-family: PMingLiU";
			this.tbRowId.Text = "rowid";
			this.tbRowId.Top = 0F;
			this.tbRowId.Width = 0.5F;
			// 
			// textBox2
			// 
			this.textBox2.DataField = "wAmount";
			this.textBox2.Height = 0.2F;
			this.textBox2.Left = 0.5F;
			this.textBox2.Name = "textBox2";
			this.textBox2.OutputFormat = "N0";
			this.textBox2.Style = "font-family: PMingLiU; text-align: right";
			this.textBox2.Text = "wAmount";
			this.textBox2.Top = 0F;
			this.textBox2.Width = 0.8000001F;
			// 
			// textBox3
			// 
			this.textBox3.DataField = "wAgentCode";
			this.textBox3.Height = 0.2F;
			this.textBox3.Left = 1.3F;
			this.textBox3.Name = "textBox3";
			this.textBox3.Style = "font-family: PMingLiU";
			this.textBox3.Text = "wAgentCode";
			this.textBox3.Top = 0F;
			this.textBox3.Width = 0.8F;
			// 
			// textBox4
			// 
			this.textBox4.DataField = "wAgentCName";
			this.textBox4.Height = 0.2F;
			this.textBox4.Left = 2.1F;
			this.textBox4.Name = "textBox4";
			this.textBox4.Style = "font-family: PMingLiU";
			this.textBox4.Text = "wAgentCName";
			this.textBox4.Top = 0F;
			this.textBox4.Width = 1F;
			// 
			// textBox5
			// 
			this.textBox5.DataField = "=wRoomNo+\",\"+wVoucherNo";
			this.textBox5.Height = 0.2F;
			this.textBox5.Left = 3.1F;
			this.textBox5.Name = "textBox5";
			this.textBox5.Style = "font-family: PMingLiU; text-align: center";
			this.textBox5.Text = "[wRoomNo],[wVoucherNo]";
			this.textBox5.Top = 0F;
			this.textBox5.Width = 0.7999997F;
			// 
			// textBox6
			// 
			this.textBox6.DataField = "wRoomTypeCName";
			this.textBox6.Height = 0.2F;
			this.textBox6.Left = 3.9F;
			this.textBox6.Name = "textBox6";
			this.textBox6.Style = "font-family: PMingLiU; text-align: center";
			this.textBox6.Text = "wRoomTypeCName";
			this.textBox6.Top = 0F;
			this.textBox6.Width = 0.8000002F;
			// 
			// textBox7
			// 
			this.textBox7.DataField = "=\"10 - 10\\r\" + wRoomDeptDt";
			this.textBox7.Height = 0.2F;
			this.textBox7.Left = 4.7F;
			this.textBox7.Name = "textBox7";
			this.textBox7.Style = "font-family: PMingLiU; text-align: center";
			this.textBox7.Text = "wRoomDeptDt";
			this.textBox7.Top = 0F;
			this.textBox7.Width = 0.8F;
			// 
			// textBox8
			// 
			this.textBox8.DataField = "wRemark";
			this.textBox8.Height = 0.2F;
			this.textBox8.Left = 5.5F;
			this.textBox8.Name = "textBox8";
			this.textBox8.Style = "font-family: PMingLiU";
			this.textBox8.Text = "wRemark";
			this.textBox8.Top = 0F;
			this.textBox8.Width = 1.6F;
			// 
			// textBox9
			// 
			this.textBox9.DataField = "wRoomBookDt";
			this.textBox9.Height = 0.2F;
			this.textBox9.Left = 7.1F;
			this.textBox9.Name = "textBox9";
			this.textBox9.Style = "font-family: PMingLiU; text-align: center";
			this.textBox9.Text = "wRoomBookDt";
			this.textBox9.Top = 0F;
			this.textBox9.Width = 1.2F;
			// 
			// textBox10
			// 
			this.textBox10.DataField = "wUpdByCName";
			this.textBox10.Height = 0.2F;
			this.textBox10.Left = 8.299999F;
			this.textBox10.Name = "textBox10";
			this.textBox10.Style = "font-family: PMingLiU; text-align: center";
			this.textBox10.Text = "wUpdByCName";
			this.textBox10.Top = 0F;
			this.textBox10.Width = 0.8000016F;
			// 
			// textBox11
			// 
			this.textBox11.Height = 0.2F;
			this.textBox11.Left = 9.1F;
			this.textBox11.Name = "textBox11";
			this.textBox11.Text = null;
			this.textBox11.Top = 0F;
			this.textBox11.Width = 0.8999996F;
			// 
			// line1
			// 
			this.line1.AnchorBottom = true;
			this.line1.Height = 0.2F;
			this.line1.Left = 0F;
			this.line1.LineWeight = 1F;
			this.line1.Name = "line1";
			this.line1.Top = 0F;
			this.line1.Width = 0F;
			this.line1.X1 = 0F;
			this.line1.X2 = 0F;
			this.line1.Y1 = 0F;
			this.line1.Y2 = 0.2F;
			// 
			// line2
			// 
			this.line2.AnchorBottom = true;
			this.line2.Height = 0.2F;
			this.line2.Left = 0.5F;
			this.line2.LineWeight = 1F;
			this.line2.Name = "line2";
			this.line2.Top = 0F;
			this.line2.Width = 0F;
			this.line2.X1 = 0.5F;
			this.line2.X2 = 0.5F;
			this.line2.Y1 = 0F;
			this.line2.Y2 = 0.2F;
			// 
			// line3
			// 
			this.line3.AnchorBottom = true;
			this.line3.Height = 0.2F;
			this.line3.Left = 1.3F;
			this.line3.LineWeight = 1F;
			this.line3.Name = "line3";
			this.line3.Top = 0F;
			this.line3.Width = 0F;
			this.line3.X1 = 1.3F;
			this.line3.X2 = 1.3F;
			this.line3.Y1 = 0F;
			this.line3.Y2 = 0.2F;
			// 
			// line4
			// 
			this.line4.AnchorBottom = true;
			this.line4.Height = 0.2F;
			this.line4.Left = 2.1F;
			this.line4.LineWeight = 1F;
			this.line4.Name = "line4";
			this.line4.Top = 0F;
			this.line4.Width = 0F;
			this.line4.X1 = 2.1F;
			this.line4.X2 = 2.1F;
			this.line4.Y1 = 0F;
			this.line4.Y2 = 0.2F;
			// 
			// line5
			// 
			this.line5.AnchorBottom = true;
			this.line5.Height = 0.2F;
			this.line5.Left = 3.1F;
			this.line5.LineWeight = 1F;
			this.line5.Name = "line5";
			this.line5.Top = 0F;
			this.line5.Width = 0F;
			this.line5.X1 = 3.1F;
			this.line5.X2 = 3.1F;
			this.line5.Y1 = 0F;
			this.line5.Y2 = 0.2F;
			// 
			// line6
			// 
			this.line6.AnchorBottom = true;
			this.line6.Height = 0.2F;
			this.line6.Left = 3.9F;
			this.line6.LineWeight = 1F;
			this.line6.Name = "line6";
			this.line6.Top = 0F;
			this.line6.Width = 0F;
			this.line6.X1 = 3.9F;
			this.line6.X2 = 3.9F;
			this.line6.Y1 = 0F;
			this.line6.Y2 = 0.2F;
			// 
			// line7
			// 
			this.line7.AnchorBottom = true;
			this.line7.Height = 0.2F;
			this.line7.Left = 4.700001F;
			this.line7.LineWeight = 1F;
			this.line7.Name = "line7";
			this.line7.Top = 0F;
			this.line7.Width = 0F;
			this.line7.X1 = 4.700001F;
			this.line7.X2 = 4.700001F;
			this.line7.Y1 = 0F;
			this.line7.Y2 = 0.2F;
			// 
			// line8
			// 
			this.line8.AnchorBottom = true;
			this.line8.Height = 0.2F;
			this.line8.Left = 5.5F;
			this.line8.LineWeight = 1F;
			this.line8.Name = "line8";
			this.line8.Top = 0F;
			this.line8.Width = 0F;
			this.line8.X1 = 5.5F;
			this.line8.X2 = 5.5F;
			this.line8.Y1 = 0F;
			this.line8.Y2 = 0.2F;
			// 
			// line9
			// 
			this.line9.AnchorBottom = true;
			this.line9.Height = 0.2F;
			this.line9.Left = 7.1F;
			this.line9.LineWeight = 1F;
			this.line9.Name = "line9";
			this.line9.Top = 0F;
			this.line9.Width = 0F;
			this.line9.X1 = 7.1F;
			this.line9.X2 = 7.1F;
			this.line9.Y1 = 0F;
			this.line9.Y2 = 0.2F;
			// 
			// line10
			// 
			this.line10.AnchorBottom = true;
			this.line10.Height = 0.2F;
			this.line10.Left = 8.3F;
			this.line10.LineWeight = 1F;
			this.line10.Name = "line10";
			this.line10.Top = 0F;
			this.line10.Width = 0F;
			this.line10.X1 = 8.3F;
			this.line10.X2 = 8.3F;
			this.line10.Y1 = 0F;
			this.line10.Y2 = 0.2F;
			// 
			// line11
			// 
			this.line11.AnchorBottom = true;
			this.line11.Height = 0.2F;
			this.line11.Left = 9.1F;
			this.line11.LineWeight = 1F;
			this.line11.Name = "line11";
			this.line11.Top = 0F;
			this.line11.Width = 0F;
			this.line11.X1 = 9.1F;
			this.line11.X2 = 9.1F;
			this.line11.Y1 = 0F;
			this.line11.Y2 = 0.2F;
			// 
			// line12
			// 
			this.line12.AnchorBottom = true;
			this.line12.Height = 0.2F;
			this.line12.Left = 10F;
			this.line12.LineWeight = 1F;
			this.line12.Name = "line12";
			this.line12.Top = 0F;
			this.line12.Width = 0F;
			this.line12.X1 = 10F;
			this.line12.X2 = 10F;
			this.line12.Y1 = 0F;
			this.line12.Y2 = 0.2F;
			// 
			// line13
			// 
			this.line13.AnchorBottom = true;
			this.line13.Height = 0F;
			this.line13.Left = 0F;
			this.line13.LineWeight = 1F;
			this.line13.Name = "line13";
			this.line13.Top = 0.2F;
			this.line13.Width = 10F;
			this.line13.X1 = 0F;
			this.line13.X2 = 10F;
			this.line13.Y1 = 0.2F;
			this.line13.Y2 = 0.2F;
			// 
			// pageFooter
			// 
			this.pageFooter.Height = 0.25F;
			this.pageFooter.Name = "pageFooter";
			// 
			// AtRptHotelRoomReserved
			// 
			this.PageSettings.PaperHeight = 11F;
			this.PageSettings.PaperWidth = 8.5F;
			this.PrintWidth = 10F;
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
			((System.ComponentModel.ISupportInitialize)(this.pDate)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.reportInfo1)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label2)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label3)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label4)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label5)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label6)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label7)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label8)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label9)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label10)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label11)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.label12)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.tbRowId)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox3)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox4)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox5)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox6)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox7)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox8)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox9)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox10)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this.textBox11)).EndInit();
			((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.Label label1;
        private DataDynamics.ActiveReports.TextBox pDate;
        private DataDynamics.ActiveReports.ReportInfo reportInfo1;
        private DataDynamics.ActiveReports.Label label2;
        private DataDynamics.ActiveReports.Label label3;
        private DataDynamics.ActiveReports.Label label4;
        private DataDynamics.ActiveReports.Label label5;
        private DataDynamics.ActiveReports.Label label6;
        private DataDynamics.ActiveReports.Label label7;
        private DataDynamics.ActiveReports.Label label8;
        private DataDynamics.ActiveReports.Label label9;
        private DataDynamics.ActiveReports.Label label10;
        private DataDynamics.ActiveReports.Label label11;
        private DataDynamics.ActiveReports.Label label12;
        private DataDynamics.ActiveReports.TextBox tbRowId;
        private DataDynamics.ActiveReports.TextBox textBox2;
        private DataDynamics.ActiveReports.TextBox textBox3;
        private DataDynamics.ActiveReports.TextBox textBox4;
        private DataDynamics.ActiveReports.TextBox textBox5;
        private DataDynamics.ActiveReports.TextBox textBox6;
        private DataDynamics.ActiveReports.TextBox textBox7;
        private DataDynamics.ActiveReports.TextBox textBox8;
        private DataDynamics.ActiveReports.TextBox textBox9;
        private DataDynamics.ActiveReports.TextBox textBox10;
        private DataDynamics.ActiveReports.TextBox textBox11;
        private DataDynamics.ActiveReports.Line line1;
        private DataDynamics.ActiveReports.Line line2;
        private DataDynamics.ActiveReports.Line line3;
        private DataDynamics.ActiveReports.Line line4;
        private DataDynamics.ActiveReports.Line line5;
        private DataDynamics.ActiveReports.Line line6;
        private DataDynamics.ActiveReports.Line line7;
        private DataDynamics.ActiveReports.Line line8;
        private DataDynamics.ActiveReports.Line line9;
        private DataDynamics.ActiveReports.Line line10;
        private DataDynamics.ActiveReports.Line line11;
        private DataDynamics.ActiveReports.Line line12;
        private DataDynamics.ActiveReports.Line line13;
    }
}
