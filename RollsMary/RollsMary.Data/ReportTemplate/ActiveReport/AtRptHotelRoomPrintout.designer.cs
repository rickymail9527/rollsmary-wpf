using RollsMary.Share.Global.Constants;
namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptHotelRoomPrintout.
    /// </summary>
    partial class AtRptHotelRoomPrintout {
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
            this.wPrice = new DataDynamics.ActiveReports.TextBox();
            this.wAgentCode = new DataDynamics.ActiveReports.TextBox();
            this.wAgentCName = new DataDynamics.ActiveReports.TextBox();
            this.wCustName = new DataDynamics.ActiveReports.TextBox();
            this.wRoomNo = new DataDynamics.ActiveReports.TextBox();
            this.wVoucherNo = new DataDynamics.ActiveReports.TextBox();
            this.wRoomTypeCName = new DataDynamics.ActiveReports.TextBox();
            this.wRoomCheckInDt = new DataDynamics.ActiveReports.TextBox();
            this.wRoomDeptDt = new DataDynamics.ActiveReports.TextBox();
            this.wRoomBookDt = new DataDynamics.ActiveReports.TextBox();
            this.wUpdCName = new DataDynamics.ActiveReports.TextBox();
            this.wRemark = new DataDynamics.ActiveReports.TextBox();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            ((System.ComponentModel.ISupportInitialize)(this.wPrice)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCustName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomNo)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wVoucherNo)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomTypeCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomCheckInDt)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomDeptDt)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomBookDt)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUpdCName)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRemark)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Height = 0.875F;
            this.pageHeader.Name = "pageHeader";
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.wPrice,
            this.wAgentCode,
            this.wAgentCName,
            this.wCustName,
            this.wRoomNo,
            this.wVoucherNo,
            this.wRoomTypeCName,
            this.wRoomCheckInDt,
            this.wRoomDeptDt,
            this.wRoomBookDt,
            this.wUpdCName,
            this.wRemark});
            this.detail.Height = 0.50625F;
            this.detail.Name = "detail";
            // 
            // wPrice
            // 
            this.wPrice.DataField = "wPrice";
            this.wPrice.Height = 0.2F;
            this.wPrice.Left = 0.5F;
            this.wPrice.Name = "wPrice";
            this.wPrice.OutputFormat = ConstantString.STR_AMT_FORMAT;
            this.wPrice.Style = "font-family: PMingLiU; font-size: 11.25pt; text-align: center; vertical-align: mi" +
    "ddle; ddo-char-set: 0";
            this.wPrice.Text = "wPrice";
            this.wPrice.Top = 0.17F;
            this.wPrice.Width = 0.625F;
            // 
            // wAgentCode
            // 
            this.wAgentCode.DataField = "wAgentCode";
            this.wAgentCode.Height = 0.2F;
            this.wAgentCode.Left = 1.125F;
            this.wAgentCode.Name = "wAgentCode";
            this.wAgentCode.OutputFormat = "";
            this.wAgentCode.Style = "font-size: 11pt; text-align: center; vertical-align: middle";
            this.wAgentCode.Text = "wAgentCode";
            this.wAgentCode.Top = 0.17F;
            this.wAgentCode.Width = 0.5000001F;
            // 
            // wAgentCName
            // 
            this.wAgentCName.DataField = "wAgentCName";
            this.wAgentCName.Height = 0.2F;
            this.wAgentCName.Left = 1.677F;
            this.wAgentCName.Name = "wAgentCName";
            this.wAgentCName.OutputFormat = "";
            this.wAgentCName.Style = "font-size: 11pt; vertical-align: middle";
            this.wAgentCName.Text = "wAgentCName";
            this.wAgentCName.Top = 0.04F;
            this.wAgentCName.Width = 1.26F;
            // 
            // wCustName
            // 
            this.wCustName.DataField = "wCustName";
            this.wCustName.Height = 0.2F;
            this.wCustName.Left = 1.677F;
            this.wCustName.Name = "wCustName";
            this.wCustName.OutputFormat = "";
            this.wCustName.Style = "font-size: 11pt; vertical-align: middle";
            this.wCustName.Text = "wCustName";
            this.wCustName.Top = 0.302F;
            this.wCustName.Width = 1.26F;
            // 
            // wRoomNo
            // 
            this.wRoomNo.DataField = "wRoomNo";
            this.wRoomNo.Height = 0.2F;
            this.wRoomNo.Left = 2.9375F;
            this.wRoomNo.Name = "wRoomNo";
            this.wRoomNo.OutputFormat = "";
            this.wRoomNo.Style = "font-size: 11pt; text-align: center; vertical-align: middle";
            this.wRoomNo.Text = "wRoomNo";
            this.wRoomNo.Top = 0.04F;
            this.wRoomNo.Width = 0.8125002F;
            // 
            // wVoucherNo
            // 
            this.wVoucherNo.DataField = "wVoucherNo";
            this.wVoucherNo.Height = 0.2F;
            this.wVoucherNo.Left = 2.9375F;
            this.wVoucherNo.Name = "wVoucherNo";
            this.wVoucherNo.OutputFormat = "";
            this.wVoucherNo.Style = "font-size: 11pt; text-align: center; vertical-align: middle";
            this.wVoucherNo.Text = "wVoucherNo";
            this.wVoucherNo.Top = 0.302F;
            this.wVoucherNo.Width = 0.8125002F;
            // 
            // wRoomTypeCName
            // 
            this.wRoomTypeCName.DataField = "wRoomTypeCName";
            this.wRoomTypeCName.Height = 0.2F;
            this.wRoomTypeCName.Left = 3.75F;
            this.wRoomTypeCName.Name = "wRoomTypeCName";
            this.wRoomTypeCName.OutputFormat = "";
            this.wRoomTypeCName.Style = "font-size: 9pt; text-align: center; vertical-align: middle; ddo-char-set: 0";
            this.wRoomTypeCName.Text = "wRoomTypeCName";
            this.wRoomTypeCName.Top = 0.172F;
            this.wRoomTypeCName.Width = 0.4690003F;
            // 
            // wRoomCheckInDt
            // 
            this.wRoomCheckInDt.DataField = "wRoomCheckInDt";
            this.wRoomCheckInDt.Height = 0.2F;
            this.wRoomCheckInDt.Left = 4.21875F;
            this.wRoomCheckInDt.Name = "wRoomCheckInDt";
            this.wRoomCheckInDt.OutputFormat = "MM-dd";
            this.wRoomCheckInDt.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 0, 1, 0);
            this.wRoomCheckInDt.Style = "font-family: Arial; font-size: 11pt; text-align: center; vertical-align: middle";
            this.wRoomCheckInDt.Text = "wRoomCheckInDt";
            this.wRoomCheckInDt.Top = 0.04F;
            this.wRoomCheckInDt.Width = 0.5002503F;
            // 
            // wRoomDeptDt
            // 
            this.wRoomDeptDt.DataField = "wRoomDeptDt";
            this.wRoomDeptDt.Height = 0.2F;
            this.wRoomDeptDt.Left = 4.219F;
            this.wRoomDeptDt.Name = "wRoomDeptDt";
            this.wRoomDeptDt.OutputFormat = "MM-dd";
            this.wRoomDeptDt.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 0, 1, 0);
            this.wRoomDeptDt.Style = "font-family: Arial; font-size: 11pt; text-align: center; vertical-align: middle";
            this.wRoomDeptDt.Text = "wRoomDeptDt";
            this.wRoomDeptDt.Top = 0.302F;
            this.wRoomDeptDt.Width = 0.5000004F;
            // 
            // wRoomBookDt
            // 
            this.wRoomBookDt.DataField = "wRoomBookDt";
            this.wRoomBookDt.Height = 0.2F;
            this.wRoomBookDt.Left = 6.375F;
            this.wRoomBookDt.Name = "wRoomBookDt";
            this.wRoomBookDt.OutputFormat = "HH:mm";
            this.wRoomBookDt.Padding = new DataDynamics.ActiveReports.PaddingEx(0, 0, 1, 0);
            this.wRoomBookDt.Style = "font-family: Arial; font-size: 11pt; text-align: center; vertical-align: middle";
            this.wRoomBookDt.Text = "wRoomBookDt";
            this.wRoomBookDt.Top = 0.04F;
            this.wRoomBookDt.Width = 0.5000002F;
            // 
            // wUpdCName
            // 
            this.wUpdCName.DataField = "wUpdCName";
            this.wUpdCName.Height = 0.2F;
            this.wUpdCName.Left = 6.917F;
            this.wUpdCName.Name = "wUpdCName";
            this.wUpdCName.OutputFormat = "";
            this.wUpdCName.Style = "font-size: 9pt; vertical-align: middle; ddo-char-set: 0";
            this.wUpdCName.Text = "wUpdCName";
            this.wUpdCName.Top = 0.14F;
            this.wUpdCName.Width = 0.4109998F;
            // 
            // wRemark
            // 
            this.wRemark.DataField = "wRemark";
            this.wRemark.Height = 0.2F;
            this.wRemark.Left = 4.771F;
            this.wRemark.Name = "wRemark";
            this.wRemark.OutputFormat = "";
            this.wRemark.Style = "font-size: 9pt; vertical-align: middle; ddo-char-set: 0";
            this.wRemark.Text = "wRemark";
            this.wRemark.Top = 0.04F;
            this.wRemark.Width = 1.604F;
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // AtRptHotelRoomPrintout
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 7.984667F;
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.pageFooter);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.wPrice)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCode)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wAgentCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wCustName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomNo)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wVoucherNo)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomTypeCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomCheckInDt)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomDeptDt)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRoomBookDt)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wUpdCName)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.wRemark)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.TextBox wPrice;
        private DataDynamics.ActiveReports.TextBox wAgentCode;
        private DataDynamics.ActiveReports.TextBox wAgentCName;
        private DataDynamics.ActiveReports.TextBox wCustName;
        private DataDynamics.ActiveReports.TextBox wRoomNo;
        private DataDynamics.ActiveReports.TextBox wVoucherNo;
        private DataDynamics.ActiveReports.TextBox wRoomTypeCName;
        private DataDynamics.ActiveReports.TextBox wRoomCheckInDt;
        private DataDynamics.ActiveReports.TextBox wRoomDeptDt;
        private DataDynamics.ActiveReports.TextBox wRoomBookDt;
        private DataDynamics.ActiveReports.TextBox wUpdCName;
        private DataDynamics.ActiveReports.TextBox wRemark;
    }
}
