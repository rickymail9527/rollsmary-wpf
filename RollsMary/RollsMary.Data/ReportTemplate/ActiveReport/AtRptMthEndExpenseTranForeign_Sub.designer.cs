using RollsMary.Share.Global.Constants;
namespace RollsMary.Data.ReportTemplate.ActiveReport
{
    /// <summary>
    /// Summary description for AtRptCounterBalSettle_Sub.
    /// </summary>
    partial class AtRptMthEndExpenseTranForeign_Sub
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
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.textBox10 = new DataDynamics.ActiveReports.TextBox();
            this.tbOverSpentExp = new DataDynamics.ActiveReports.TextBox();
            this.tbExpiredExp = new DataDynamics.ActiveReports.TextBox();
            this.tbAmtShouldPaid = new DataDynamics.ActiveReports.TextBox();
            this.tbBonusPoint = new DataDynamics.ActiveReports.TextBox();
            this.tbBFBonusPoint = new DataDynamics.ActiveReports.TextBox();
            this.tbBonusPointThisMth = new DataDynamics.ActiveReports.TextBox();
            this.tbTotBonusPoint = new DataDynamics.ActiveReports.TextBox();
            this.tbExpSum = new DataDynamics.ActiveReports.TextBox();
            this.textBox32 = new DataDynamics.ActiveReports.TextBox();
            this.textBox33 = new DataDynamics.ActiveReports.TextBox();
            this.textBox34 = new DataDynamics.ActiveReports.TextBox();
            this.textBox36 = new DataDynamics.ActiveReports.TextBox();
            this.textBox40 = new DataDynamics.ActiveReports.TextBox();
            this.textBox41 = new DataDynamics.ActiveReports.TextBox();
            this.textBox42 = new DataDynamics.ActiveReports.TextBox();
            this.tbCardExp = new DataDynamics.ActiveReports.TextBox();
            this.tbTotExp = new DataDynamics.ActiveReports.TextBox();
            this.tbBonusPointBal = new DataDynamics.ActiveReports.TextBox();
            this.tbDueDate = new DataDynamics.ActiveReports.TextBox();
            this.textBox53 = new DataDynamics.ActiveReports.TextBox();
            this.textBox54 = new DataDynamics.ActiveReports.TextBox();
            this.textBox55 = new DataDynamics.ActiveReports.TextBox();
            this.textBox56 = new DataDynamics.ActiveReports.TextBox();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOverSpentExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExpiredExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAmtShouldPaid)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbBonusPoint)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbBFBonusPoint)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbBonusPointThisMth)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotBonusPoint)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExpSum)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox32)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox33)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox34)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox36)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox40)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox41)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox42)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCardExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbBonusPointBal)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbDueDate)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox53)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox54)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox55)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox56)).BeginInit();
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
            this.detail.Height = 0F;
            this.detail.Name = "detail";
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.textBox10,
            this.tbOverSpentExp,
            this.tbExpiredExp,
            this.tbAmtShouldPaid,
            this.tbBonusPoint,
            this.tbBFBonusPoint,
            this.tbBonusPointThisMth,
            this.tbTotBonusPoint,
            this.tbExpSum,
            this.textBox32,
            this.textBox33,
            this.textBox34,
            this.textBox36,
            this.textBox40,
            this.textBox41,
            this.textBox42,
            this.tbCardExp,
            this.tbTotExp,
            this.tbBonusPointBal,
            this.tbDueDate,
            this.textBox53,
            this.textBox54,
            this.textBox55,
            this.textBox56});
            this.reportHeader1.Height = 2.447917F;
            this.reportHeader1.Name = "reportHeader1";
            this.reportHeader1.Format += new System.EventHandler(this.reportHeader1_Format);
            // 
            // textBox10
            // 
            this.textBox10.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox10.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox10.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox10.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox10.DataField = "wPointShare";
            this.textBox10.Height = 0.2F;
            this.textBox10.Left = 1.25F;
            this.textBox10.Name = "textBox10";
            this.textBox10.OutputFormat = "#,##0.####";
            this.textBox10.Style = "text-align: center; vertical-align: middle";
            this.textBox10.Text = null;
            this.textBox10.Top = 1F;
            this.textBox10.Width = 1.209F;
            // 
            // tbOverSpentExp
            // 
            this.tbOverSpentExp.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbOverSpentExp.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbOverSpentExp.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbOverSpentExp.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbOverSpentExp.Height = 0.2F;
            this.tbOverSpentExp.Left = 0F;
            this.tbOverSpentExp.Name = "tbOverSpentExp";
            this.tbOverSpentExp.Style = "background-color: LightGrey; font-family: PMingLiU; text-align: center";
            this.tbOverSpentExp.Text = "超額消費";
            this.tbOverSpentExp.Top = 0F;
            this.tbOverSpentExp.Width = 1.25F;
            // 
            // tbExpiredExp
            // 
            this.tbExpiredExp.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbExpiredExp.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbExpiredExp.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbExpiredExp.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbExpiredExp.Height = 0.2F;
            this.tbExpiredExp.Left = 0F;
            this.tbExpiredExp.Name = "tbExpiredExp";
            this.tbExpiredExp.Style = "background-color: LightGrey; font-family: PMingLiU; text-align: center";
            this.tbExpiredExp.Text = "過期消費";
            this.tbExpiredExp.Top = 0.2F;
            this.tbExpiredExp.Width = 1.25F;
            // 
            // tbAmtShouldPaid
            // 
            this.tbAmtShouldPaid.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbAmtShouldPaid.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbAmtShouldPaid.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbAmtShouldPaid.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbAmtShouldPaid.Height = 0.2F;
            this.tbAmtShouldPaid.Left = 0F;
            this.tbAmtShouldPaid.Name = "tbAmtShouldPaid";
            this.tbAmtShouldPaid.Style = "font-family: PMingLiU; font-size: 9.75pt; font-weight: bold; text-align: center; " +
    "ddo-char-set: 0";
            this.tbAmtShouldPaid.Text = "總應付金額";
            this.tbAmtShouldPaid.Top = 0.4000001F;
            this.tbAmtShouldPaid.Width = 1.25F;
            // 
            // tbBonusPoint
            // 
            this.tbBonusPoint.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPoint.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPoint.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPoint.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPoint.Height = 0.2F;
            this.tbBonusPoint.Left = 0F;
            this.tbBonusPoint.Name = "tbBonusPoint";
            this.tbBonusPoint.Style = "background-color: LightGrey; font-family: PMingLiU; text-align: center";
            this.tbBonusPoint.Text = "贈送積分";
            this.tbBonusPoint.Top = 0.5999999F;
            this.tbBonusPoint.Width = 1.25F;
            // 
            // tbBFBonusPoint
            // 
            this.tbBFBonusPoint.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBFBonusPoint.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBFBonusPoint.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBFBonusPoint.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBFBonusPoint.Height = 0.2F;
            this.tbBFBonusPoint.Left = 0F;
            this.tbBFBonusPoint.Name = "tbBFBonusPoint";
            this.tbBFBonusPoint.Style = "background-color: LightGrey; font-family: PMingLiU; text-align: center";
            this.tbBFBonusPoint.Text = "前累積積分";
            this.tbBFBonusPoint.Top = 0.8F;
            this.tbBFBonusPoint.Width = 1.25F;
            // 
            // tbBonusPointThisMth
            // 
            this.tbBonusPointThisMth.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPointThisMth.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPointThisMth.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPointThisMth.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPointThisMth.Height = 0.2F;
            this.tbBonusPointThisMth.Left = 0F;
            this.tbBonusPointThisMth.Name = "tbBonusPointThisMth";
            this.tbBonusPointThisMth.Style = "background-color: LightGrey; font-family: PMingLiU; text-align: center";
            this.tbBonusPointThisMth.Text = "當月積分";
            this.tbBonusPointThisMth.Top = 1F;
            this.tbBonusPointThisMth.Width = 1.25F;
            // 
            // tbTotBonusPoint
            // 
            this.tbTotBonusPoint.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTotBonusPoint.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTotBonusPoint.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTotBonusPoint.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTotBonusPoint.Height = 0.2F;
            this.tbTotBonusPoint.Left = 0F;
            this.tbTotBonusPoint.Name = "tbTotBonusPoint";
            this.tbTotBonusPoint.Style = "font-family: PMingLiU; font-size: 9.75pt; font-weight: bold; text-align: center; " +
    "ddo-char-set: 0";
            this.tbTotBonusPoint.Text = "總積分數";
            this.tbTotBonusPoint.Top = 1.2F;
            this.tbTotBonusPoint.Width = 1.25F;
            // 
            // tbExpSum
            // 
            this.tbExpSum.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbExpSum.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbExpSum.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbExpSum.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbExpSum.Height = 0.2F;
            this.tbExpSum.Left = 7.105424E-15F;
            this.tbExpSum.Name = "tbExpSum";
            this.tbExpSum.Style = "background-color: LightGrey; font-family: PMingLiU; text-align: center";
            this.tbExpSum.Text = "消費總數";
            this.tbExpSum.Top = 1.4F;
            this.tbExpSum.Width = 1.25F;
            // 
            // textBox32
            // 
            this.textBox32.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox32.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox32.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox32.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox32.DataField = "= wBalExpenseShare + wBalExpenseNonShare + wBalCardExpense";
            this.textBox32.Height = 0.2F;
            this.textBox32.Left = 1.25F;
            this.textBox32.Name = "textBox32";
            this.textBox32.OutputFormat = "#,##0.####";
            this.textBox32.Style = "text-align: center; vertical-align: middle";
            this.textBox32.Text = null;
            this.textBox32.Top = 0F;
            this.textBox32.Width = 1.209F;
            // 
            // textBox33
            // 
            this.textBox33.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox33.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox33.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox33.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox33.DataField = "wTtlBFExpense";
            this.textBox33.Height = 0.2F;
            this.textBox33.Left = 1.25F;
            this.textBox33.Name = "textBox33";
            this.textBox33.OutputFormat = "#,##0.####";
            this.textBox33.Style = "text-align: center; vertical-align: middle";
            this.textBox33.Text = null;
            this.textBox33.Top = 0.2F;
            this.textBox33.Width = 1.209F;
            // 
            // textBox34
            // 
            this.textBox34.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox34.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox34.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox34.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox34.DataField = "wTtlPayExpense";
            this.textBox34.Height = 0.2F;
            this.textBox34.Left = 1.25F;
            this.textBox34.Name = "textBox34";
            this.textBox34.OutputFormat = "#,##0.####";
            this.textBox34.Style = "text-align: center; vertical-align: middle";
            this.textBox34.Text = null;
            this.textBox34.Top = 0.4000001F;
            this.textBox34.Width = 1.209F;
            // 
            // textBox36
            // 
            this.textBox36.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox36.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox36.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox36.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox36.DataField = "wBonusPoint";
            this.textBox36.Height = 0.2F;
            this.textBox36.Left = 1.25F;
            this.textBox36.Name = "textBox36";
            this.textBox36.OutputFormat = "#,##0.####";
            this.textBox36.Style = "text-align: center; vertical-align: middle";
            this.textBox36.Text = null;
            this.textBox36.Top = 0.5999999F;
            this.textBox36.Width = 1.209F;
            // 
            // textBox40
            // 
            this.textBox40.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox40.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox40.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox40.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox40.DataField = "wBFPointShare";
            this.textBox40.Height = 0.2F;
            this.textBox40.Left = 1.25F;
            this.textBox40.Name = "textBox40";
            this.textBox40.OutputFormat = "#,##0.####";
            this.textBox40.Style = "text-align: center; vertical-align: middle";
            this.textBox40.Text = null;
            this.textBox40.Top = 0.8F;
            this.textBox40.Width = 1.209F;
            // 
            // textBox41
            // 
            this.textBox41.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox41.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox41.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox41.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox41.DataField = "wTtlPointShare";
            this.textBox41.Height = 0.2F;
            this.textBox41.Left = 1.25F;
            this.textBox41.Name = "textBox41";
            this.textBox41.OutputFormat = "#,##0.####";
            this.textBox41.Style = "text-align: center; vertical-align: middle";
            this.textBox41.Text = null;
            this.textBox41.Top = 1.2F;
            this.textBox41.Width = 1.209F;
            // 
            // textBox42
            // 
            this.textBox42.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox42.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox42.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox42.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox42.DataField = "wExpenseShare";
            this.textBox42.Height = 0.2F;
            this.textBox42.Left = 1.25F;
            this.textBox42.Name = "textBox42";
            this.textBox42.OutputFormat = "#,##0.####";
            this.textBox42.Style = "text-align: center; vertical-align: middle";
            this.textBox42.Text = null;
            this.textBox42.Top = 1.4F;
            this.textBox42.Width = 1.209F;
            // 
            // tbCardExp
            // 
            this.tbCardExp.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbCardExp.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbCardExp.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbCardExp.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbCardExp.Height = 0.2F;
            this.tbCardExp.Left = 0F;
            this.tbCardExp.Name = "tbCardExp";
            this.tbCardExp.Style = "background-color: LightGrey; font-family: PMingLiU; text-align: center";
            this.tbCardExp.Text = "卡消費";
            this.tbCardExp.Top = 1.6F;
            this.tbCardExp.Width = 1.25F;
            // 
            // tbTotExp
            // 
            this.tbTotExp.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTotExp.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTotExp.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTotExp.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTotExp.Height = 0.2F;
            this.tbTotExp.Left = 0F;
            this.tbTotExp.Name = "tbTotExp";
            this.tbTotExp.Style = "background-color: LightGrey; font-family: PMingLiU; text-align: center";
            this.tbTotExp.Text = "總消費";
            this.tbTotExp.Top = 1.8F;
            this.tbTotExp.Width = 1.25F;
            // 
            // tbBonusPointBal
            // 
            this.tbBonusPointBal.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPointBal.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPointBal.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPointBal.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbBonusPointBal.Height = 0.2F;
            this.tbBonusPointBal.Left = 0F;
            this.tbBonusPointBal.Name = "tbBonusPointBal";
            this.tbBonusPointBal.Style = "font-family: PMingLiU; font-size: 9.75pt; font-weight: bold; text-align: center; " +
    "ddo-char-set: 0";
            this.tbBonusPointBal.Text = "積分結餘";
            this.tbBonusPointBal.Top = 2F;
            this.tbBonusPointBal.Width = 1.25F;
            // 
            // tbDueDate
            // 
            this.tbDueDate.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbDueDate.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbDueDate.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbDueDate.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbDueDate.Height = 0.2F;
            this.tbDueDate.Left = 7.105424E-15F;
            this.tbDueDate.Name = "tbDueDate";
            this.tbDueDate.Style = "background-color: LightGrey; font-family: PMingLiU; text-align: center";
            this.tbDueDate.Text = "到期日";
            this.tbDueDate.Top = 2.2F;
            this.tbDueDate.Width = 1.25F;
            // 
            // textBox53
            // 
            this.textBox53.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox53.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox53.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox53.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox53.DataField = "wCardExpense";
            this.textBox53.Height = 0.2F;
            this.textBox53.Left = 1.25F;
            this.textBox53.Name = "textBox53";
            this.textBox53.OutputFormat = "#,##0.####";
            this.textBox53.Style = "text-align: center; vertical-align: middle";
            this.textBox53.Text = null;
            this.textBox53.Top = 1.6F;
            this.textBox53.Width = 1.209F;
            // 
            // textBox54
            // 
            this.textBox54.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox54.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox54.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox54.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox54.DataField = "wTtlExpense";
            this.textBox54.Height = 0.2F;
            this.textBox54.Left = 1.25F;
            this.textBox54.Name = "textBox54";
            this.textBox54.OutputFormat = "#,##0.####";
            this.textBox54.Style = "text-align: center; vertical-align: middle";
            this.textBox54.Text = null;
            this.textBox54.Top = 1.8F;
            this.textBox54.Width = 1.209F;
            // 
            // textBox55
            // 
            this.textBox55.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox55.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox55.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox55.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox55.DataField = "wBalPointShare";
            this.textBox55.Height = 0.2F;
            this.textBox55.Left = 1.25F;
            this.textBox55.Name = "textBox55";
            this.textBox55.OutputFormat = "#,##0.####";
            this.textBox55.Style = "text-align: center; vertical-align: middle";
            this.textBox55.Text = null;
            this.textBox55.Top = 2F;
            this.textBox55.Width = 1.209F;
            // 
            // textBox56
            // 
            this.textBox56.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox56.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox56.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox56.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.textBox56.DataField = "wExpireDate";
            this.textBox56.Height = 0.2F;
            this.textBox56.Left = 1.25F;
            this.textBox56.Name = "textBox56";
            this.textBox56.OutputFormat = "yyyy-MM-dd";
            this.textBox56.Style = "text-align: center; vertical-align: top";
            this.textBox56.Text = null;
            this.textBox56.Top = 2.2F;
            this.textBox56.Width = 1.209F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.Name = "reportFooter1";
            // 
            // AtRptMthEndExpenseTranForeign_Sub
            // 
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 2.489582F;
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
            ((System.ComponentModel.ISupportInitialize)(this.textBox10)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbOverSpentExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExpiredExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAmtShouldPaid)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbBonusPoint)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbBFBonusPoint)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbBonusPointThisMth)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotBonusPoint)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbExpSum)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox32)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox33)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox34)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox36)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox40)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox41)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox42)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCardExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbBonusPointBal)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbDueDate)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox53)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox54)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox55)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox56)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }
        #endregion

        private DataDynamics.ActiveReports.ReportHeader reportHeader1;
        private DataDynamics.ActiveReports.ReportFooter reportFooter1;
        private DataDynamics.ActiveReports.TextBox textBox10;
        private DataDynamics.ActiveReports.TextBox tbOverSpentExp;
        private DataDynamics.ActiveReports.TextBox tbExpiredExp;
        private DataDynamics.ActiveReports.TextBox tbAmtShouldPaid;
        private DataDynamics.ActiveReports.TextBox tbBonusPoint;
        private DataDynamics.ActiveReports.TextBox tbBFBonusPoint;
        private DataDynamics.ActiveReports.TextBox tbBonusPointThisMth;
        private DataDynamics.ActiveReports.TextBox tbTotBonusPoint;
        private DataDynamics.ActiveReports.TextBox tbExpSum;
        private DataDynamics.ActiveReports.TextBox textBox32;
        private DataDynamics.ActiveReports.TextBox textBox33;
        private DataDynamics.ActiveReports.TextBox textBox34;
        private DataDynamics.ActiveReports.TextBox textBox36;
        private DataDynamics.ActiveReports.TextBox textBox40;
        private DataDynamics.ActiveReports.TextBox textBox41;
        private DataDynamics.ActiveReports.TextBox textBox42;
        private DataDynamics.ActiveReports.TextBox tbCardExp;
        private DataDynamics.ActiveReports.TextBox tbTotExp;
        private DataDynamics.ActiveReports.TextBox tbBonusPointBal;
        private DataDynamics.ActiveReports.TextBox tbDueDate;
        private DataDynamics.ActiveReports.TextBox textBox53;
        private DataDynamics.ActiveReports.TextBox textBox54;
        private DataDynamics.ActiveReports.TextBox textBox55;
        private DataDynamics.ActiveReports.TextBox textBox56;
    }
}
