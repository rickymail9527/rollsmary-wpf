namespace RollsMary.Data.ReportTemplate.ActiveReport {
	/// <summary>
	/// Summary description for AtRptSalarySummary_V2.
	/// </summary>
	partial class AtRptSalaryStatement_ExpSum {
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
            DataDynamics.ActiveReports.Chart.ChartArea chartArea3 = new DataDynamics.ActiveReports.Chart.ChartArea();
            DataDynamics.ActiveReports.Chart.Axis axis11 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis12 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis13 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis14 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis15 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Legend legend3 = new DataDynamics.ActiveReports.Chart.Legend();
            DataDynamics.ActiveReports.Chart.Title title9 = new DataDynamics.ActiveReports.Chart.Title();
            DataDynamics.ActiveReports.Chart.Title title10 = new DataDynamics.ActiveReports.Chart.Title();
            DataDynamics.ActiveReports.Chart.Series series3 = new DataDynamics.ActiveReports.Chart.Series();
            DataDynamics.ActiveReports.Chart.Title title11 = new DataDynamics.ActiveReports.Chart.Title();
            DataDynamics.ActiveReports.Chart.Title title12 = new DataDynamics.ActiveReports.Chart.Title();
            DataDynamics.ActiveReports.Chart.ChartArea chartArea4 = new DataDynamics.ActiveReports.Chart.ChartArea();
            DataDynamics.ActiveReports.Chart.Axis axis16 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis17 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis18 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis19 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Axis axis20 = new DataDynamics.ActiveReports.Chart.Axis();
            DataDynamics.ActiveReports.Chart.Legend legend4 = new DataDynamics.ActiveReports.Chart.Legend();
            DataDynamics.ActiveReports.Chart.Title title13 = new DataDynamics.ActiveReports.Chart.Title();
            DataDynamics.ActiveReports.Chart.Title title14 = new DataDynamics.ActiveReports.Chart.Title();
            DataDynamics.ActiveReports.Chart.Series series4 = new DataDynamics.ActiveReports.Chart.Series();
            DataDynamics.ActiveReports.Chart.Title title15 = new DataDynamics.ActiveReports.Chart.Title();
            DataDynamics.ActiveReports.Chart.Title title16 = new DataDynamics.ActiveReports.Chart.Title();
            System.ComponentModel.ComponentResourceManager resources = new System.ComponentModel.ComponentResourceManager(typeof(AtRptSalaryStatement_ExpSum));
            this.pageHeader = new DataDynamics.ActiveReports.PageHeader();
            this.tbTotal_USD = new DataDynamics.ActiveReports.TextBox();
            this.tbTotal_TWD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacau_TWD = new DataDynamics.ActiveReports.TextBox();
            this.textBox2 = new DataDynamics.ActiveReports.TextBox();
            this.textBox1 = new DataDynamics.ActiveReports.TextBox();
            this.tbVietnam_TotalHKD = new DataDynamics.ActiveReports.TextBox();
            this.txtTotalInHKD = new DataDynamics.ActiveReports.TextBox();
            this.txtExpenses = new DataDynamics.ActiveReports.TextBox();
            this.textBox4 = new DataDynamics.ActiveReports.TextBox();
            this.txtUniversal = new DataDynamics.ActiveReports.TextBox();
            this.textBox6 = new DataDynamics.ActiveReports.TextBox();
            this.textBox21 = new DataDynamics.ActiveReports.TextBox();
            this.textBox22 = new DataDynamics.ActiveReports.TextBox();
            this.textBox23 = new DataDynamics.ActiveReports.TextBox();
            this.txtNotUniversal = new DataDynamics.ActiveReports.TextBox();
            this.textBox33 = new DataDynamics.ActiveReports.TextBox();
            this.textBox34 = new DataDynamics.ActiveReports.TextBox();
            this.textBox35 = new DataDynamics.ActiveReports.TextBox();
            this.textBox36 = new DataDynamics.ActiveReports.TextBox();
            this.textBox37 = new DataDynamics.ActiveReports.TextBox();
            this.txtMacauExp = new DataDynamics.ActiveReports.TextBox();
            this.txtNormalExpense = new DataDynamics.ActiveReports.TextBox();
            this.txtCardExpense = new DataDynamics.ActiveReports.TextBox();
            this.txtPhilippinesExp = new DataDynamics.ActiveReports.TextBox();
            this.txtAustraliaExp = new DataDynamics.ActiveReports.TextBox();
            this.txtKoreaExp = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauShareExp_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauShareCardExp_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbPhilippinesShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbAustShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbKoreaShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauNonShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauNonShareExp_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauNonShareCardExp_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbPhilippinesNonShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbAustNonShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbKoreaNonShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacau_CNY = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauExp_CNY = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauCardExp_CNY = new DataDynamics.ActiveReports.TextBox();
            this.tbPhilippines_CNY = new DataDynamics.ActiveReports.TextBox();
            this.tbAust_CNY = new DataDynamics.ActiveReports.TextBox();
            this.tbKorea_CNY = new DataDynamics.ActiveReports.TextBox();
            this.textBox64 = new DataDynamics.ActiveReports.TextBox();
            this.textBox67 = new DataDynamics.ActiveReports.TextBox();
            this.textBox71 = new DataDynamics.ActiveReports.TextBox();
            this.textBox72 = new DataDynamics.ActiveReports.TextBox();
            this.textBox73 = new DataDynamics.ActiveReports.TextBox();
            this.textBox74 = new DataDynamics.ActiveReports.TextBox();
            this.tbMacau_PHP = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauExp_PHP = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauCardExp_PHP = new DataDynamics.ActiveReports.TextBox();
            this.tbPhilippines_PHP = new DataDynamics.ActiveReports.TextBox();
            this.tbAust_PHP = new DataDynamics.ActiveReports.TextBox();
            this.tbKorea_PHP = new DataDynamics.ActiveReports.TextBox();
            this.tbMacau_AUD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauExp_AUD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauCardExp_AUD = new DataDynamics.ActiveReports.TextBox();
            this.tbPhilippines_AUD = new DataDynamics.ActiveReports.TextBox();
            this.tbAust_AUD = new DataDynamics.ActiveReports.TextBox();
            this.tbKorea_AUD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacau_KRW = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauExp_KRW = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauCardExp_KRW = new DataDynamics.ActiveReports.TextBox();
            this.tbPhilippines_KRW = new DataDynamics.ActiveReports.TextBox();
            this.tbAust_KRW = new DataDynamics.ActiveReports.TextBox();
            this.tbKorea_KRW = new DataDynamics.ActiveReports.TextBox();
            this.tbMacau_TotalHKD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauExp_TotalHKD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauCardExp_TotalHKD = new DataDynamics.ActiveReports.TextBox();
            this.tbPhilippines_TotalHKD = new DataDynamics.ActiveReports.TextBox();
            this.tbAust_TotalHKD = new DataDynamics.ActiveReports.TextBox();
            this.tbKorea_TotalHKD = new DataDynamics.ActiveReports.TextBox();
            this.txtTotalExpenses = new DataDynamics.ActiveReports.TextBox();
            this.tbTotalShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbTotalNonShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbTotal_CNY = new DataDynamics.ActiveReports.TextBox();
            this.tbTotal_PHP = new DataDynamics.ActiveReports.TextBox();
            this.tbTotal_AUD = new DataDynamics.ActiveReports.TextBox();
            this.tbTotal_KRW = new DataDynamics.ActiveReports.TextBox();
            this.tbTotalExp_HKD = new DataDynamics.ActiveReports.TextBox();
            this.line12 = new DataDynamics.ActiveReports.Line();
            this.line13 = new DataDynamics.ActiveReports.Line();
            this.line7 = new DataDynamics.ActiveReports.Line();
            this.line2 = new DataDynamics.ActiveReports.Line();
            this.line10 = new DataDynamics.ActiveReports.Line();
            this.txtVietnamExp = new DataDynamics.ActiveReports.TextBox();
            this.tbVietnamShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbVietnamNonShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbVietnam_CNY = new DataDynamics.ActiveReports.TextBox();
            this.tbVietnam_PHP = new DataDynamics.ActiveReports.TextBox();
            this.tbVietnam_AUD = new DataDynamics.ActiveReports.TextBox();
            this.tbVietnam_KRW = new DataDynamics.ActiveReports.TextBox();
            this.line9 = new DataDynamics.ActiveReports.Line();
            this.tbMacauExp_TWD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauCardExp_TWD = new DataDynamics.ActiveReports.TextBox();
            this.tbAust_TWD = new DataDynamics.ActiveReports.TextBox();
            this.tbPhilippines_TWD = new DataDynamics.ActiveReports.TextBox();
            this.tbKorea_TWD = new DataDynamics.ActiveReports.TextBox();
            this.tbVietnam_TWD = new DataDynamics.ActiveReports.TextBox();
            this.txtCambodiaExp = new DataDynamics.ActiveReports.TextBox();
            this.tbCambodiaShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbCambodiaNonShare_HKD = new DataDynamics.ActiveReports.TextBox();
            this.tbCambodia_CNY = new DataDynamics.ActiveReports.TextBox();
            this.tbCambodia_PHP = new DataDynamics.ActiveReports.TextBox();
            this.tbCambodia_AUD = new DataDynamics.ActiveReports.TextBox();
            this.tbCambodia_KRW = new DataDynamics.ActiveReports.TextBox();
            this.tbCambodia_TWD = new DataDynamics.ActiveReports.TextBox();
            this.tbCambodia_TotalHKD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacau_USD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauExp_USD = new DataDynamics.ActiveReports.TextBox();
            this.tbMacauCardExp_USD = new DataDynamics.ActiveReports.TextBox();
            this.tbPhilippines_USD = new DataDynamics.ActiveReports.TextBox();
            this.tbAust_USD = new DataDynamics.ActiveReports.TextBox();
            this.tbKorea_USD = new DataDynamics.ActiveReports.TextBox();
            this.tbVietnam_USD = new DataDynamics.ActiveReports.TextBox();
            this.tbCambodia_USD = new DataDynamics.ActiveReports.TextBox();
            this.textBox27 = new DataDynamics.ActiveReports.TextBox();
            this.textBox28 = new DataDynamics.ActiveReports.TextBox();
            this.line14 = new DataDynamics.ActiveReports.Line();
            this.line15 = new DataDynamics.ActiveReports.Line();
            this.line1 = new DataDynamics.ActiveReports.Line();
            this.line4 = new DataDynamics.ActiveReports.Line();
            this.line5 = new DataDynamics.ActiveReports.Line();
            this.line8 = new DataDynamics.ActiveReports.Line();
            this.line16 = new DataDynamics.ActiveReports.Line();
            this.line3 = new DataDynamics.ActiveReports.Line();
            this.line11 = new DataDynamics.ActiveReports.Line();
            this.line6 = new DataDynamics.ActiveReports.Line();
            this.line17 = new DataDynamics.ActiveReports.Line();
            this.detail = new DataDynamics.ActiveReports.Detail();
            this.pageFooter = new DataDynamics.ActiveReports.PageFooter();
            this.groupHeader1 = new DataDynamics.ActiveReports.GroupHeader();
            this.groupFooter1 = new DataDynamics.ActiveReports.GroupFooter();
            this.reportHeader1 = new DataDynamics.ActiveReports.ReportHeader();
            this.ccTypeRatio = new DataDynamics.ActiveReports.ChartControl();
            this.txtTitle = new DataDynamics.ActiveReports.Label();
            this.subReport1 = new DataDynamics.ActiveReports.SubReport();
            this.ccLocatonRatio = new DataDynamics.ActiveReports.ChartControl();
            this.picture1 = new DataDynamics.ActiveReports.Picture();
            this.txtMacau = new DataDynamics.ActiveReports.Label();
            this.txtPhilippines = new DataDynamics.ActiveReports.Label();
            this.txtAustralia = new DataDynamics.ActiveReports.Label();
            this.txtKorea = new DataDynamics.ActiveReports.Label();
            this.txtUnitedStates = new DataDynamics.ActiveReports.Label();
            this.txtItaly = new DataDynamics.ActiveReports.Label();
            this.txtCambodia = new DataDynamics.ActiveReports.Label();
            this.txtVietnam = new DataDynamics.ActiveReports.Label();
            this.txtMalaysia = new DataDynamics.ActiveReports.Label();
            this.txtSingapore = new DataDynamics.ActiveReports.Label();
            this.txtCzechRepublic = new DataDynamics.ActiveReports.Label();
            this.label6 = new DataDynamics.ActiveReports.Label();
            this.label7 = new DataDynamics.ActiveReports.Label();
            this.label11 = new DataDynamics.ActiveReports.Label();
            this.label8 = new DataDynamics.ActiveReports.Label();
            this.label16 = new DataDynamics.ActiveReports.Label();
            this.label17 = new DataDynamics.ActiveReports.Label();
            this.label18 = new DataDynamics.ActiveReports.Label();
            this.label36 = new DataDynamics.ActiveReports.Label();
            this.label37 = new DataDynamics.ActiveReports.Label();
            this.label38 = new DataDynamics.ActiveReports.Label();
            this.label2 = new DataDynamics.ActiveReports.Label();
            this.label3 = new DataDynamics.ActiveReports.Label();
            this.textBox8 = new DataDynamics.ActiveReports.TextBox();
            this.label1 = new DataDynamics.ActiveReports.Label();
            this.textBox7 = new DataDynamics.ActiveReports.TextBox();
            this.tbTranditionalChinese = new DataDynamics.ActiveReports.TextBox();
            this.txtTranditionalChinese = new DataDynamics.ActiveReports.TextBox();
            this.tbSimplifiedChinese = new DataDynamics.ActiveReports.TextBox();
            this.txtSimplifiedChinese = new DataDynamics.ActiveReports.TextBox();
            this.tbEnglish = new DataDynamics.ActiveReports.TextBox();
            this.txtEnglish = new DataDynamics.ActiveReports.TextBox();
            this.txtKorean = new DataDynamics.ActiveReports.TextBox();
            this.tbKorean = new DataDynamics.ActiveReports.TextBox();
            this.txtJapanese = new DataDynamics.ActiveReports.TextBox();
            this.txtThailand = new DataDynamics.ActiveReports.TextBox();
            this.tbThailand = new DataDynamics.ActiveReports.TextBox();
            this.tbJapanese = new DataDynamics.ActiveReports.TextBox();
            this.reportFooter1 = new DataDynamics.ActiveReports.ReportFooter();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_TWD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_TWD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_TotalHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalInHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpenses)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtUniversal)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox21)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox22)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox23)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtNotUniversal)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox33)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox34)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox35)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox36)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox37)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMacauExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtNormalExpense)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCardExpense)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPhilippinesExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAustraliaExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKoreaExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauShareExp_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauShareCardExp_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippinesShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAustShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKoreaShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauNonShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauNonShareExp_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauNonShareCardExp_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippinesNonShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAustNonShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKoreaNonShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox64)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox67)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox71)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox72)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox73)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox74)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_PHP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_PHP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_PHP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_PHP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_PHP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_PHP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_AUD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_AUD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_AUD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_AUD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_AUD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_AUD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_KRW)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_KRW)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_KRW)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_KRW)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_KRW)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_KRW)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_TotalHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_TotalHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_TotalHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_TotalHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_TotalHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_TotalHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalExpenses)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalNonShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_PHP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_AUD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_KRW)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalExp_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtVietnamExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnamShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnamNonShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_PHP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_AUD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_KRW)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_TWD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_TWD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_TWD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_TWD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_TWD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_TWD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCambodiaExp)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodiaShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodiaNonShare_HKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_CNY)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_PHP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_AUD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_KRW)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_TWD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_TotalHKD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_USD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox27)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox28)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.ccTypeRatio)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTitle)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.ccLocatonRatio)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.picture1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMacau)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPhilippines)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAustralia)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKorea)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtUnitedStates)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtItaly)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCambodia)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtVietnam)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMalaysia)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSingapore)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCzechRepublic)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label16)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label17)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label18)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label36)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label37)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label38)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTranditionalChinese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTranditionalChinese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbSimplifiedChinese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSimplifiedChinese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbEnglish)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtEnglish)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKorean)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorean)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtJapanese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtThailand)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbThailand)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbJapanese)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // pageHeader
            // 
            this.pageHeader.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.tbTotal_USD,
            this.tbTotal_TWD,
            this.tbMacau_TWD,
            this.textBox2,
            this.textBox1,
            this.tbVietnam_TotalHKD,
            this.txtTotalInHKD,
            this.txtExpenses,
            this.textBox4,
            this.txtUniversal,
            this.textBox6,
            this.textBox21,
            this.textBox22,
            this.textBox23,
            this.txtNotUniversal,
            this.textBox33,
            this.textBox34,
            this.textBox35,
            this.textBox36,
            this.textBox37,
            this.txtMacauExp,
            this.txtNormalExpense,
            this.txtCardExpense,
            this.txtPhilippinesExp,
            this.txtAustraliaExp,
            this.txtKoreaExp,
            this.tbMacauShare_HKD,
            this.tbMacauShareExp_HKD,
            this.tbMacauShareCardExp_HKD,
            this.tbPhilippinesShare_HKD,
            this.tbAustShare_HKD,
            this.tbKoreaShare_HKD,
            this.tbMacauNonShare_HKD,
            this.tbMacauNonShareExp_HKD,
            this.tbMacauNonShareCardExp_HKD,
            this.tbPhilippinesNonShare_HKD,
            this.tbAustNonShare_HKD,
            this.tbKoreaNonShare_HKD,
            this.tbMacau_CNY,
            this.tbMacauExp_CNY,
            this.tbMacauCardExp_CNY,
            this.tbPhilippines_CNY,
            this.tbAust_CNY,
            this.tbKorea_CNY,
            this.textBox64,
            this.textBox67,
            this.textBox71,
            this.textBox72,
            this.textBox73,
            this.textBox74,
            this.tbMacau_PHP,
            this.tbMacauExp_PHP,
            this.tbMacauCardExp_PHP,
            this.tbPhilippines_PHP,
            this.tbAust_PHP,
            this.tbKorea_PHP,
            this.tbMacau_AUD,
            this.tbMacauExp_AUD,
            this.tbMacauCardExp_AUD,
            this.tbPhilippines_AUD,
            this.tbAust_AUD,
            this.tbKorea_AUD,
            this.tbMacau_KRW,
            this.tbMacauExp_KRW,
            this.tbMacauCardExp_KRW,
            this.tbPhilippines_KRW,
            this.tbAust_KRW,
            this.tbKorea_KRW,
            this.tbMacau_TotalHKD,
            this.tbMacauExp_TotalHKD,
            this.tbMacauCardExp_TotalHKD,
            this.tbPhilippines_TotalHKD,
            this.tbAust_TotalHKD,
            this.tbKorea_TotalHKD,
            this.txtTotalExpenses,
            this.tbTotalShare_HKD,
            this.tbTotalNonShare_HKD,
            this.tbTotal_CNY,
            this.tbTotal_PHP,
            this.tbTotal_AUD,
            this.tbTotal_KRW,
            this.tbTotalExp_HKD,
            this.line12,
            this.line13,
            this.line7,
            this.line2,
            this.line10,
            this.txtVietnamExp,
            this.tbVietnamShare_HKD,
            this.tbVietnamNonShare_HKD,
            this.tbVietnam_CNY,
            this.tbVietnam_PHP,
            this.tbVietnam_AUD,
            this.tbVietnam_KRW,
            this.line9,
            this.tbMacauExp_TWD,
            this.tbMacauCardExp_TWD,
            this.tbAust_TWD,
            this.tbPhilippines_TWD,
            this.tbKorea_TWD,
            this.tbVietnam_TWD,
            this.txtCambodiaExp,
            this.tbCambodiaShare_HKD,
            this.tbCambodiaNonShare_HKD,
            this.tbCambodia_CNY,
            this.tbCambodia_PHP,
            this.tbCambodia_AUD,
            this.tbCambodia_KRW,
            this.tbCambodia_TWD,
            this.tbCambodia_TotalHKD,
            this.tbMacau_USD,
            this.tbMacauExp_USD,
            this.tbMacauCardExp_USD,
            this.tbPhilippines_USD,
            this.tbAust_USD,
            this.tbKorea_USD,
            this.tbVietnam_USD,
            this.tbCambodia_USD,
            this.textBox27,
            this.textBox28,
            this.line14,
            this.line15,
            this.line1,
            this.line4,
            this.line5,
            this.line8,
            this.line16,
            this.line3,
            this.line11,
            this.line6,
            this.line17});
            this.pageHeader.Height = 6.756001F;
            this.pageHeader.Name = "pageHeader";
            this.pageHeader.Format += new System.EventHandler(this.pageHeader_Format);
            // 
            // tbTotal_USD
            // 
            this.tbTotal_USD.Height = 0.25F;
            this.tbTotal_USD.Left = 10.089F;
            this.tbTotal_USD.Name = "tbTotal_USD";
            this.tbTotal_USD.OutputFormat = "#,###";
            this.tbTotal_USD.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: center; vertical-align: bottom; white-space: inherit; ddo-char" +
    "-set: 0";
            this.tbTotal_USD.Text = null;
            this.tbTotal_USD.Top = 3.046F;
            this.tbTotal_USD.Width = 1.200001F;
            // 
            // tbTotal_TWD
            // 
            this.tbTotal_TWD.Height = 0.25F;
            this.tbTotal_TWD.Left = 8.889F;
            this.tbTotal_TWD.Name = "tbTotal_TWD";
            this.tbTotal_TWD.OutputFormat = "#,###";
            this.tbTotal_TWD.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: center; vertical-align: bottom; white-space: inherit; ddo-char" +
    "-set: 0";
            this.tbTotal_TWD.Text = null;
            this.tbTotal_TWD.Top = 3.046F;
            this.tbTotal_TWD.Width = 1.2F;
            // 
            // tbMacau_TWD
            // 
            this.tbMacau_TWD.Height = 0.25F;
            this.tbMacau_TWD.Left = 8.889001F;
            this.tbMacau_TWD.Name = "tbMacau_TWD";
            this.tbMacau_TWD.OutputFormat = "#,###";
            this.tbMacau_TWD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacau_TWD.Text = null;
            this.tbMacau_TWD.Top = 1.045498F;
            this.tbMacau_TWD.Width = 1.2F;
            // 
            // textBox2
            // 
            this.textBox2.DataField = "=\"(HKD 1 : TWD \" + param: pTWDRate + \")\"";
            this.textBox2.Height = 0.4929999F;
            this.textBox2.Left = 8.889001F;
            this.textBox2.Name = "textBox2";
            this.textBox2.Style = "font-family: 微軟正黑體; font-size: 8.25pt; font-style: italic; font-weight: normal; t" +
    "ext-align: center; text-justify: auto; vertical-align: middle; white-space: inhe" +
    "rit; ddo-char-set: 0";
            this.textBox2.Text = "(HKD 1 : TWD @TWDRate)";
            this.textBox2.Top = 0.3050001F;
            this.textBox2.Width = 1.2F;
            // 
            // textBox1
            // 
            this.textBox1.Height = 0.25F;
            this.textBox1.Left = 8.889001F;
            this.textBox1.Name = "textBox1";
            this.textBox1.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox1.Text = "TWD";
            this.textBox1.Top = 0.05700008F;
            this.textBox1.Width = 1.2F;
            // 
            // tbVietnam_TotalHKD
            // 
            this.tbVietnam_TotalHKD.Height = 0.25F;
            this.tbVietnam_TotalHKD.Left = 11.279F;
            this.tbVietnam_TotalHKD.Name = "tbVietnam_TotalHKD";
            this.tbVietnam_TotalHKD.OutputFormat = "#,###";
            this.tbVietnam_TotalHKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbVietnam_TotalHKD.Text = null;
            this.tbVietnam_TotalHKD.Top = 2.554498F;
            this.tbVietnam_TotalHKD.Width = 1.2F;
            // 
            // txtTotalInHKD
            // 
            this.txtTotalInHKD.CanShrink = true;
            this.txtTotalInHKD.Height = 0.994F;
            this.txtTotalInHKD.Left = 11.289F;
            this.txtTotalInHKD.Name = "txtTotalInHKD";
            this.txtTotalInHKD.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: center; vertical-align: middle; white-space: inherit; ddo-char" +
    "-set: 0";
            this.txtTotalInHKD.Text = "折合\r\n港幣總計*";
            this.txtTotalInHKD.Top = 0.057F;
            this.txtTotalInHKD.Width = 1.2F;
            // 
            // txtExpenses
            // 
            this.txtExpenses.Height = 0.9930002F;
            this.txtExpenses.Left = 0.1420003F;
            this.txtExpenses.Name = "txtExpenses";
            this.txtExpenses.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: middle; white-space: nowrap; ddo-char-set: 0";
            this.txtExpenses.Text = "消費";
            this.txtExpenses.Top = 0.05450183F;
            this.txtExpenses.Width = 1.562001F;
            // 
            // textBox4
            // 
            this.textBox4.Height = 0.25F;
            this.textBox4.Left = 1.704001F;
            this.textBox4.Name = "textBox4";
            this.textBox4.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox4.Text = "HKD";
            this.textBox4.Top = 0.05450183F;
            this.textBox4.Width = 2.4F;
            // 
            // txtUniversal
            // 
            this.txtUniversal.Height = 0.25F;
            this.txtUniversal.Left = 1.694F;
            this.txtUniversal.Name = "txtUniversal";
            this.txtUniversal.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.txtUniversal.Text = "通用";
            this.txtUniversal.Top = 0.7975021F;
            this.txtUniversal.Width = 1.2F;
            // 
            // textBox6
            // 
            this.textBox6.Height = 0.25F;
            this.textBox6.Left = 4.094001F;
            this.textBox6.Name = "textBox6";
            this.textBox6.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox6.Text = "CNY";
            this.textBox6.Top = 0.05450207F;
            this.textBox6.Width = 1.2F;
            // 
            // textBox21
            // 
            this.textBox21.Height = 0.25F;
            this.textBox21.Left = 5.289002F;
            this.textBox21.Name = "textBox21";
            this.textBox21.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox21.Text = "PHP";
            this.textBox21.Top = 0.05450189F;
            this.textBox21.Width = 1.2F;
            // 
            // textBox22
            // 
            this.textBox22.Height = 0.25F;
            this.textBox22.Left = 6.489001F;
            this.textBox22.Name = "textBox22";
            this.textBox22.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox22.Text = "AUD";
            this.textBox22.Top = 0.05450207F;
            this.textBox22.Width = 1.2F;
            // 
            // textBox23
            // 
            this.textBox23.Height = 0.25F;
            this.textBox23.Left = 7.689001F;
            this.textBox23.Name = "textBox23";
            this.textBox23.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox23.Text = "KRW";
            this.textBox23.Top = 0.05450207F;
            this.textBox23.Width = 1.2F;
            // 
            // txtNotUniversal
            // 
            this.txtNotUniversal.Height = 0.25F;
            this.txtNotUniversal.Left = 2.884001F;
            this.txtNotUniversal.Name = "txtNotUniversal";
            this.txtNotUniversal.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.txtNotUniversal.Text = "不通用";
            this.txtNotUniversal.Top = 0.7975021F;
            this.txtNotUniversal.Width = 1.2F;
            // 
            // textBox33
            // 
            this.textBox33.Height = 0.4929999F;
            this.textBox33.Left = 1.704001F;
            this.textBox33.Name = "textBox33";
            this.textBox33.Style = "font-family: 微軟正黑體; font-size: 8.25pt; font-style: italic; font-weight: normal; t" +
    "ext-align: center; vertical-align: middle; white-space: inherit; ddo-char-set: 0" +
    "";
            this.textBox33.Text = "( HKD 1 : HKD 1 )";
            this.textBox33.Top = 0.3045022F;
            this.textBox33.Width = 2.4F;
            // 
            // textBox34
            // 
            this.textBox34.DataField = "=\"(HKD 1 : CNY \" + param: pCNYRate + \")\"";
            this.textBox34.Height = 0.4929999F;
            this.textBox34.Left = 4.094F;
            this.textBox34.Name = "textBox34";
            this.textBox34.Style = "font-family: 微軟正黑體; font-size: 8.25pt; font-style: italic; font-weight: normal; t" +
    "ext-align: center; vertical-align: middle; white-space: inherit; ddo-char-set: 0" +
    "";
            this.textBox34.Text = "(HKD 1 : CNY @CNYRate)";
            this.textBox34.Top = 0.3050001F;
            this.textBox34.Width = 1.2F;
            // 
            // textBox35
            // 
            this.textBox35.DataField = "=\"(HKD 1 : PHP \" + param: pPHPRate + \")\"";
            this.textBox35.Height = 0.4929999F;
            this.textBox35.Left = 5.294F;
            this.textBox35.Name = "textBox35";
            this.textBox35.Style = "font-family: 微軟正黑體; font-size: 8.25pt; font-style: italic; font-weight: normal; t" +
    "ext-align: center; vertical-align: middle; white-space: inherit; ddo-char-set: 0" +
    "";
            this.textBox35.Text = "(HKD 1 : PHP @PHPRate)";
            this.textBox35.Top = 0.3045022F;
            this.textBox35.Width = 1.2F;
            // 
            // textBox36
            // 
            this.textBox36.DataField = "=\"(HKD 1 : AUD \" + param: pAUDRate + \")\"";
            this.textBox36.Height = 0.4929999F;
            this.textBox36.Left = 6.494002F;
            this.textBox36.Name = "textBox36";
            this.textBox36.Style = "font-family: 微軟正黑體; font-size: 8.25pt; font-style: italic; font-weight: normal; t" +
    "ext-align: center; vertical-align: middle; white-space: inherit; ddo-char-set: 0" +
    "";
            this.textBox36.Text = "(HKD 1 : CNY @AUDRate)";
            this.textBox36.Top = 0.3045022F;
            this.textBox36.Width = 1.2F;
            // 
            // textBox37
            // 
            this.textBox37.DataField = "=\"(HKD 1 : KRW \" + param: pKRWRate + \")\"";
            this.textBox37.Height = 0.4929999F;
            this.textBox37.Left = 7.689001F;
            this.textBox37.Name = "textBox37";
            this.textBox37.Style = "font-family: 微軟正黑體; font-size: 8.25pt; font-style: italic; font-weight: normal; t" +
    "ext-align: center; vertical-align: middle; white-space: inherit; ddo-char-set: 0" +
    "";
            this.textBox37.Text = "(HKD 1 : CNY @KRWRate)";
            this.textBox37.Top = 0.3045022F;
            this.textBox37.Width = 1.2F;
            // 
            // txtMacauExp
            // 
            this.txtMacauExp.Height = 0.25F;
            this.txtMacauExp.Left = 0.1520003F;
            this.txtMacauExp.Name = "txtMacauExp";
            this.txtMacauExp.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: left; ver" +
    "tical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.txtMacauExp.Text = "澳門";
            this.txtMacauExp.Top = 1.048502F;
            this.txtMacauExp.Width = 1.542001F;
            // 
            // txtNormalExpense
            // 
            this.txtNormalExpense.Height = 0.25F;
            this.txtNormalExpense.Left = 0.3810003F;
            this.txtNormalExpense.Name = "txtNormalExpense";
            this.txtNormalExpense.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: left; ver" +
    "tical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.txtNormalExpense.Text = "普通";
            this.txtNormalExpense.Top = 1.298502F;
            this.txtNormalExpense.Width = 1.313001F;
            // 
            // txtCardExpense
            // 
            this.txtCardExpense.Height = 0.25F;
            this.txtCardExpense.Left = 0.3810003F;
            this.txtCardExpense.Name = "txtCardExpense";
            this.txtCardExpense.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: left; ver" +
    "tical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.txtCardExpense.Text = "卡消費";
            this.txtCardExpense.Top = 1.548002F;
            this.txtCardExpense.Width = 1.313001F;
            // 
            // txtPhilippinesExp
            // 
            this.txtPhilippinesExp.Height = 0.25F;
            this.txtPhilippinesExp.Left = 0.1520003F;
            this.txtPhilippinesExp.Name = "txtPhilippinesExp";
            this.txtPhilippinesExp.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: left; ver" +
    "tical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.txtPhilippinesExp.Text = "菲律賓";
            this.txtPhilippinesExp.Top = 1.798502F;
            this.txtPhilippinesExp.Width = 1.542001F;
            // 
            // txtAustraliaExp
            // 
            this.txtAustraliaExp.Height = 0.25F;
            this.txtAustraliaExp.Left = 0.1520003F;
            this.txtAustraliaExp.Name = "txtAustraliaExp";
            this.txtAustraliaExp.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: left; ver" +
    "tical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.txtAustraliaExp.Text = "澳洲";
            this.txtAustraliaExp.Top = 2.048502F;
            this.txtAustraliaExp.Width = 1.542001F;
            // 
            // txtKoreaExp
            // 
            this.txtKoreaExp.Height = 0.25F;
            this.txtKoreaExp.Left = 0.1520003F;
            this.txtKoreaExp.Name = "txtKoreaExp";
            this.txtKoreaExp.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: left; ver" +
    "tical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.txtKoreaExp.Text = "韓國";
            this.txtKoreaExp.Top = 2.298502F;
            this.txtKoreaExp.Width = 1.542001F;
            // 
            // tbMacauShare_HKD
            // 
            this.tbMacauShare_HKD.Height = 0.25F;
            this.tbMacauShare_HKD.Left = 1.694F;
            this.tbMacauShare_HKD.Name = "tbMacauShare_HKD";
            this.tbMacauShare_HKD.OutputFormat = "#,###";
            this.tbMacauShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauShare_HKD.Text = null;
            this.tbMacauShare_HKD.Top = 1.048502F;
            this.tbMacauShare_HKD.Width = 1.2F;
            // 
            // tbMacauShareExp_HKD
            // 
            this.tbMacauShareExp_HKD.Height = 0.25F;
            this.tbMacauShareExp_HKD.Left = 1.694F;
            this.tbMacauShareExp_HKD.Name = "tbMacauShareExp_HKD";
            this.tbMacauShareExp_HKD.OutputFormat = "#,###";
            this.tbMacauShareExp_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauShareExp_HKD.Text = null;
            this.tbMacauShareExp_HKD.Top = 1.298002F;
            this.tbMacauShareExp_HKD.Width = 1.2F;
            // 
            // tbMacauShareCardExp_HKD
            // 
            this.tbMacauShareCardExp_HKD.Height = 0.25F;
            this.tbMacauShareCardExp_HKD.Left = 1.694F;
            this.tbMacauShareCardExp_HKD.Name = "tbMacauShareCardExp_HKD";
            this.tbMacauShareCardExp_HKD.OutputFormat = "#,###";
            this.tbMacauShareCardExp_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauShareCardExp_HKD.Text = null;
            this.tbMacauShareCardExp_HKD.Top = 1.548002F;
            this.tbMacauShareCardExp_HKD.Width = 1.2F;
            // 
            // tbPhilippinesShare_HKD
            // 
            this.tbPhilippinesShare_HKD.Height = 0.25F;
            this.tbPhilippinesShare_HKD.Left = 1.694F;
            this.tbPhilippinesShare_HKD.Name = "tbPhilippinesShare_HKD";
            this.tbPhilippinesShare_HKD.OutputFormat = "#,###";
            this.tbPhilippinesShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbPhilippinesShare_HKD.Text = null;
            this.tbPhilippinesShare_HKD.Top = 1.798002F;
            this.tbPhilippinesShare_HKD.Width = 1.2F;
            // 
            // tbAustShare_HKD
            // 
            this.tbAustShare_HKD.Height = 0.25F;
            this.tbAustShare_HKD.Left = 1.694F;
            this.tbAustShare_HKD.Name = "tbAustShare_HKD";
            this.tbAustShare_HKD.OutputFormat = "#,###";
            this.tbAustShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbAustShare_HKD.Text = null;
            this.tbAustShare_HKD.Top = 2.048002F;
            this.tbAustShare_HKD.Width = 1.2F;
            // 
            // tbKoreaShare_HKD
            // 
            this.tbKoreaShare_HKD.Height = 0.25F;
            this.tbKoreaShare_HKD.Left = 1.694F;
            this.tbKoreaShare_HKD.Name = "tbKoreaShare_HKD";
            this.tbKoreaShare_HKD.OutputFormat = "#,###";
            this.tbKoreaShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbKoreaShare_HKD.Text = null;
            this.tbKoreaShare_HKD.Top = 2.298002F;
            this.tbKoreaShare_HKD.Width = 1.2F;
            // 
            // tbMacauNonShare_HKD
            // 
            this.tbMacauNonShare_HKD.Height = 0.25F;
            this.tbMacauNonShare_HKD.Left = 2.884001F;
            this.tbMacauNonShare_HKD.Name = "tbMacauNonShare_HKD";
            this.tbMacauNonShare_HKD.OutputFormat = "#,###";
            this.tbMacauNonShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauNonShare_HKD.Text = null;
            this.tbMacauNonShare_HKD.Top = 1.049001F;
            this.tbMacauNonShare_HKD.Width = 1.2F;
            // 
            // tbMacauNonShareExp_HKD
            // 
            this.tbMacauNonShareExp_HKD.Height = 0.25F;
            this.tbMacauNonShareExp_HKD.Left = 2.884001F;
            this.tbMacauNonShareExp_HKD.Name = "tbMacauNonShareExp_HKD";
            this.tbMacauNonShareExp_HKD.OutputFormat = "#,###";
            this.tbMacauNonShareExp_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauNonShareExp_HKD.Text = null;
            this.tbMacauNonShareExp_HKD.Top = 1.298501F;
            this.tbMacauNonShareExp_HKD.Width = 1.2F;
            // 
            // tbMacauNonShareCardExp_HKD
            // 
            this.tbMacauNonShareCardExp_HKD.Height = 0.25F;
            this.tbMacauNonShareCardExp_HKD.Left = 2.884001F;
            this.tbMacauNonShareCardExp_HKD.Name = "tbMacauNonShareCardExp_HKD";
            this.tbMacauNonShareCardExp_HKD.OutputFormat = "#,###";
            this.tbMacauNonShareCardExp_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauNonShareCardExp_HKD.Text = null;
            this.tbMacauNonShareCardExp_HKD.Top = 1.548502F;
            this.tbMacauNonShareCardExp_HKD.Width = 1.2F;
            // 
            // tbPhilippinesNonShare_HKD
            // 
            this.tbPhilippinesNonShare_HKD.Height = 0.25F;
            this.tbPhilippinesNonShare_HKD.Left = 2.884001F;
            this.tbPhilippinesNonShare_HKD.Name = "tbPhilippinesNonShare_HKD";
            this.tbPhilippinesNonShare_HKD.OutputFormat = "#,###";
            this.tbPhilippinesNonShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbPhilippinesNonShare_HKD.Text = null;
            this.tbPhilippinesNonShare_HKD.Top = 1.798502F;
            this.tbPhilippinesNonShare_HKD.Width = 1.2F;
            // 
            // tbAustNonShare_HKD
            // 
            this.tbAustNonShare_HKD.Height = 0.25F;
            this.tbAustNonShare_HKD.Left = 2.884001F;
            this.tbAustNonShare_HKD.Name = "tbAustNonShare_HKD";
            this.tbAustNonShare_HKD.OutputFormat = "#,###";
            this.tbAustNonShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbAustNonShare_HKD.Text = null;
            this.tbAustNonShare_HKD.Top = 2.048502F;
            this.tbAustNonShare_HKD.Width = 1.2F;
            // 
            // tbKoreaNonShare_HKD
            // 
            this.tbKoreaNonShare_HKD.Height = 0.25F;
            this.tbKoreaNonShare_HKD.Left = 2.884001F;
            this.tbKoreaNonShare_HKD.Name = "tbKoreaNonShare_HKD";
            this.tbKoreaNonShare_HKD.OutputFormat = "#,###";
            this.tbKoreaNonShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbKoreaNonShare_HKD.Text = null;
            this.tbKoreaNonShare_HKD.Top = 2.298502F;
            this.tbKoreaNonShare_HKD.Width = 1.2F;
            // 
            // tbMacau_CNY
            // 
            this.tbMacau_CNY.Height = 0.25F;
            this.tbMacau_CNY.Left = 4.084F;
            this.tbMacau_CNY.Name = "tbMacau_CNY";
            this.tbMacau_CNY.OutputFormat = "#,###";
            this.tbMacau_CNY.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacau_CNY.Text = null;
            this.tbMacau_CNY.Top = 1.048502F;
            this.tbMacau_CNY.Width = 1.2F;
            // 
            // tbMacauExp_CNY
            // 
            this.tbMacauExp_CNY.Height = 0.25F;
            this.tbMacauExp_CNY.Left = 4.084F;
            this.tbMacauExp_CNY.Name = "tbMacauExp_CNY";
            this.tbMacauExp_CNY.OutputFormat = "#,###";
            this.tbMacauExp_CNY.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauExp_CNY.Text = null;
            this.tbMacauExp_CNY.Top = 1.298002F;
            this.tbMacauExp_CNY.Width = 1.2F;
            // 
            // tbMacauCardExp_CNY
            // 
            this.tbMacauCardExp_CNY.Height = 0.25F;
            this.tbMacauCardExp_CNY.Left = 4.084F;
            this.tbMacauCardExp_CNY.Name = "tbMacauCardExp_CNY";
            this.tbMacauCardExp_CNY.OutputFormat = "#,###";
            this.tbMacauCardExp_CNY.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauCardExp_CNY.Text = null;
            this.tbMacauCardExp_CNY.Top = 1.548003F;
            this.tbMacauCardExp_CNY.Width = 1.2F;
            // 
            // tbPhilippines_CNY
            // 
            this.tbPhilippines_CNY.Height = 0.25F;
            this.tbPhilippines_CNY.Left = 4.084F;
            this.tbPhilippines_CNY.Name = "tbPhilippines_CNY";
            this.tbPhilippines_CNY.OutputFormat = "#,###";
            this.tbPhilippines_CNY.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbPhilippines_CNY.Text = null;
            this.tbPhilippines_CNY.Top = 1.798003F;
            this.tbPhilippines_CNY.Width = 1.2F;
            // 
            // tbAust_CNY
            // 
            this.tbAust_CNY.Height = 0.25F;
            this.tbAust_CNY.Left = 4.084F;
            this.tbAust_CNY.Name = "tbAust_CNY";
            this.tbAust_CNY.OutputFormat = "#,###";
            this.tbAust_CNY.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbAust_CNY.Text = null;
            this.tbAust_CNY.Top = 2.048003F;
            this.tbAust_CNY.Width = 1.2F;
            // 
            // tbKorea_CNY
            // 
            this.tbKorea_CNY.Height = 0.25F;
            this.tbKorea_CNY.Left = 4.084F;
            this.tbKorea_CNY.Name = "tbKorea_CNY";
            this.tbKorea_CNY.OutputFormat = "#,###";
            this.tbKorea_CNY.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbKorea_CNY.Text = null;
            this.tbKorea_CNY.Top = 2.298003F;
            this.tbKorea_CNY.Width = 1.2F;
            // 
            // textBox64
            // 
            this.textBox64.Height = 0F;
            this.textBox64.Left = 4.084F;
            this.textBox64.Name = "textBox64";
            this.textBox64.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox64.Text = null;
            this.textBox64.Top = 2.610503F;
            this.textBox64.Width = 1.2F;
            // 
            // textBox67
            // 
            this.textBox67.Height = 0F;
            this.textBox67.Left = 3.705F;
            this.textBox67.Name = "textBox67";
            this.textBox67.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox67.Text = "通用";
            this.textBox67.Top = 5.756001F;
            this.textBox67.Width = 1.2F;
            // 
            // textBox71
            // 
            this.textBox71.Height = 0F;
            this.textBox71.Left = 3.705F;
            this.textBox71.Name = "textBox71";
            this.textBox71.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox71.Text = "通用";
            this.textBox71.Top = 6.006001F;
            this.textBox71.Width = 1.2F;
            // 
            // textBox72
            // 
            this.textBox72.Height = 0F;
            this.textBox72.Left = 3.705F;
            this.textBox72.Name = "textBox72";
            this.textBox72.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox72.Text = "通用";
            this.textBox72.Top = 6.256001F;
            this.textBox72.Width = 1.2F;
            // 
            // textBox73
            // 
            this.textBox73.Height = 0F;
            this.textBox73.Left = 3.705F;
            this.textBox73.Name = "textBox73";
            this.textBox73.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox73.Text = "通用";
            this.textBox73.Top = 6.506001F;
            this.textBox73.Width = 1.2F;
            // 
            // textBox74
            // 
            this.textBox74.Height = 0F;
            this.textBox74.Left = 3.705F;
            this.textBox74.Name = "textBox74";
            this.textBox74.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox74.Text = "通用";
            this.textBox74.Top = 6.756001F;
            this.textBox74.Width = 1.2F;
            // 
            // tbMacau_PHP
            // 
            this.tbMacau_PHP.Height = 0.25F;
            this.tbMacau_PHP.Left = 5.279001F;
            this.tbMacau_PHP.Name = "tbMacau_PHP";
            this.tbMacau_PHP.OutputFormat = "#,###";
            this.tbMacau_PHP.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacau_PHP.Text = null;
            this.tbMacau_PHP.Top = 1.047502F;
            this.tbMacau_PHP.Width = 1.2F;
            // 
            // tbMacauExp_PHP
            // 
            this.tbMacauExp_PHP.Height = 0.25F;
            this.tbMacauExp_PHP.Left = 5.279001F;
            this.tbMacauExp_PHP.Name = "tbMacauExp_PHP";
            this.tbMacauExp_PHP.OutputFormat = "#,###";
            this.tbMacauExp_PHP.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauExp_PHP.Text = null;
            this.tbMacauExp_PHP.Top = 1.297002F;
            this.tbMacauExp_PHP.Width = 1.2F;
            // 
            // tbMacauCardExp_PHP
            // 
            this.tbMacauCardExp_PHP.Height = 0.25F;
            this.tbMacauCardExp_PHP.Left = 5.279001F;
            this.tbMacauCardExp_PHP.Name = "tbMacauCardExp_PHP";
            this.tbMacauCardExp_PHP.OutputFormat = "#,###";
            this.tbMacauCardExp_PHP.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauCardExp_PHP.Text = null;
            this.tbMacauCardExp_PHP.Top = 1.547003F;
            this.tbMacauCardExp_PHP.Width = 1.2F;
            // 
            // tbPhilippines_PHP
            // 
            this.tbPhilippines_PHP.Height = 0.25F;
            this.tbPhilippines_PHP.Left = 5.279001F;
            this.tbPhilippines_PHP.Name = "tbPhilippines_PHP";
            this.tbPhilippines_PHP.OutputFormat = "#,###";
            this.tbPhilippines_PHP.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbPhilippines_PHP.Text = null;
            this.tbPhilippines_PHP.Top = 1.797003F;
            this.tbPhilippines_PHP.Width = 1.2F;
            // 
            // tbAust_PHP
            // 
            this.tbAust_PHP.Height = 0.25F;
            this.tbAust_PHP.Left = 5.279001F;
            this.tbAust_PHP.Name = "tbAust_PHP";
            this.tbAust_PHP.OutputFormat = "#,###";
            this.tbAust_PHP.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbAust_PHP.Text = null;
            this.tbAust_PHP.Top = 2.047003F;
            this.tbAust_PHP.Width = 1.2F;
            // 
            // tbKorea_PHP
            // 
            this.tbKorea_PHP.Height = 0.25F;
            this.tbKorea_PHP.Left = 5.279001F;
            this.tbKorea_PHP.Name = "tbKorea_PHP";
            this.tbKorea_PHP.OutputFormat = "#,###";
            this.tbKorea_PHP.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbKorea_PHP.Text = null;
            this.tbKorea_PHP.Top = 2.297003F;
            this.tbKorea_PHP.Width = 1.2F;
            // 
            // tbMacau_AUD
            // 
            this.tbMacau_AUD.Height = 0.25F;
            this.tbMacau_AUD.Left = 6.479001F;
            this.tbMacau_AUD.Name = "tbMacau_AUD";
            this.tbMacau_AUD.OutputFormat = "#,###";
            this.tbMacau_AUD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacau_AUD.Text = null;
            this.tbMacau_AUD.Top = 1.048502F;
            this.tbMacau_AUD.Width = 1.2F;
            // 
            // tbMacauExp_AUD
            // 
            this.tbMacauExp_AUD.Height = 0.25F;
            this.tbMacauExp_AUD.Left = 6.479001F;
            this.tbMacauExp_AUD.Name = "tbMacauExp_AUD";
            this.tbMacauExp_AUD.OutputFormat = "#,###";
            this.tbMacauExp_AUD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauExp_AUD.Text = null;
            this.tbMacauExp_AUD.Top = 1.298002F;
            this.tbMacauExp_AUD.Width = 1.2F;
            // 
            // tbMacauCardExp_AUD
            // 
            this.tbMacauCardExp_AUD.Height = 0.25F;
            this.tbMacauCardExp_AUD.Left = 6.479001F;
            this.tbMacauCardExp_AUD.Name = "tbMacauCardExp_AUD";
            this.tbMacauCardExp_AUD.OutputFormat = "#,###";
            this.tbMacauCardExp_AUD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauCardExp_AUD.Text = null;
            this.tbMacauCardExp_AUD.Top = 1.548003F;
            this.tbMacauCardExp_AUD.Width = 1.2F;
            // 
            // tbPhilippines_AUD
            // 
            this.tbPhilippines_AUD.Height = 0.25F;
            this.tbPhilippines_AUD.Left = 6.479001F;
            this.tbPhilippines_AUD.Name = "tbPhilippines_AUD";
            this.tbPhilippines_AUD.OutputFormat = "#,###";
            this.tbPhilippines_AUD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbPhilippines_AUD.Text = null;
            this.tbPhilippines_AUD.Top = 1.798003F;
            this.tbPhilippines_AUD.Width = 1.2F;
            // 
            // tbAust_AUD
            // 
            this.tbAust_AUD.Height = 0.25F;
            this.tbAust_AUD.Left = 6.479001F;
            this.tbAust_AUD.Name = "tbAust_AUD";
            this.tbAust_AUD.OutputFormat = "#,###";
            this.tbAust_AUD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbAust_AUD.Text = null;
            this.tbAust_AUD.Top = 2.048003F;
            this.tbAust_AUD.Width = 1.2F;
            // 
            // tbKorea_AUD
            // 
            this.tbKorea_AUD.Height = 0.25F;
            this.tbKorea_AUD.Left = 6.479001F;
            this.tbKorea_AUD.Name = "tbKorea_AUD";
            this.tbKorea_AUD.OutputFormat = "#,###";
            this.tbKorea_AUD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbKorea_AUD.Text = null;
            this.tbKorea_AUD.Top = 2.298003F;
            this.tbKorea_AUD.Width = 1.2F;
            // 
            // tbMacau_KRW
            // 
            this.tbMacau_KRW.Height = 0.25F;
            this.tbMacau_KRW.Left = 7.679001F;
            this.tbMacau_KRW.Name = "tbMacau_KRW";
            this.tbMacau_KRW.OutputFormat = "#,###";
            this.tbMacau_KRW.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacau_KRW.Text = null;
            this.tbMacau_KRW.Top = 1.05F;
            this.tbMacau_KRW.Width = 1.2F;
            // 
            // tbMacauExp_KRW
            // 
            this.tbMacauExp_KRW.Height = 0.25F;
            this.tbMacauExp_KRW.Left = 7.679001F;
            this.tbMacauExp_KRW.Name = "tbMacauExp_KRW";
            this.tbMacauExp_KRW.OutputFormat = "#,###";
            this.tbMacauExp_KRW.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauExp_KRW.Text = null;
            this.tbMacauExp_KRW.Top = 1.299501F;
            this.tbMacauExp_KRW.Width = 1.2F;
            // 
            // tbMacauCardExp_KRW
            // 
            this.tbMacauCardExp_KRW.Height = 0.25F;
            this.tbMacauCardExp_KRW.Left = 7.679001F;
            this.tbMacauCardExp_KRW.Name = "tbMacauCardExp_KRW";
            this.tbMacauCardExp_KRW.OutputFormat = "#,###";
            this.tbMacauCardExp_KRW.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauCardExp_KRW.Text = null;
            this.tbMacauCardExp_KRW.Top = 1.549502F;
            this.tbMacauCardExp_KRW.Width = 1.2F;
            // 
            // tbPhilippines_KRW
            // 
            this.tbPhilippines_KRW.Height = 0.25F;
            this.tbPhilippines_KRW.Left = 7.679001F;
            this.tbPhilippines_KRW.Name = "tbPhilippines_KRW";
            this.tbPhilippines_KRW.OutputFormat = "#,###";
            this.tbPhilippines_KRW.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbPhilippines_KRW.Text = null;
            this.tbPhilippines_KRW.Top = 1.799502F;
            this.tbPhilippines_KRW.Width = 1.2F;
            // 
            // tbAust_KRW
            // 
            this.tbAust_KRW.Height = 0.25F;
            this.tbAust_KRW.Left = 7.679001F;
            this.tbAust_KRW.Name = "tbAust_KRW";
            this.tbAust_KRW.OutputFormat = "#,###";
            this.tbAust_KRW.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbAust_KRW.Text = null;
            this.tbAust_KRW.Top = 2.049502F;
            this.tbAust_KRW.Width = 1.2F;
            // 
            // tbKorea_KRW
            // 
            this.tbKorea_KRW.Height = 0.25F;
            this.tbKorea_KRW.Left = 7.679001F;
            this.tbKorea_KRW.Name = "tbKorea_KRW";
            this.tbKorea_KRW.OutputFormat = "#,###";
            this.tbKorea_KRW.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbKorea_KRW.Text = null;
            this.tbKorea_KRW.Top = 2.299502F;
            this.tbKorea_KRW.Width = 1.2F;
            // 
            // tbMacau_TotalHKD
            // 
            this.tbMacau_TotalHKD.Height = 0.25F;
            this.tbMacau_TotalHKD.Left = 11.279F;
            this.tbMacau_TotalHKD.Name = "tbMacau_TotalHKD";
            this.tbMacau_TotalHKD.OutputFormat = "#,###";
            this.tbMacau_TotalHKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacau_TotalHKD.Text = null;
            this.tbMacau_TotalHKD.Top = 1.057499F;
            this.tbMacau_TotalHKD.Width = 1.2F;
            // 
            // tbMacauExp_TotalHKD
            // 
            this.tbMacauExp_TotalHKD.Height = 0.25F;
            this.tbMacauExp_TotalHKD.Left = 11.279F;
            this.tbMacauExp_TotalHKD.Name = "tbMacauExp_TotalHKD";
            this.tbMacauExp_TotalHKD.OutputFormat = "#,###";
            this.tbMacauExp_TotalHKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauExp_TotalHKD.Text = null;
            this.tbMacauExp_TotalHKD.Top = 1.306999F;
            this.tbMacauExp_TotalHKD.Width = 1.2F;
            // 
            // tbMacauCardExp_TotalHKD
            // 
            this.tbMacauCardExp_TotalHKD.Height = 0.25F;
            this.tbMacauCardExp_TotalHKD.Left = 11.279F;
            this.tbMacauCardExp_TotalHKD.Name = "tbMacauCardExp_TotalHKD";
            this.tbMacauCardExp_TotalHKD.OutputFormat = "#,###";
            this.tbMacauCardExp_TotalHKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauCardExp_TotalHKD.Text = null;
            this.tbMacauCardExp_TotalHKD.Top = 1.557F;
            this.tbMacauCardExp_TotalHKD.Width = 1.2F;
            // 
            // tbPhilippines_TotalHKD
            // 
            this.tbPhilippines_TotalHKD.Height = 0.25F;
            this.tbPhilippines_TotalHKD.Left = 11.279F;
            this.tbPhilippines_TotalHKD.Name = "tbPhilippines_TotalHKD";
            this.tbPhilippines_TotalHKD.OutputFormat = "#,###";
            this.tbPhilippines_TotalHKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbPhilippines_TotalHKD.Text = null;
            this.tbPhilippines_TotalHKD.Top = 1.807F;
            this.tbPhilippines_TotalHKD.Width = 1.2F;
            // 
            // tbAust_TotalHKD
            // 
            this.tbAust_TotalHKD.Height = 0.25F;
            this.tbAust_TotalHKD.Left = 11.279F;
            this.tbAust_TotalHKD.Name = "tbAust_TotalHKD";
            this.tbAust_TotalHKD.OutputFormat = "#,###";
            this.tbAust_TotalHKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbAust_TotalHKD.Text = null;
            this.tbAust_TotalHKD.Top = 2.057F;
            this.tbAust_TotalHKD.Width = 1.2F;
            // 
            // tbKorea_TotalHKD
            // 
            this.tbKorea_TotalHKD.Height = 0.25F;
            this.tbKorea_TotalHKD.Left = 11.279F;
            this.tbKorea_TotalHKD.Name = "tbKorea_TotalHKD";
            this.tbKorea_TotalHKD.OutputFormat = "#,###";
            this.tbKorea_TotalHKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbKorea_TotalHKD.Text = null;
            this.tbKorea_TotalHKD.Top = 2.307F;
            this.tbKorea_TotalHKD.Width = 1.2F;
            // 
            // txtTotalExpenses
            // 
            this.txtTotalExpenses.Height = 0.25F;
            this.txtTotalExpenses.Left = 0.132F;
            this.txtTotalExpenses.Name = "txtTotalExpenses";
            this.txtTotalExpenses.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: left; vertical-align: bottom; white-space: inherit; ddo-char-s" +
    "et: 0";
            this.txtTotalExpenses.Text = "消費總計";
            this.txtTotalExpenses.Top = 3.046F;
            this.txtTotalExpenses.Width = 1.562001F;
            // 
            // tbTotalShare_HKD
            // 
            this.tbTotalShare_HKD.Height = 0.25F;
            this.tbTotalShare_HKD.Left = 1.694F;
            this.tbTotalShare_HKD.Name = "tbTotalShare_HKD";
            this.tbTotalShare_HKD.OutputFormat = "#,###";
            this.tbTotalShare_HKD.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: center; vertical-align: bottom; white-space: inherit; ddo-char" +
    "-set: 0";
            this.tbTotalShare_HKD.Text = null;
            this.tbTotalShare_HKD.Top = 3.046F;
            this.tbTotalShare_HKD.Width = 1.2F;
            // 
            // tbTotalNonShare_HKD
            // 
            this.tbTotalNonShare_HKD.Height = 0.25F;
            this.tbTotalNonShare_HKD.Left = 2.894F;
            this.tbTotalNonShare_HKD.Name = "tbTotalNonShare_HKD";
            this.tbTotalNonShare_HKD.OutputFormat = "#,###";
            this.tbTotalNonShare_HKD.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: center; vertical-align: bottom; white-space: inherit; ddo-char" +
    "-set: 0";
            this.tbTotalNonShare_HKD.Text = null;
            this.tbTotalNonShare_HKD.Top = 3.046F;
            this.tbTotalNonShare_HKD.Width = 1.2F;
            // 
            // tbTotal_CNY
            // 
            this.tbTotal_CNY.Height = 0.25F;
            this.tbTotal_CNY.Left = 4.084F;
            this.tbTotal_CNY.Name = "tbTotal_CNY";
            this.tbTotal_CNY.OutputFormat = "#,###";
            this.tbTotal_CNY.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: center; vertical-align: bottom; white-space: inherit; ddo-char" +
    "-set: 0";
            this.tbTotal_CNY.Text = null;
            this.tbTotal_CNY.Top = 3.046F;
            this.tbTotal_CNY.Width = 1.2F;
            // 
            // tbTotal_PHP
            // 
            this.tbTotal_PHP.Height = 0.25F;
            this.tbTotal_PHP.Left = 5.279F;
            this.tbTotal_PHP.Name = "tbTotal_PHP";
            this.tbTotal_PHP.OutputFormat = "#,###";
            this.tbTotal_PHP.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: center; vertical-align: bottom; white-space: inherit; ddo-char" +
    "-set: 0";
            this.tbTotal_PHP.Text = null;
            this.tbTotal_PHP.Top = 3.046F;
            this.tbTotal_PHP.Width = 1.2F;
            // 
            // tbTotal_AUD
            // 
            this.tbTotal_AUD.Height = 0.25F;
            this.tbTotal_AUD.Left = 6.479F;
            this.tbTotal_AUD.Name = "tbTotal_AUD";
            this.tbTotal_AUD.OutputFormat = "#,###";
            this.tbTotal_AUD.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: center; vertical-align: bottom; white-space: inherit; ddo-char" +
    "-set: 0";
            this.tbTotal_AUD.Text = null;
            this.tbTotal_AUD.Top = 3.046F;
            this.tbTotal_AUD.Width = 1.2F;
            // 
            // tbTotal_KRW
            // 
            this.tbTotal_KRW.Height = 0.25F;
            this.tbTotal_KRW.Left = 7.679F;
            this.tbTotal_KRW.Name = "tbTotal_KRW";
            this.tbTotal_KRW.OutputFormat = "#,###";
            this.tbTotal_KRW.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: center; vertical-align: bottom; white-space: inherit; ddo-char" +
    "-set: 0";
            this.tbTotal_KRW.Text = null;
            this.tbTotal_KRW.Top = 3.046F;
            this.tbTotal_KRW.Width = 1.2F;
            // 
            // tbTotalExp_HKD
            // 
            this.tbTotalExp_HKD.Height = 0.25F;
            this.tbTotalExp_HKD.Left = 11.279F;
            this.tbTotalExp_HKD.Name = "tbTotalExp_HKD";
            this.tbTotalExp_HKD.OutputFormat = "#,###";
            this.tbTotalExp_HKD.Style = "background-color: #EEECE1; font-family: Cambria; font-size: 9.75pt; font-weight: " +
    "bold; text-align: center; vertical-align: bottom; white-space: inherit; ddo-char" +
    "-set: 0";
            this.tbTotalExp_HKD.Text = null;
            this.tbTotalExp_HKD.Top = 3.046F;
            this.tbTotalExp_HKD.Width = 1.200001F;
            // 
            // line12
            // 
            this.line12.Height = 0F;
            this.line12.Left = 0.142F;
            this.line12.LineWeight = 1F;
            this.line12.Name = "line12";
            this.line12.Top = 3.336F;
            this.line12.Width = 12.347F;
            this.line12.X1 = 0.142F;
            this.line12.X2 = 12.489F;
            this.line12.Y1 = 3.336F;
            this.line12.Y2 = 3.336F;
            // 
            // line13
            // 
            this.line13.Height = 0F;
            this.line13.Left = 0.142F;
            this.line13.LineWeight = 1F;
            this.line13.Name = "line13";
            this.line13.Top = 3.296F;
            this.line13.Width = 12.347F;
            this.line13.X1 = 0.142F;
            this.line13.X2 = 12.489F;
            this.line13.Y1 = 3.296F;
            this.line13.Y2 = 3.296F;
            // 
            // line7
            // 
            this.line7.Height = 3.273498F;
            this.line7.Left = 7.684001F;
            this.line7.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line7.LineWeight = 2F;
            this.line7.Name = "line7";
            this.line7.Top = 0.06250213F;
            this.line7.Width = 9.536743E-07F;
            this.line7.X1 = 7.684002F;
            this.line7.X2 = 7.684001F;
            this.line7.Y1 = 0.06250213F;
            this.line7.Y2 = 3.336F;
            // 
            // line2
            // 
            this.line2.Height = 3.26F;
            this.line2.Left = 12.489F;
            this.line2.LineWeight = 1F;
            this.line2.Name = "line2";
            this.line2.Top = 0.0760003F;
            this.line2.Width = 0F;
            this.line2.X1 = 12.489F;
            this.line2.X2 = 12.489F;
            this.line2.Y1 = 0.0760003F;
            this.line2.Y2 = 3.336F;
            // 
            // line10
            // 
            this.line10.Height = 0.0004979968F;
            this.line10.Left = 1.704001F;
            this.line10.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line10.LineWeight = 2F;
            this.line10.Name = "line10";
            this.line10.Top = 0.7975021F;
            this.line10.Width = 10.785F;
            this.line10.X1 = 12.489F;
            this.line10.X2 = 1.704001F;
            this.line10.Y1 = 0.7980001F;
            this.line10.Y2 = 0.7975021F;
            // 
            // txtVietnamExp
            // 
            this.txtVietnamExp.Height = 0.25F;
            this.txtVietnamExp.Left = 0.1520003F;
            this.txtVietnamExp.Name = "txtVietnamExp";
            this.txtVietnamExp.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: left; ver" +
    "tical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.txtVietnamExp.Text = "越南";
            this.txtVietnamExp.Top = 2.546F;
            this.txtVietnamExp.Width = 1.542001F;
            // 
            // tbVietnamShare_HKD
            // 
            this.tbVietnamShare_HKD.Height = 0.25F;
            this.tbVietnamShare_HKD.Left = 1.694F;
            this.tbVietnamShare_HKD.Name = "tbVietnamShare_HKD";
            this.tbVietnamShare_HKD.OutputFormat = "#,###";
            this.tbVietnamShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbVietnamShare_HKD.Text = null;
            this.tbVietnamShare_HKD.Top = 2.5455F;
            this.tbVietnamShare_HKD.Width = 1.2F;
            // 
            // tbVietnamNonShare_HKD
            // 
            this.tbVietnamNonShare_HKD.Height = 0.25F;
            this.tbVietnamNonShare_HKD.Left = 2.884001F;
            this.tbVietnamNonShare_HKD.Name = "tbVietnamNonShare_HKD";
            this.tbVietnamNonShare_HKD.OutputFormat = "#,###";
            this.tbVietnamNonShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbVietnamNonShare_HKD.Text = null;
            this.tbVietnamNonShare_HKD.Top = 2.546F;
            this.tbVietnamNonShare_HKD.Width = 1.2F;
            // 
            // tbVietnam_CNY
            // 
            this.tbVietnam_CNY.Height = 0.25F;
            this.tbVietnam_CNY.Left = 4.084F;
            this.tbVietnam_CNY.Name = "tbVietnam_CNY";
            this.tbVietnam_CNY.OutputFormat = "#,###";
            this.tbVietnam_CNY.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbVietnam_CNY.Text = null;
            this.tbVietnam_CNY.Top = 2.545501F;
            this.tbVietnam_CNY.Width = 1.2F;
            // 
            // tbVietnam_PHP
            // 
            this.tbVietnam_PHP.Height = 0.25F;
            this.tbVietnam_PHP.Left = 5.279001F;
            this.tbVietnam_PHP.Name = "tbVietnam_PHP";
            this.tbVietnam_PHP.OutputFormat = "#,###";
            this.tbVietnam_PHP.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbVietnam_PHP.Text = null;
            this.tbVietnam_PHP.Top = 2.544501F;
            this.tbVietnam_PHP.Width = 1.2F;
            // 
            // tbVietnam_AUD
            // 
            this.tbVietnam_AUD.Height = 0.25F;
            this.tbVietnam_AUD.Left = 6.479F;
            this.tbVietnam_AUD.Name = "tbVietnam_AUD";
            this.tbVietnam_AUD.OutputFormat = "#,###";
            this.tbVietnam_AUD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbVietnam_AUD.Text = null;
            this.tbVietnam_AUD.Top = 2.545501F;
            this.tbVietnam_AUD.Width = 1.2F;
            // 
            // tbVietnam_KRW
            // 
            this.tbVietnam_KRW.Height = 0.25F;
            this.tbVietnam_KRW.Left = 7.679001F;
            this.tbVietnam_KRW.Name = "tbVietnam_KRW";
            this.tbVietnam_KRW.OutputFormat = "#,###";
            this.tbVietnam_KRW.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbVietnam_KRW.Text = null;
            this.tbVietnam_KRW.Top = 2.547F;
            this.tbVietnam_KRW.Width = 1.2F;
            // 
            // line9
            // 
            this.line9.Height = 2.546F;
            this.line9.Left = 2.884F;
            this.line9.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line9.LineWeight = 2F;
            this.line9.Name = "line9";
            this.line9.Top = 0.79F;
            this.line9.Width = 0F;
            this.line9.X1 = 2.884F;
            this.line9.X2 = 2.884F;
            this.line9.Y1 = 0.79F;
            this.line9.Y2 = 3.336F;
            // 
            // tbMacauExp_TWD
            // 
            this.tbMacauExp_TWD.Height = 0.25F;
            this.tbMacauExp_TWD.Left = 8.889001F;
            this.tbMacauExp_TWD.Name = "tbMacauExp_TWD";
            this.tbMacauExp_TWD.OutputFormat = "#,###";
            this.tbMacauExp_TWD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauExp_TWD.Text = null;
            this.tbMacauExp_TWD.Top = 1.294999F;
            this.tbMacauExp_TWD.Width = 1.2F;
            // 
            // tbMacauCardExp_TWD
            // 
            this.tbMacauCardExp_TWD.Height = 0.25F;
            this.tbMacauCardExp_TWD.Left = 8.889001F;
            this.tbMacauCardExp_TWD.Name = "tbMacauCardExp_TWD";
            this.tbMacauCardExp_TWD.OutputFormat = "#,###";
            this.tbMacauCardExp_TWD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauCardExp_TWD.Text = null;
            this.tbMacauCardExp_TWD.Top = 1.545F;
            this.tbMacauCardExp_TWD.Width = 1.2F;
            // 
            // tbAust_TWD
            // 
            this.tbAust_TWD.Height = 0.25F;
            this.tbAust_TWD.Left = 8.889001F;
            this.tbAust_TWD.Name = "tbAust_TWD";
            this.tbAust_TWD.OutputFormat = "#,###";
            this.tbAust_TWD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbAust_TWD.Text = null;
            this.tbAust_TWD.Top = 2.045F;
            this.tbAust_TWD.Width = 1.2F;
            // 
            // tbPhilippines_TWD
            // 
            this.tbPhilippines_TWD.Height = 0.25F;
            this.tbPhilippines_TWD.Left = 8.889001F;
            this.tbPhilippines_TWD.Name = "tbPhilippines_TWD";
            this.tbPhilippines_TWD.OutputFormat = "#,###";
            this.tbPhilippines_TWD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbPhilippines_TWD.Text = null;
            this.tbPhilippines_TWD.Top = 1.795F;
            this.tbPhilippines_TWD.Width = 1.2F;
            // 
            // tbKorea_TWD
            // 
            this.tbKorea_TWD.Height = 0.25F;
            this.tbKorea_TWD.Left = 8.889001F;
            this.tbKorea_TWD.Name = "tbKorea_TWD";
            this.tbKorea_TWD.OutputFormat = "#,###";
            this.tbKorea_TWD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbKorea_TWD.Text = null;
            this.tbKorea_TWD.Top = 2.295F;
            this.tbKorea_TWD.Width = 1.2F;
            // 
            // tbVietnam_TWD
            // 
            this.tbVietnam_TWD.Height = 0.25F;
            this.tbVietnam_TWD.Left = 8.889001F;
            this.tbVietnam_TWD.Name = "tbVietnam_TWD";
            this.tbVietnam_TWD.OutputFormat = "#,###";
            this.tbVietnam_TWD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbVietnam_TWD.Text = null;
            this.tbVietnam_TWD.Top = 2.542498F;
            this.tbVietnam_TWD.Width = 1.2F;
            // 
            // txtCambodiaExp
            // 
            this.txtCambodiaExp.Height = 0.25F;
            this.txtCambodiaExp.Left = 0.142F;
            this.txtCambodiaExp.Name = "txtCambodiaExp";
            this.txtCambodiaExp.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: left; ver" +
    "tical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.txtCambodiaExp.Text = "柬埔寨";
            this.txtCambodiaExp.Top = 2.796F;
            this.txtCambodiaExp.Width = 1.542001F;
            // 
            // tbCambodiaShare_HKD
            // 
            this.tbCambodiaShare_HKD.Height = 0.25F;
            this.tbCambodiaShare_HKD.Left = 1.694F;
            this.tbCambodiaShare_HKD.Name = "tbCambodiaShare_HKD";
            this.tbCambodiaShare_HKD.OutputFormat = "#,###";
            this.tbCambodiaShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbCambodiaShare_HKD.Text = null;
            this.tbCambodiaShare_HKD.Top = 2.796F;
            this.tbCambodiaShare_HKD.Width = 1.2F;
            // 
            // tbCambodiaNonShare_HKD
            // 
            this.tbCambodiaNonShare_HKD.Height = 0.25F;
            this.tbCambodiaNonShare_HKD.Left = 2.894F;
            this.tbCambodiaNonShare_HKD.Name = "tbCambodiaNonShare_HKD";
            this.tbCambodiaNonShare_HKD.OutputFormat = "#,###";
            this.tbCambodiaNonShare_HKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbCambodiaNonShare_HKD.Text = null;
            this.tbCambodiaNonShare_HKD.Top = 2.796F;
            this.tbCambodiaNonShare_HKD.Width = 1.2F;
            // 
            // tbCambodia_CNY
            // 
            this.tbCambodia_CNY.Height = 0.25F;
            this.tbCambodia_CNY.Left = 4.084F;
            this.tbCambodia_CNY.Name = "tbCambodia_CNY";
            this.tbCambodia_CNY.OutputFormat = "#,###";
            this.tbCambodia_CNY.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbCambodia_CNY.Text = null;
            this.tbCambodia_CNY.Top = 2.796F;
            this.tbCambodia_CNY.Width = 1.2F;
            // 
            // tbCambodia_PHP
            // 
            this.tbCambodia_PHP.Height = 0.25F;
            this.tbCambodia_PHP.Left = 5.279F;
            this.tbCambodia_PHP.Name = "tbCambodia_PHP";
            this.tbCambodia_PHP.OutputFormat = "#,###";
            this.tbCambodia_PHP.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbCambodia_PHP.Text = null;
            this.tbCambodia_PHP.Top = 2.796F;
            this.tbCambodia_PHP.Width = 1.2F;
            // 
            // tbCambodia_AUD
            // 
            this.tbCambodia_AUD.Height = 0.25F;
            this.tbCambodia_AUD.Left = 6.479F;
            this.tbCambodia_AUD.Name = "tbCambodia_AUD";
            this.tbCambodia_AUD.OutputFormat = "#,###";
            this.tbCambodia_AUD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbCambodia_AUD.Text = null;
            this.tbCambodia_AUD.Top = 2.796F;
            this.tbCambodia_AUD.Width = 1.2F;
            // 
            // tbCambodia_KRW
            // 
            this.tbCambodia_KRW.Height = 0.25F;
            this.tbCambodia_KRW.Left = 7.679F;
            this.tbCambodia_KRW.Name = "tbCambodia_KRW";
            this.tbCambodia_KRW.OutputFormat = "#,###";
            this.tbCambodia_KRW.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbCambodia_KRW.Text = null;
            this.tbCambodia_KRW.Top = 2.796F;
            this.tbCambodia_KRW.Width = 1.2F;
            // 
            // tbCambodia_TWD
            // 
            this.tbCambodia_TWD.Height = 0.25F;
            this.tbCambodia_TWD.Left = 8.889F;
            this.tbCambodia_TWD.Name = "tbCambodia_TWD";
            this.tbCambodia_TWD.OutputFormat = "#,###";
            this.tbCambodia_TWD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbCambodia_TWD.Text = null;
            this.tbCambodia_TWD.Top = 2.796F;
            this.tbCambodia_TWD.Width = 1.2F;
            // 
            // tbCambodia_TotalHKD
            // 
            this.tbCambodia_TotalHKD.Height = 0.25F;
            this.tbCambodia_TotalHKD.Left = 11.279F;
            this.tbCambodia_TotalHKD.Name = "tbCambodia_TotalHKD";
            this.tbCambodia_TotalHKD.OutputFormat = "#,###";
            this.tbCambodia_TotalHKD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbCambodia_TotalHKD.Text = null;
            this.tbCambodia_TotalHKD.Top = 2.796F;
            this.tbCambodia_TotalHKD.Width = 1.2F;
            // 
            // tbMacau_USD
            // 
            this.tbMacau_USD.Height = 0.25F;
            this.tbMacau_USD.Left = 10.079F;
            this.tbMacau_USD.Name = "tbMacau_USD";
            this.tbMacau_USD.OutputFormat = "#,###";
            this.tbMacau_USD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacau_USD.Text = null;
            this.tbMacau_USD.Top = 1.059F;
            this.tbMacau_USD.Width = 1.2F;
            // 
            // tbMacauExp_USD
            // 
            this.tbMacauExp_USD.Height = 0.25F;
            this.tbMacauExp_USD.Left = 10.089F;
            this.tbMacauExp_USD.Name = "tbMacauExp_USD";
            this.tbMacauExp_USD.OutputFormat = "#,###";
            this.tbMacauExp_USD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauExp_USD.Text = null;
            this.tbMacauExp_USD.Top = 1.3F;
            this.tbMacauExp_USD.Width = 1.2F;
            // 
            // tbMacauCardExp_USD
            // 
            this.tbMacauCardExp_USD.Height = 0.25F;
            this.tbMacauCardExp_USD.Left = 10.089F;
            this.tbMacauCardExp_USD.Name = "tbMacauCardExp_USD";
            this.tbMacauCardExp_USD.OutputFormat = "#,###";
            this.tbMacauCardExp_USD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbMacauCardExp_USD.Text = null;
            this.tbMacauCardExp_USD.Top = 1.557F;
            this.tbMacauCardExp_USD.Width = 1.2F;
            // 
            // tbPhilippines_USD
            // 
            this.tbPhilippines_USD.Height = 0.25F;
            this.tbPhilippines_USD.Left = 10.089F;
            this.tbPhilippines_USD.Name = "tbPhilippines_USD";
            this.tbPhilippines_USD.OutputFormat = "#,###";
            this.tbPhilippines_USD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbPhilippines_USD.Text = null;
            this.tbPhilippines_USD.Top = 1.807F;
            this.tbPhilippines_USD.Width = 1.2F;
            // 
            // tbAust_USD
            // 
            this.tbAust_USD.Height = 0.25F;
            this.tbAust_USD.Left = 10.079F;
            this.tbAust_USD.Name = "tbAust_USD";
            this.tbAust_USD.OutputFormat = "#,###";
            this.tbAust_USD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbAust_USD.Text = null;
            this.tbAust_USD.Top = 2.05F;
            this.tbAust_USD.Width = 1.2F;
            // 
            // tbKorea_USD
            // 
            this.tbKorea_USD.Height = 0.25F;
            this.tbKorea_USD.Left = 10.079F;
            this.tbKorea_USD.Name = "tbKorea_USD";
            this.tbKorea_USD.OutputFormat = "#,###";
            this.tbKorea_USD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbKorea_USD.Text = null;
            this.tbKorea_USD.Top = 2.3F;
            this.tbKorea_USD.Width = 1.2F;
            // 
            // tbVietnam_USD
            // 
            this.tbVietnam_USD.Height = 0.25F;
            this.tbVietnam_USD.Left = 10.079F;
            this.tbVietnam_USD.Name = "tbVietnam_USD";
            this.tbVietnam_USD.OutputFormat = "#,###";
            this.tbVietnam_USD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbVietnam_USD.Text = null;
            this.tbVietnam_USD.Top = 2.55F;
            this.tbVietnam_USD.Width = 1.2F;
            // 
            // tbCambodia_USD
            // 
            this.tbCambodia_USD.Height = 0.25F;
            this.tbCambodia_USD.Left = 10.089F;
            this.tbCambodia_USD.Name = "tbCambodia_USD";
            this.tbCambodia_USD.OutputFormat = "#,###";
            this.tbCambodia_USD.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.tbCambodia_USD.Text = null;
            this.tbCambodia_USD.Top = 2.7926F;
            this.tbCambodia_USD.Width = 1.2F;
            // 
            // textBox27
            // 
            this.textBox27.Height = 0.25F;
            this.textBox27.Left = 10.089F;
            this.textBox27.Name = "textBox27";
            this.textBox27.Style = "font-family: Cambria; font-size: 9.75pt; font-weight: bold; text-align: center; v" +
    "ertical-align: bottom; white-space: inherit; ddo-char-set: 0";
            this.textBox27.Text = "USD";
            this.textBox27.Top = 0.057F;
            this.textBox27.Width = 1.2F;
            // 
            // textBox28
            // 
            this.textBox28.DataField = "=\"(HKD 1 : USD \" + param: pUSDRate + \")\"";
            this.textBox28.Height = 0.4929999F;
            this.textBox28.Left = 10.089F;
            this.textBox28.Name = "textBox28";
            this.textBox28.Style = "font-family: 微軟正黑體; font-size: 8.25pt; font-style: italic; font-weight: normal; t" +
    "ext-align: center; text-justify: auto; vertical-align: middle; white-space: inhe" +
    "rit; ddo-char-set: 0";
            this.textBox28.Text = "(HKD 1 : USD @USDRate)";
            this.textBox28.Top = 0.305F;
            this.textBox28.Width = 1.2F;
            // 
            // line14
            // 
            this.line14.Height = 0.005999908F;
            this.line14.Left = 0.142F;
            this.line14.LineWeight = 1F;
            this.line14.Name = "line14";
            this.line14.Top = 0.048F;
            this.line14.Width = 12.347F;
            this.line14.X1 = 0.142F;
            this.line14.X2 = 12.489F;
            this.line14.Y1 = 0.048F;
            this.line14.Y2 = 0.05399991F;
            // 
            // line15
            // 
            this.line15.Height = 0F;
            this.line15.Left = 0.142F;
            this.line15.LineWeight = 1F;
            this.line15.Name = "line15";
            this.line15.Top = 1.057F;
            this.line15.Width = 12.337F;
            this.line15.X1 = 0.142F;
            this.line15.X2 = 12.479F;
            this.line15.Y1 = 1.057F;
            this.line15.Y2 = 1.057F;
            // 
            // line1
            // 
            this.line1.Height = 3.282F;
            this.line1.Left = 0.1420003F;
            this.line1.LineWeight = 1F;
            this.line1.Name = "line1";
            this.line1.Top = 0.05400008F;
            this.line1.Width = 0F;
            this.line1.X1 = 0.1420003F;
            this.line1.X2 = 0.1420003F;
            this.line1.Y1 = 0.05400008F;
            this.line1.Y2 = 3.336F;
            // 
            // line4
            // 
            this.line4.Height = 3.269498F;
            this.line4.Left = 4.083999F;
            this.line4.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line4.LineWeight = 2F;
            this.line4.Name = "line4";
            this.line4.Top = 0.06650222F;
            this.line4.Width = 1.907349E-06F;
            this.line4.X1 = 4.084001F;
            this.line4.X2 = 4.083999F;
            this.line4.Y1 = 0.06650222F;
            this.line4.Y2 = 3.336F;
            // 
            // line5
            // 
            this.line5.Height = 3.269498F;
            this.line5.Left = 5.279001F;
            this.line5.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line5.LineWeight = 2F;
            this.line5.Name = "line5";
            this.line5.Top = 0.06650222F;
            this.line5.Width = 0.005000591F;
            this.line5.X1 = 5.279001F;
            this.line5.X2 = 5.284002F;
            this.line5.Y1 = 0.06650222F;
            this.line5.Y2 = 3.336F;
            // 
            // line8
            // 
            this.line8.Height = 3.269F;
            this.line8.Left = 8.879001F;
            this.line8.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line8.LineWeight = 2F;
            this.line8.Name = "line8";
            this.line8.Top = 0.06700008F;
            this.line8.Width = 0F;
            this.line8.X1 = 8.879001F;
            this.line8.X2 = 8.879001F;
            this.line8.Y1 = 0.06700008F;
            this.line8.Y2 = 3.336F;
            // 
            // line16
            // 
            this.line16.Height = 3.281F;
            this.line16.Left = 10.089F;
            this.line16.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line16.LineWeight = 2F;
            this.line16.Name = "line16";
            this.line16.Top = 0.05500008F;
            this.line16.Width = 0F;
            this.line16.X1 = 10.089F;
            this.line16.X2 = 10.089F;
            this.line16.Y1 = 0.05500008F;
            this.line16.Y2 = 3.336F;
            // 
            // line3
            // 
            this.line3.Height = 3.282498F;
            this.line3.Left = 1.694F;
            this.line3.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line3.LineWeight = 2F;
            this.line3.Name = "line3";
            this.line3.Top = 0.05350202F;
            this.line3.Width = 0F;
            this.line3.X1 = 1.694F;
            this.line3.X2 = 1.694F;
            this.line3.Y1 = 0.05350202F;
            this.line3.Y2 = 3.336F;
            // 
            // line11
            // 
            this.line11.Height = 0F;
            this.line11.Left = 0.152F;
            this.line11.LineWeight = 1F;
            this.line11.Name = "line11";
            this.line11.Top = 3.046F;
            this.line11.Width = 12.337F;
            this.line11.X1 = 0.152F;
            this.line11.X2 = 12.489F;
            this.line11.Y1 = 3.046F;
            this.line11.Y2 = 3.046F;
            // 
            // line6
            // 
            this.line6.Height = 3.275498F;
            this.line6.Left = 6.484F;
            this.line6.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line6.LineWeight = 2F;
            this.line6.Name = "line6";
            this.line6.Top = 0.06050203F;
            this.line6.Width = 2.861023E-06F;
            this.line6.X1 = 6.484003F;
            this.line6.X2 = 6.484F;
            this.line6.Y1 = 0.06050203F;
            this.line6.Y2 = 3.336F;
            // 
            // line17
            // 
            this.line17.Height = 3.281F;
            this.line17.Left = 11.289F;
            this.line17.LineStyle = DataDynamics.ActiveReports.LineStyle.Dash;
            this.line17.LineWeight = 2F;
            this.line17.Name = "line17";
            this.line17.Top = 0.063F;
            this.line17.Width = 0F;
            this.line17.X1 = 11.289F;
            this.line17.X2 = 11.289F;
            this.line17.Y1 = 0.063F;
            this.line17.Y2 = 3.344F;
            // 
            // detail
            // 
            this.detail.ColumnSpacing = 0F;
            this.detail.Height = 0F;
            this.detail.Name = "detail";
            this.detail.Format += new System.EventHandler(this.detail_Format);
            // 
            // pageFooter
            // 
            this.pageFooter.Height = 0F;
            this.pageFooter.Name = "pageFooter";
            // 
            // groupHeader1
            // 
            this.groupHeader1.DataField = "wDrinkGrp";
            this.groupHeader1.Height = 0F;
            this.groupHeader1.Name = "groupHeader1";
            // 
            // groupFooter1
            // 
            this.groupFooter1.Height = 0F;
            this.groupFooter1.Name = "groupFooter1";
            // 
            // reportHeader1
            // 
            this.reportHeader1.Controls.AddRange(new DataDynamics.ActiveReports.ARControl[] {
            this.ccTypeRatio,
            this.txtTitle,
            this.subReport1,
            this.ccLocatonRatio,
            this.picture1,
            this.txtMacau,
            this.txtPhilippines,
            this.txtAustralia,
            this.txtKorea,
            this.txtUnitedStates,
            this.txtItaly,
            this.txtCambodia,
            this.txtVietnam,
            this.txtMalaysia,
            this.txtSingapore,
            this.txtCzechRepublic,
            this.label6,
            this.label7,
            this.label11,
            this.label8,
            this.label16,
            this.label17,
            this.label18,
            this.label36,
            this.label37,
            this.label38,
            this.label2,
            this.label3,
            this.textBox8,
            this.label1,
            this.textBox7,
            this.tbTranditionalChinese,
            this.txtTranditionalChinese,
            this.tbSimplifiedChinese,
            this.txtSimplifiedChinese,
            this.tbEnglish,
            this.txtEnglish,
            this.txtKorean,
            this.tbKorean,
            this.txtJapanese,
            this.txtThailand,
            this.tbThailand,
            this.tbJapanese});
            this.reportHeader1.Height = 5.001584F;
            this.reportHeader1.Name = "reportHeader1";
            this.reportHeader1.Format += new System.EventHandler(this.reportHeader1_Format);
            // 
            // ccTypeRatio
            // 
            this.ccTypeRatio.AutoRefresh = true;
            this.ccTypeRatio.Backdrop = new DataDynamics.ActiveReports.Chart.BackdropItem(DataDynamics.ActiveReports.Chart.Graphics.GradientType.Vertical, System.Drawing.Color.White, System.Drawing.Color.Transparent);
            chartArea3.AntiAliasMode = DataDynamics.ActiveReports.Chart.Graphics.AntiAliasMode.Graphics;
            axis11.AxisType = DataDynamics.ActiveReports.Chart.AxisType.Categorical;
            axis11.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis11.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 1D, 0F, false);
            axis11.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis11.Title = "www";
            axis11.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis12.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis12.LabelsGap = 0;
            axis12.LabelsVisible = false;
            axis12.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None);
            axis12.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis12.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis12.Position = 0D;
            axis12.TickOffset = 0D;
            axis12.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis12.Visible = false;
            axis13.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis13.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 1D, 0F, true);
            axis13.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis13.Position = 0D;
            axis13.Title = "wwcw";
            axis13.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F), -90F);
            axis14.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis14.LabelsVisible = false;
            axis14.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None);
            axis14.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis14.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis14.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis14.Visible = false;
            axis15.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis15.LabelsGap = 0;
            axis15.LabelsVisible = false;
            axis15.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None);
            axis15.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis15.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis15.Position = 0D;
            axis15.TickOffset = 0D;
            axis15.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis15.Visible = false;
            chartArea3.Axes.AddRange(new DataDynamics.ActiveReports.Chart.AxisBase[] {
            axis11,
            axis12,
            axis13,
            axis14,
            axis15});
            chartArea3.Backdrop = new DataDynamics.ActiveReports.Chart.BackdropItem(DataDynamics.ActiveReports.Chart.Graphics.BackdropStyle.Transparent, System.Drawing.Color.White, System.Drawing.Color.White, DataDynamics.ActiveReports.Chart.Graphics.GradientType.Vertical, System.Drawing.Drawing2D.HatchStyle.DottedGrid, null, DataDynamics.ActiveReports.Chart.Graphics.PicturePutStyle.Stretched);
            chartArea3.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            chartArea3.Light = new DataDynamics.ActiveReports.Chart.Light(new DataDynamics.ActiveReports.Chart.Graphics.Point3d(10F, 40F, 20F), DataDynamics.ActiveReports.Chart.LightType.InfiniteDirectional, 0.3F);
            chartArea3.Name = "defaultArea";
            this.ccTypeRatio.ChartAreas.AddRange(new DataDynamics.ActiveReports.Chart.ChartArea[] {
            chartArea3});
            this.ccTypeRatio.ChartBorder = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            this.ccTypeRatio.Height = 3.5F;
            this.ccTypeRatio.Left = 3.992F;
            legend3.Alignment = DataDynamics.ActiveReports.Chart.Alignment.Right;
            legend3.Backdrop = new DataDynamics.ActiveReports.Chart.BackdropItem(System.Drawing.Color.White, ((byte)(128)));
            legend3.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(), 0, System.Drawing.Color.Black);
            legend3.DockArea = chartArea3;
            legend3.DockInsideArea = true;
            title9.Backdrop = new DataDynamics.ActiveReports.Chart.Graphics.Backdrop(DataDynamics.ActiveReports.Chart.Graphics.BackdropStyle.Transparent, System.Drawing.Color.White, System.Drawing.Color.White, DataDynamics.ActiveReports.Chart.Graphics.GradientType.Vertical, System.Drawing.Drawing2D.HatchStyle.DottedGrid, null, DataDynamics.ActiveReports.Chart.Graphics.PicturePutStyle.Stretched);
            title9.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            title9.DockArea = null;
            title9.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            title9.Name = "";
            title9.Text = "";
            legend3.Footer = title9;
            legend3.GridLayout = new DataDynamics.ActiveReports.Chart.GridLayout(0, 1);
            title10.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.White, 2), 0, System.Drawing.Color.Black);
            title10.DockArea = null;
            title10.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            title10.Name = "";
            title10.Text = "Legend";
            legend3.Header = title10;
            legend3.LabelsFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 10F));
            legend3.MarginX = 20;
            legend3.MarginY = 20;
            legend3.Name = "defaultLegend";
            legend3.Visible = false;
            this.ccTypeRatio.Legends.AddRange(new DataDynamics.ActiveReports.Chart.Legend[] {
            legend3});
            this.ccTypeRatio.Name = "ccTypeRatio";
            series3.AxisX = axis11;
            series3.AxisY = axis13;
            series3.ChartArea = chartArea3;
            series3.ColorPalette = DataDynamics.ActiveReports.Chart.ColorPalette.Default;
            series3.Legend = legend3;
            series3.LegendText = "";
            series3.Name = "Series1";
            series3.Properties = new DataDynamics.ActiveReports.Chart.CustomProperties(new DataDynamics.ActiveReports.Chart.KeyValuePair[] {
            new DataDynamics.ActiveReports.Chart.KeyValuePair("BorderLine", new DataDynamics.ActiveReports.Chart.Graphics.Line()),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Clockwise", true),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("OutsideLabels", true),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("HoleSize", 0F),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Marker", new DataDynamics.ActiveReports.Chart.Marker(10, DataDynamics.ActiveReports.Chart.MarkerStyle.None, new DataDynamics.ActiveReports.Chart.Graphics.Backdrop(), new DataDynamics.ActiveReports.Chart.Graphics.Line(), new DataDynamics.ActiveReports.Chart.LabelInfo(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Black, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Backdrop(), new DataDynamics.ActiveReports.Chart.FontInfo(), "{Pct:#}%", DataDynamics.ActiveReports.Chart.Alignment.TopLeft))),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Tooltip", new DataDynamics.ActiveReports.Chart.LabelInfo()),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Radius", 1F),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("BarType", DataDynamics.ActiveReports.Chart.BarType.Bar)});
            series3.Type = DataDynamics.ActiveReports.Chart.ChartType.Doughnut;
            series3.ValueMembersY = null;
            series3.ValueMemberX = null;
            this.ccTypeRatio.Series.AddRange(new DataDynamics.ActiveReports.Chart.Series[] {
            series3});
            title11.Alignment = DataDynamics.ActiveReports.Chart.Alignment.Center;
            title11.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            title11.DockArea = null;
            title11.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 16F, System.Drawing.FontStyle.Bold));
            title11.Name = "header";
            title11.Text = "";
            title11.Visible = false;
            title12.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            title12.DockArea = null;
            title12.Docking = DataDynamics.ActiveReports.Chart.DockType.Bottom;
            title12.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            title12.Name = "footer";
            title12.Text = "";
            this.ccTypeRatio.Titles.AddRange(new DataDynamics.ActiveReports.Chart.Title[] {
            title11,
            title12});
            this.ccTypeRatio.Top = 1.429F;
            this.ccTypeRatio.UIOptions = DataDynamics.ActiveReports.Chart.UIOptions.ForceHitTesting;
            this.ccTypeRatio.Width = 3.5F;
            // 
            // txtTitle
            // 
            this.txtTitle.Height = 0.8F;
            this.txtTitle.HyperLink = null;
            this.txtTitle.Left = 3.615F;
            this.txtTitle.Name = "txtTitle";
            this.txtTitle.Style = "color: #494529; font-family: 微軟正黑體; font-size: 20.25pt; font-weight: bold; text-a" +
    "lign: left; vertical-align: middle; ddo-char-set: 1";
            this.txtTitle.Text = "第七部份 - 戶口消費總結";
            this.txtTitle.Top = 0F;
            this.txtTitle.Width = 4.064F;
            // 
            // subReport1
            // 
            this.subReport1.CloseBorder = false;
            this.subReport1.Height = 2.552001F;
            this.subReport1.Left = 1.07F;
            this.subReport1.Name = "subReport1";
            this.subReport1.Report = null;
            this.subReport1.ReportName = "subReport1";
            this.subReport1.Top = 1.731F;
            this.subReport1.Width = 2.6F;
            // 
            // ccLocatonRatio
            // 
            this.ccLocatonRatio.AutoRefresh = true;
            this.ccLocatonRatio.Backdrop = new DataDynamics.ActiveReports.Chart.BackdropItem(DataDynamics.ActiveReports.Chart.Graphics.GradientType.Vertical, System.Drawing.Color.White, System.Drawing.Color.Transparent);
            chartArea4.AntiAliasMode = DataDynamics.ActiveReports.Chart.Graphics.AntiAliasMode.Graphics;
            axis16.AxisType = DataDynamics.ActiveReports.Chart.AxisType.Categorical;
            axis16.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis16.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 1D, 0F, false);
            axis16.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis16.Title = "www";
            axis16.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis17.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis17.LabelsGap = 0;
            axis17.LabelsVisible = false;
            axis17.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None);
            axis17.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis17.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis17.Position = 0D;
            axis17.TickOffset = 0D;
            axis17.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis17.Visible = false;
            axis18.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis18.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 1D, 0F, true);
            axis18.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis18.Position = 0D;
            axis18.Title = "wwcw";
            axis18.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F), -90F);
            axis19.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis19.LabelsVisible = false;
            axis19.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None);
            axis19.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis19.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis19.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis19.Visible = false;
            axis20.LabelFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis20.LabelsGap = 0;
            axis20.LabelsVisible = false;
            axis20.Line = new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None);
            axis20.MajorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis20.MinorTick = new DataDynamics.ActiveReports.Chart.Tick(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0D, 0F, false);
            axis20.Position = 0D;
            axis20.TickOffset = 0D;
            axis20.TitleFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            axis20.Visible = false;
            chartArea4.Axes.AddRange(new DataDynamics.ActiveReports.Chart.AxisBase[] {
            axis16,
            axis17,
            axis18,
            axis19,
            axis20});
            chartArea4.Backdrop = new DataDynamics.ActiveReports.Chart.BackdropItem(DataDynamics.ActiveReports.Chart.Graphics.BackdropStyle.Transparent, System.Drawing.Color.White, System.Drawing.Color.White, DataDynamics.ActiveReports.Chart.Graphics.GradientType.Vertical, System.Drawing.Drawing2D.HatchStyle.DottedGrid, null, DataDynamics.ActiveReports.Chart.Graphics.PicturePutStyle.Stretched);
            chartArea4.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            chartArea4.Light = new DataDynamics.ActiveReports.Chart.Light(new DataDynamics.ActiveReports.Chart.Graphics.Point3d(10F, 40F, 20F), DataDynamics.ActiveReports.Chart.LightType.InfiniteDirectional, 0.3F);
            chartArea4.Name = "defaultArea";
            this.ccLocatonRatio.ChartAreas.AddRange(new DataDynamics.ActiveReports.Chart.ChartArea[] {
            chartArea4});
            this.ccLocatonRatio.ChartBorder = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            this.ccLocatonRatio.Height = 3.5F;
            this.ccLocatonRatio.Left = 7.732F;
            legend4.Alignment = DataDynamics.ActiveReports.Chart.Alignment.Right;
            legend4.Backdrop = new DataDynamics.ActiveReports.Chart.BackdropItem(System.Drawing.Color.White, ((byte)(128)));
            legend4.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(), 0, System.Drawing.Color.Black);
            legend4.DockArea = chartArea4;
            legend4.DockInsideArea = true;
            title13.Backdrop = new DataDynamics.ActiveReports.Chart.Graphics.Backdrop(DataDynamics.ActiveReports.Chart.Graphics.BackdropStyle.Transparent, System.Drawing.Color.White, System.Drawing.Color.White, DataDynamics.ActiveReports.Chart.Graphics.GradientType.Vertical, System.Drawing.Drawing2D.HatchStyle.DottedGrid, null, DataDynamics.ActiveReports.Chart.Graphics.PicturePutStyle.Stretched);
            title13.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            title13.DockArea = null;
            title13.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            title13.Name = "";
            title13.Text = "";
            legend4.Footer = title13;
            legend4.GridLayout = new DataDynamics.ActiveReports.Chart.GridLayout(0, 1);
            title14.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.White, 2), 0, System.Drawing.Color.Black);
            title14.DockArea = null;
            title14.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            title14.Name = "";
            title14.Text = "Legend";
            legend4.Header = title14;
            legend4.LabelsFont = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 10F));
            legend4.MarginX = 20;
            legend4.MarginY = 20;
            legend4.Name = "defaultLegend";
            legend4.Visible = false;
            this.ccLocatonRatio.Legends.AddRange(new DataDynamics.ActiveReports.Chart.Legend[] {
            legend4});
            this.ccLocatonRatio.Name = "ccLocatonRatio";
            series4.AxisX = axis16;
            series4.AxisY = axis18;
            series4.ChartArea = chartArea4;
            series4.ColorPalette = DataDynamics.ActiveReports.Chart.ColorPalette.Default;
            series4.Legend = legend4;
            series4.LegendText = "";
            series4.Name = "Series1";
            series4.Properties = new DataDynamics.ActiveReports.Chart.CustomProperties(new DataDynamics.ActiveReports.Chart.KeyValuePair[] {
            new DataDynamics.ActiveReports.Chart.KeyValuePair("BorderLine", new DataDynamics.ActiveReports.Chart.Graphics.Line()),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Clockwise", true),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("OutsideLabels", true),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("HoleSize", 0F),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Marker", new DataDynamics.ActiveReports.Chart.Marker(10, DataDynamics.ActiveReports.Chart.MarkerStyle.None, new DataDynamics.ActiveReports.Chart.Graphics.Backdrop(), new DataDynamics.ActiveReports.Chart.Graphics.Line(), new DataDynamics.ActiveReports.Chart.LabelInfo(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Black, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), new DataDynamics.ActiveReports.Chart.Graphics.Backdrop(), new DataDynamics.ActiveReports.Chart.FontInfo(), "{Pct:#}%", DataDynamics.ActiveReports.Chart.Alignment.TopLeft))),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Tooltip", new DataDynamics.ActiveReports.Chart.LabelInfo()),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("Radius", 1F),
            new DataDynamics.ActiveReports.Chart.KeyValuePair("BarType", DataDynamics.ActiveReports.Chart.BarType.Bar)});
            series4.Type = DataDynamics.ActiveReports.Chart.ChartType.Doughnut;
            series4.ValueMembersY = null;
            series4.ValueMemberX = null;
            this.ccLocatonRatio.Series.AddRange(new DataDynamics.ActiveReports.Chart.Series[] {
            series4});
            title15.Alignment = DataDynamics.ActiveReports.Chart.Alignment.Center;
            title15.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            title15.DockArea = null;
            title15.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 16F, System.Drawing.FontStyle.Bold));
            title15.Name = "header";
            title15.Text = "";
            title15.Visible = false;
            title16.Border = new DataDynamics.ActiveReports.Chart.Border(new DataDynamics.ActiveReports.Chart.Graphics.Line(System.Drawing.Color.Transparent, 0, DataDynamics.ActiveReports.Chart.Graphics.LineStyle.None), 0, System.Drawing.Color.Black);
            title16.DockArea = null;
            title16.Docking = DataDynamics.ActiveReports.Chart.DockType.Bottom;
            title16.Font = new DataDynamics.ActiveReports.Chart.FontInfo(System.Drawing.Color.Black, new System.Drawing.Font("Microsoft Sans Serif", 8F));
            title16.Name = "footer";
            title16.Text = "";
            this.ccLocatonRatio.Titles.AddRange(new DataDynamics.ActiveReports.Chart.Title[] {
            title15,
            title16});
            this.ccLocatonRatio.Top = 1.429F;
            this.ccLocatonRatio.UIOptions = DataDynamics.ActiveReports.Chart.UIOptions.ForceHitTesting;
            this.ccLocatonRatio.Width = 3.5F;
            // 
            // picture1
            // 
            this.picture1.Height = 0.8200001F;
            this.picture1.HyperLink = null;
            this.picture1.ImageData = ((System.IO.Stream)(resources.GetObject("picture1.ImageData")));
            this.picture1.Left = 10.579F;
            this.picture1.Name = "picture1";
            this.picture1.SizeMode = DataDynamics.ActiveReports.SizeModes.Zoom;
            this.picture1.Top = 0F;
            this.picture1.Width = 2F;
            // 
            // txtMacau
            // 
            this.txtMacau.Height = 0.479F;
            this.txtMacau.HyperLink = null;
            this.txtMacau.Left = 0F;
            this.txtMacau.Name = "txtMacau";
            this.txtMacau.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtMacau.Text = "澳門";
            this.txtMacau.Top = 0.8330001F;
            this.txtMacau.Width = 1.006F;
            // 
            // txtPhilippines
            // 
            this.txtPhilippines.Height = 0.479F;
            this.txtPhilippines.HyperLink = null;
            this.txtPhilippines.Left = 1.156F;
            this.txtPhilippines.Name = "txtPhilippines";
            this.txtPhilippines.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtPhilippines.Text = "菲律賓";
            this.txtPhilippines.Top = 0.8325001F;
            this.txtPhilippines.Width = 1.006F;
            // 
            // txtAustralia
            // 
            this.txtAustralia.Height = 0.479F;
            this.txtAustralia.HyperLink = null;
            this.txtAustralia.Left = 2.312F;
            this.txtAustralia.Name = "txtAustralia";
            this.txtAustralia.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtAustralia.Text = "澳洲";
            this.txtAustralia.Top = 0.8325001F;
            this.txtAustralia.Width = 1.006F;
            // 
            // txtKorea
            // 
            this.txtKorea.Height = 0.479F;
            this.txtKorea.HyperLink = null;
            this.txtKorea.Left = 3.474001F;
            this.txtKorea.Name = "txtKorea";
            this.txtKorea.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtKorea.Text = "韓國";
            this.txtKorea.Top = 0.8325001F;
            this.txtKorea.Width = 1.006F;
            // 
            // txtUnitedStates
            // 
            this.txtUnitedStates.Height = 0.479F;
            this.txtUnitedStates.HyperLink = null;
            this.txtUnitedStates.Left = 4.63F;
            this.txtUnitedStates.Name = "txtUnitedStates";
            this.txtUnitedStates.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtUnitedStates.Text = "美國";
            this.txtUnitedStates.Top = 0.8325001F;
            this.txtUnitedStates.Width = 1.006F;
            // 
            // txtItaly
            // 
            this.txtItaly.Height = 0.479F;
            this.txtItaly.HyperLink = null;
            this.txtItaly.Left = 5.786001F;
            this.txtItaly.Name = "txtItaly";
            this.txtItaly.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtItaly.Text = "意大利";
            this.txtItaly.Top = 0.8325001F;
            this.txtItaly.Width = 1.006F;
            // 
            // txtCambodia
            // 
            this.txtCambodia.Height = 0.479F;
            this.txtCambodia.HyperLink = null;
            this.txtCambodia.Left = 6.942F;
            this.txtCambodia.Name = "txtCambodia";
            this.txtCambodia.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; white-space: inherit" +
    "; ddo-char-set: 1";
            this.txtCambodia.Text = "柬埔寨";
            this.txtCambodia.Top = 0.8325001F;
            this.txtCambodia.Width = 1.006F;
            // 
            // txtVietnam
            // 
            this.txtVietnam.Height = 0.479F;
            this.txtVietnam.HyperLink = null;
            this.txtVietnam.Left = 9.254F;
            this.txtVietnam.Name = "txtVietnam";
            this.txtVietnam.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtVietnam.Text = "越南";
            this.txtVietnam.Top = 0.8325001F;
            this.txtVietnam.Width = 1.006F;
            // 
            // txtMalaysia
            // 
            this.txtMalaysia.Height = 0.479F;
            this.txtMalaysia.HyperLink = null;
            this.txtMalaysia.Left = 8.098001F;
            this.txtMalaysia.Name = "txtMalaysia";
            this.txtMalaysia.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtMalaysia.Text = "馬來西亞";
            this.txtMalaysia.Top = 0.8325001F;
            this.txtMalaysia.Width = 1.006F;
            // 
            // txtSingapore
            // 
            this.txtSingapore.Height = 0.479F;
            this.txtSingapore.HyperLink = null;
            this.txtSingapore.Left = 10.41F;
            this.txtSingapore.Name = "txtSingapore";
            this.txtSingapore.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtSingapore.Text = "新加坡";
            this.txtSingapore.Top = 0.8325001F;
            this.txtSingapore.Width = 1.006F;
            // 
            // txtCzechRepublic
            // 
            this.txtCzechRepublic.Height = 0.479F;
            this.txtCzechRepublic.HyperLink = null;
            this.txtCzechRepublic.Left = 11.573F;
            this.txtCzechRepublic.Name = "txtCzechRepublic";
            this.txtCzechRepublic.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.txtCzechRepublic.Text = "捷克";
            this.txtCzechRepublic.Top = 0.8325001F;
            this.txtCzechRepublic.Width = 1.006F;
            // 
            // label6
            // 
            this.label6.Height = 0.479F;
            this.label6.HyperLink = null;
            this.label6.Left = 1.006F;
            this.label6.Name = "label6";
            this.label6.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label6.Text = "。";
            this.label6.Top = 0.8325001F;
            this.label6.Width = 0.15F;
            // 
            // label7
            // 
            this.label7.Height = 0.479F;
            this.label7.HyperLink = null;
            this.label7.Left = 2.162F;
            this.label7.Name = "label7";
            this.label7.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label7.Text = "。";
            this.label7.Top = 0.8325001F;
            this.label7.Width = 0.15F;
            // 
            // label11
            // 
            this.label11.Height = 0.479F;
            this.label11.HyperLink = null;
            this.label11.Left = 3.324F;
            this.label11.Name = "label11";
            this.label11.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label11.Text = "。";
            this.label11.Top = 0.8325001F;
            this.label11.Width = 0.15F;
            // 
            // label8
            // 
            this.label8.Height = 0.479F;
            this.label8.HyperLink = null;
            this.label8.Left = 4.480001F;
            this.label8.Name = "label8";
            this.label8.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label8.Text = "。";
            this.label8.Top = 0.8325001F;
            this.label8.Width = 0.15F;
            // 
            // label16
            // 
            this.label16.Height = 0.479F;
            this.label16.HyperLink = null;
            this.label16.Left = 5.635999F;
            this.label16.Name = "label16";
            this.label16.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label16.Text = "。";
            this.label16.Top = 0.8325001F;
            this.label16.Width = 0.15F;
            // 
            // label17
            // 
            this.label17.Height = 0.479F;
            this.label17.HyperLink = null;
            this.label17.Left = 6.792F;
            this.label17.Name = "label17";
            this.label17.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label17.Text = "。";
            this.label17.Top = 0.8325001F;
            this.label17.Width = 0.15F;
            // 
            // label18
            // 
            this.label18.Height = 0.479F;
            this.label18.HyperLink = null;
            this.label18.Left = 7.948F;
            this.label18.Name = "label18";
            this.label18.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label18.Text = "。";
            this.label18.Top = 0.8325001F;
            this.label18.Width = 0.15F;
            // 
            // label36
            // 
            this.label36.Height = 0.479F;
            this.label36.HyperLink = null;
            this.label36.Left = 9.104F;
            this.label36.Name = "label36";
            this.label36.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label36.Text = "。";
            this.label36.Top = 0.8325001F;
            this.label36.Width = 0.15F;
            // 
            // label37
            // 
            this.label37.Height = 0.479F;
            this.label37.HyperLink = null;
            this.label37.Left = 10.26F;
            this.label37.Name = "label37";
            this.label37.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label37.Text = "。";
            this.label37.Top = 0.8325001F;
            this.label37.Width = 0.15F;
            // 
            // label38
            // 
            this.label38.Height = 0.479F;
            this.label38.HyperLink = null;
            this.label38.Left = 11.423F;
            this.label38.Name = "label38";
            this.label38.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 13pt; fon" +
    "t-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 1";
            this.label38.Text = "。";
            this.label38.Top = 0.8325001F;
            this.label38.Width = 0.15F;
            // 
            // label2
            // 
            this.label2.DataField = "=param: pMonth";
            this.label2.Height = 0.4F;
            this.label2.HyperLink = null;
            this.label2.Left = 0F;
            this.label2.Name = "label2";
            this.label2.Style = "color: #C4BD97; font-family: 微軟正黑體; font-size: 15.75pt; font-weight: bold; text-a" +
    "lign: center; vertical-align: middle; ddo-char-set: 136";
            this.label2.Text = "@pMonth";
            this.label2.Top = 0F;
            this.label2.Width = 1.5F;
            // 
            // label3
            // 
            this.label3.DataField = "=param: pYear";
            this.label3.Height = 0.4F;
            this.label3.HyperLink = null;
            this.label3.Left = 0F;
            this.label3.Name = "label3";
            this.label3.Style = "color: #C4BD97; font-family: 微軟正黑體; font-size: 15.75pt; font-weight: bold; text-a" +
    "lign: center; vertical-align: middle; ddo-char-set: 136";
            this.label3.Text = "@pYear";
            this.label3.Top = 0.4F;
            this.label3.Width = 1.5F;
            // 
            // textBox8
            // 
            this.textBox8.DataField = "=param: pAgentCode";
            this.textBox8.Height = 0.2F;
            this.textBox8.Left = 1.5F;
            this.textBox8.MultiLine = false;
            this.textBox8.Name = "textBox8";
            this.textBox8.Style = "background-color: #494529; color: White; font-family: 微軟正黑體; font-size: 11.25pt; " +
    "text-align: center; vertical-align: middle; ddo-char-set: 136";
            this.textBox8.Text = "@pAgentCode";
            this.textBox8.Top = 0.404F;
            this.textBox8.Width = 2F;
            // 
            // label1
            // 
            this.label1.DataField = "=param: pAgentCName";
            this.label1.Height = 0.4F;
            this.label1.HyperLink = null;
            this.label1.Left = 1.5F;
            this.label1.Name = "label1";
            this.label1.Style = "background-color: #C4BD97; color: White; font-family: 微軟正黑體; font-size: 15.75pt; " +
    "font-weight: bold; text-align: center; vertical-align: middle; ddo-char-set: 136" +
    "";
            this.label1.Text = "@pAgentCName";
            this.label1.Top = 0F;
            this.label1.Width = 2F;
            // 
            // textBox7
            // 
            this.textBox7.DataField = "=param: pAccountType";
            this.textBox7.Height = 0.2F;
            this.textBox7.Left = 1.5F;
            this.textBox7.MultiLine = false;
            this.textBox7.Name = "textBox7";
            this.textBox7.Style = "background-color: #494529; color: White; font-family: 微軟正黑體; font-size: 12pt; tex" +
    "t-align: center; vertical-align: middle; ddo-char-set: 136";
            this.textBox7.Text = "@pAccountType";
            this.textBox7.Top = 0.6000001F;
            this.textBox7.Width = 2F;
            // 
            // tbTranditionalChinese
            // 
            this.tbTranditionalChinese.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbTranditionalChinese.Height = 0.19F;
            this.tbTranditionalChinese.Left = 7.679F;
            this.tbTranditionalChinese.MultiLine = false;
            this.tbTranditionalChinese.Name = "tbTranditionalChinese";
            this.tbTranditionalChinese.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbTranditionalChinese.Text = "✓";
            this.tbTranditionalChinese.Top = 1.490116E-08F;
            this.tbTranditionalChinese.Width = 0.19F;
            // 
            // txtTranditionalChinese
            // 
            this.txtTranditionalChinese.Height = 0.19F;
            this.txtTranditionalChinese.Left = 7.948F;
            this.txtTranditionalChinese.MultiLine = false;
            this.txtTranditionalChinese.Name = "txtTranditionalChinese";
            this.txtTranditionalChinese.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtTranditionalChinese.Text = "繁體中文";
            this.txtTranditionalChinese.Top = 1.490116E-08F;
            this.txtTranditionalChinese.Width = 1.562999F;
            // 
            // tbSimplifiedChinese
            // 
            this.tbSimplifiedChinese.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbSimplifiedChinese.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbSimplifiedChinese.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbSimplifiedChinese.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbSimplifiedChinese.Height = 0.19F;
            this.tbSimplifiedChinese.Left = 7.679F;
            this.tbSimplifiedChinese.MultiLine = false;
            this.tbSimplifiedChinese.Name = "tbSimplifiedChinese";
            this.tbSimplifiedChinese.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbSimplifiedChinese.Text = null;
            this.tbSimplifiedChinese.Top = 0.21F;
            this.tbSimplifiedChinese.Width = 0.19F;
            // 
            // txtSimplifiedChinese
            // 
            this.txtSimplifiedChinese.Height = 0.19F;
            this.txtSimplifiedChinese.Left = 7.948F;
            this.txtSimplifiedChinese.MultiLine = false;
            this.txtSimplifiedChinese.Name = "txtSimplifiedChinese";
            this.txtSimplifiedChinese.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtSimplifiedChinese.Text = "簡體中文";
            this.txtSimplifiedChinese.Top = 0.21F;
            this.txtSimplifiedChinese.Width = 1.562999F;
            // 
            // tbEnglish
            // 
            this.tbEnglish.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbEnglish.Height = 0.19F;
            this.tbEnglish.Left = 7.679F;
            this.tbEnglish.MultiLine = false;
            this.tbEnglish.Name = "tbEnglish";
            this.tbEnglish.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbEnglish.Text = null;
            this.tbEnglish.Top = 0.42F;
            this.tbEnglish.Width = 0.19F;
            // 
            // txtEnglish
            // 
            this.txtEnglish.Height = 0.19F;
            this.txtEnglish.Left = 7.948F;
            this.txtEnglish.MultiLine = false;
            this.txtEnglish.Name = "txtEnglish";
            this.txtEnglish.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtEnglish.Text = "English";
            this.txtEnglish.Top = 0.42F;
            this.txtEnglish.Width = 1.562999F;
            // 
            // txtKorean
            // 
            this.txtKorean.Height = 0.19F;
            this.txtKorean.Left = 7.948F;
            this.txtKorean.MultiLine = false;
            this.txtKorean.Name = "txtKorean";
            this.txtKorean.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtKorean.Text = "韓文";
            this.txtKorean.Top = 0.6300002F;
            this.txtKorean.Width = 1.562999F;
            // 
            // tbKorean
            // 
            this.tbKorean.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbKorean.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbKorean.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbKorean.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbKorean.Height = 0.19F;
            this.tbKorean.Left = 7.679F;
            this.tbKorean.MultiLine = false;
            this.tbKorean.Name = "tbKorean";
            this.tbKorean.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbKorean.Text = null;
            this.tbKorean.Top = 0.6399999F;
            this.tbKorean.Width = 0.19F;
            // 
            // txtJapanese
            // 
            this.txtJapanese.Height = 0.19F;
            this.txtJapanese.Left = 9.925F;
            this.txtJapanese.MultiLine = false;
            this.txtJapanese.Name = "txtJapanese";
            this.txtJapanese.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtJapanese.Text = "日文";
            this.txtJapanese.Top = 0.2F;
            this.txtJapanese.Width = 1.031999F;
            // 
            // txtThailand
            // 
            this.txtThailand.Height = 0.19F;
            this.txtThailand.Left = 9.934F;
            this.txtThailand.MultiLine = false;
            this.txtThailand.Name = "txtThailand";
            this.txtThailand.Style = "font-family: 微軟正黑體; font-size: 9.75pt; text-align: left; vertical-align: middle; " +
    "ddo-char-set: 136";
            this.txtThailand.Text = "泰文";
            this.txtThailand.Top = 1.490116E-08F;
            this.txtThailand.Width = 1.031999F;
            // 
            // tbThailand
            // 
            this.tbThailand.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbThailand.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbThailand.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbThailand.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbThailand.Height = 0.19F;
            this.tbThailand.Left = 9.655F;
            this.tbThailand.MultiLine = false;
            this.tbThailand.Name = "tbThailand";
            this.tbThailand.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbThailand.Text = null;
            this.tbThailand.Top = 0F;
            this.tbThailand.Width = 0.19F;
            // 
            // tbJapanese
            // 
            this.tbJapanese.Border.BottomStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbJapanese.Border.LeftStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbJapanese.Border.RightStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbJapanese.Border.TopStyle = DataDynamics.ActiveReports.BorderLineStyle.Solid;
            this.tbJapanese.Height = 0.19F;
            this.tbJapanese.Left = 9.656F;
            this.tbJapanese.MultiLine = false;
            this.tbJapanese.Name = "tbJapanese";
            this.tbJapanese.Style = "font-family: 微軟正黑體; font-size: 8.25pt; text-align: center; vertical-align: middle" +
    "; ddo-char-set: 136";
            this.tbJapanese.Text = null;
            this.tbJapanese.Top = 0.21F;
            this.tbJapanese.Width = 0.19F;
            // 
            // reportFooter1
            // 
            this.reportFooter1.Height = 0F;
            this.reportFooter1.KeepTogether = true;
            this.reportFooter1.Name = "reportFooter1";
            this.reportFooter1.Format += new System.EventHandler(this.reportFooter1_Format);
            // 
            // AtRptSalaryStatement_ExpSum
            // 
            this.Culture = new System.Globalization.CultureInfo("zh-HK");
            this.PageSettings.Orientation = DataDynamics.ActiveReports.Document.PageOrientation.Landscape;
            this.PageSettings.PaperHeight = 11F;
            this.PageSettings.PaperWidth = 8.5F;
            this.PrintWidth = 12.70608F;
            this.Sections.Add(this.reportHeader1);
            this.Sections.Add(this.pageHeader);
            this.Sections.Add(this.groupHeader1);
            this.Sections.Add(this.detail);
            this.Sections.Add(this.groupFooter1);
            this.Sections.Add(this.pageFooter);
            this.Sections.Add(this.reportFooter1);
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Arial; font-style: normal; text-decoration: none; font-weight: norma" +
            "l; font-size: 10pt; color: Black; ddo-char-set: 186", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 16pt; font-weight: bold", "Heading1", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-family: Times New Roman; font-size: 14pt; font-weight: bold; font-style: ita" +
            "lic", "Heading2", "Normal"));
            this.StyleSheet.Add(new DDCssLib.StyleSheetRule("font-size: 13pt; font-weight: bold", "Heading3", "Normal"));
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_TWD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_TWD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_TotalHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalInHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtExpenses)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox4)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtUniversal)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox21)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox22)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox23)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtNotUniversal)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox33)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox34)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox35)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox36)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox37)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMacauExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtNormalExpense)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCardExpense)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPhilippinesExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAustraliaExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKoreaExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauShareExp_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauShareCardExp_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippinesShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAustShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKoreaShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauNonShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauNonShareExp_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauNonShareCardExp_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippinesNonShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAustNonShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKoreaNonShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox64)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox67)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox71)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox72)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox73)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox74)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_PHP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_PHP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_PHP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_PHP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_PHP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_PHP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_AUD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_AUD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_AUD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_AUD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_AUD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_AUD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_KRW)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_KRW)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_KRW)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_KRW)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_KRW)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_KRW)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_TotalHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_TotalHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_TotalHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_TotalHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_TotalHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_TotalHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTotalExpenses)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalNonShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_PHP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_AUD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotal_KRW)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTotalExp_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtVietnamExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnamShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnamNonShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_PHP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_AUD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_KRW)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_TWD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_TWD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_TWD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_TWD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_TWD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_TWD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCambodiaExp)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodiaShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodiaNonShare_HKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_CNY)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_PHP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_AUD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_KRW)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_TWD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_TotalHKD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacau_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauExp_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbMacauCardExp_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbPhilippines_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbAust_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorea_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbVietnam_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbCambodia_USD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox27)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox28)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.ccTypeRatio)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTitle)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.ccLocatonRatio)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.picture1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMacau)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtPhilippines)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtAustralia)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKorea)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtUnitedStates)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtItaly)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCambodia)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtVietnam)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtMalaysia)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSingapore)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtCzechRepublic)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label6)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label11)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label16)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label17)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label18)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label36)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label37)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label38)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label2)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label3)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox8)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.label1)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.textBox7)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbTranditionalChinese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtTranditionalChinese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbSimplifiedChinese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtSimplifiedChinese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbEnglish)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtEnglish)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtKorean)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbKorean)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtJapanese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.txtThailand)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbThailand)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbJapanese)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

		}
		#endregion
		private DataDynamics.ActiveReports.GroupHeader groupHeader1;
		private DataDynamics.ActiveReports.GroupFooter groupFooter1;
		private DataDynamics.ActiveReports.ReportHeader reportHeader1;
		private DataDynamics.ActiveReports.ReportFooter reportFooter1;
		private DataDynamics.ActiveReports.ChartControl ccTypeRatio;
		private DataDynamics.ActiveReports.TextBox txtExpenses;
		private DataDynamics.ActiveReports.TextBox textBox4;
		private DataDynamics.ActiveReports.TextBox txtUniversal;
		private DataDynamics.ActiveReports.TextBox textBox6;
		private DataDynamics.ActiveReports.TextBox textBox21;
		private DataDynamics.ActiveReports.TextBox textBox22;
		private DataDynamics.ActiveReports.TextBox textBox23;
		private DataDynamics.ActiveReports.TextBox txtTotalInHKD;
		private DataDynamics.ActiveReports.TextBox txtNotUniversal;
		private DataDynamics.ActiveReports.Label txtTitle;
		private DataDynamics.ActiveReports.TextBox textBox33;
		private DataDynamics.ActiveReports.TextBox textBox34;
		private DataDynamics.ActiveReports.TextBox textBox35;
		private DataDynamics.ActiveReports.TextBox textBox36;
		private DataDynamics.ActiveReports.TextBox textBox37;
		private DataDynamics.ActiveReports.TextBox txtMacauExp;
		private DataDynamics.ActiveReports.TextBox txtNormalExpense;
		private DataDynamics.ActiveReports.TextBox txtCardExpense;
		private DataDynamics.ActiveReports.TextBox txtPhilippinesExp;
		private DataDynamics.ActiveReports.TextBox txtAustraliaExp;
		private DataDynamics.ActiveReports.TextBox txtKoreaExp;
		private DataDynamics.ActiveReports.TextBox tbMacauShare_HKD;
		private DataDynamics.ActiveReports.TextBox tbMacauShareExp_HKD;
		private DataDynamics.ActiveReports.TextBox tbMacauShareCardExp_HKD;
		private DataDynamics.ActiveReports.TextBox tbPhilippinesShare_HKD;
		private DataDynamics.ActiveReports.TextBox tbAustShare_HKD;
		private DataDynamics.ActiveReports.TextBox tbKoreaShare_HKD;
		private DataDynamics.ActiveReports.TextBox tbMacauNonShare_HKD;
		private DataDynamics.ActiveReports.TextBox tbMacauNonShareExp_HKD;
		private DataDynamics.ActiveReports.TextBox tbMacauNonShareCardExp_HKD;
		private DataDynamics.ActiveReports.TextBox tbPhilippinesNonShare_HKD;
		private DataDynamics.ActiveReports.TextBox tbAustNonShare_HKD;
		private DataDynamics.ActiveReports.TextBox tbKoreaNonShare_HKD;
		private DataDynamics.ActiveReports.TextBox tbMacau_CNY;
		private DataDynamics.ActiveReports.TextBox tbMacauExp_CNY;
		private DataDynamics.ActiveReports.TextBox tbMacauCardExp_CNY;
		private DataDynamics.ActiveReports.TextBox tbPhilippines_CNY;
		private DataDynamics.ActiveReports.TextBox tbAust_CNY;
		private DataDynamics.ActiveReports.TextBox tbKorea_CNY;
		private DataDynamics.ActiveReports.TextBox textBox64;
		private DataDynamics.ActiveReports.TextBox textBox67;
		private DataDynamics.ActiveReports.TextBox textBox71;
		private DataDynamics.ActiveReports.TextBox textBox72;
		private DataDynamics.ActiveReports.TextBox textBox73;
		private DataDynamics.ActiveReports.TextBox textBox74;
		private DataDynamics.ActiveReports.TextBox tbMacau_PHP;
		private DataDynamics.ActiveReports.TextBox tbMacauExp_PHP;
		private DataDynamics.ActiveReports.TextBox tbMacauCardExp_PHP;
		private DataDynamics.ActiveReports.TextBox tbPhilippines_PHP;
		private DataDynamics.ActiveReports.TextBox tbAust_PHP;
		private DataDynamics.ActiveReports.TextBox tbKorea_PHP;
		private DataDynamics.ActiveReports.TextBox tbMacau_AUD;
		private DataDynamics.ActiveReports.TextBox tbMacauExp_AUD;
		private DataDynamics.ActiveReports.TextBox tbMacauCardExp_AUD;
		private DataDynamics.ActiveReports.TextBox tbPhilippines_AUD;
		private DataDynamics.ActiveReports.TextBox tbAust_AUD;
		private DataDynamics.ActiveReports.TextBox tbKorea_AUD;
		private DataDynamics.ActiveReports.TextBox tbMacau_KRW;
		private DataDynamics.ActiveReports.TextBox tbMacauExp_KRW;
		private DataDynamics.ActiveReports.TextBox tbMacauCardExp_KRW;
		private DataDynamics.ActiveReports.TextBox tbPhilippines_KRW;
		private DataDynamics.ActiveReports.TextBox tbAust_KRW;
		private DataDynamics.ActiveReports.TextBox tbKorea_KRW;
		private DataDynamics.ActiveReports.TextBox tbMacau_TotalHKD;
		private DataDynamics.ActiveReports.TextBox tbMacauExp_TotalHKD;
		private DataDynamics.ActiveReports.TextBox tbMacauCardExp_TotalHKD;
		private DataDynamics.ActiveReports.TextBox tbPhilippines_TotalHKD;
		private DataDynamics.ActiveReports.TextBox tbAust_TotalHKD;
		private DataDynamics.ActiveReports.TextBox tbKorea_TotalHKD;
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
		private DataDynamics.ActiveReports.TextBox txtTotalExpenses;
		private DataDynamics.ActiveReports.TextBox tbTotalShare_HKD;
		private DataDynamics.ActiveReports.TextBox tbTotalNonShare_HKD;
		private DataDynamics.ActiveReports.TextBox tbTotal_CNY;
		private DataDynamics.ActiveReports.TextBox tbTotal_PHP;
		private DataDynamics.ActiveReports.TextBox tbTotal_AUD;
		private DataDynamics.ActiveReports.TextBox tbTotal_KRW;
		private DataDynamics.ActiveReports.TextBox tbTotalExp_HKD;
		private DataDynamics.ActiveReports.Line line11;
		private DataDynamics.ActiveReports.Line line13;
		private DataDynamics.ActiveReports.Line line14;
		private DataDynamics.ActiveReports.SubReport subReport1;
		private DataDynamics.ActiveReports.Line line15;
		private DataDynamics.ActiveReports.ChartControl ccLocatonRatio;
		private DataDynamics.ActiveReports.Picture picture1;
		private DataDynamics.ActiveReports.Label txtMacau;
		private DataDynamics.ActiveReports.Label txtPhilippines;
		private DataDynamics.ActiveReports.Label txtAustralia;
		private DataDynamics.ActiveReports.Label txtKorea;
		private DataDynamics.ActiveReports.Label txtUnitedStates;
		private DataDynamics.ActiveReports.Label txtItaly;
		private DataDynamics.ActiveReports.Label txtCambodia;
		private DataDynamics.ActiveReports.Label txtVietnam;
		private DataDynamics.ActiveReports.Label txtMalaysia;
		private DataDynamics.ActiveReports.Label txtSingapore;
		private DataDynamics.ActiveReports.Label txtCzechRepublic;
		private DataDynamics.ActiveReports.Label label6;
		private DataDynamics.ActiveReports.Label label7;
		private DataDynamics.ActiveReports.Label label11;
		private DataDynamics.ActiveReports.Label label8;
		private DataDynamics.ActiveReports.Label label16;
		private DataDynamics.ActiveReports.Label label17;
		private DataDynamics.ActiveReports.Label label18;
		private DataDynamics.ActiveReports.Label label36;
		private DataDynamics.ActiveReports.Label label37;
		private DataDynamics.ActiveReports.Label label38;
		private DataDynamics.ActiveReports.Label label2;
		private DataDynamics.ActiveReports.Label label3;
		private DataDynamics.ActiveReports.TextBox textBox8;
		private DataDynamics.ActiveReports.Label label1;
		private DataDynamics.ActiveReports.TextBox textBox7;
        private DataDynamics.ActiveReports.TextBox tbTranditionalChinese;
        private DataDynamics.ActiveReports.TextBox txtTranditionalChinese;
        private DataDynamics.ActiveReports.TextBox tbSimplifiedChinese;
        private DataDynamics.ActiveReports.TextBox txtSimplifiedChinese;
        private DataDynamics.ActiveReports.TextBox tbEnglish;
        private DataDynamics.ActiveReports.TextBox txtEnglish;
        private DataDynamics.ActiveReports.TextBox txtKorean;
        private DataDynamics.ActiveReports.TextBox tbKorean;
        private DataDynamics.ActiveReports.TextBox txtJapanese;
        private DataDynamics.ActiveReports.TextBox txtThailand;
        private DataDynamics.ActiveReports.TextBox tbThailand;
        private DataDynamics.ActiveReports.TextBox tbJapanese;
        private DataDynamics.ActiveReports.TextBox txtVietnamExp;
        private DataDynamics.ActiveReports.TextBox tbVietnamShare_HKD;
        private DataDynamics.ActiveReports.TextBox tbVietnamNonShare_HKD;
        private DataDynamics.ActiveReports.TextBox tbVietnam_CNY;
        private DataDynamics.ActiveReports.TextBox tbVietnam_PHP;
        private DataDynamics.ActiveReports.TextBox tbVietnam_AUD;
        private DataDynamics.ActiveReports.TextBox tbVietnam_KRW;
        private DataDynamics.ActiveReports.TextBox tbVietnam_TotalHKD;
        private DataDynamics.ActiveReports.TextBox textBox1;
        private DataDynamics.ActiveReports.Line line16;
        private DataDynamics.ActiveReports.TextBox tbTotal_TWD;
        private DataDynamics.ActiveReports.TextBox tbMacau_TWD;
        private DataDynamics.ActiveReports.TextBox textBox2;
        private DataDynamics.ActiveReports.TextBox tbMacauExp_TWD;
        private DataDynamics.ActiveReports.TextBox tbMacauCardExp_TWD;
        private DataDynamics.ActiveReports.TextBox tbAust_TWD;
        private DataDynamics.ActiveReports.TextBox tbPhilippines_TWD;
        private DataDynamics.ActiveReports.TextBox tbKorea_TWD;
        private DataDynamics.ActiveReports.TextBox tbVietnam_TWD;
        private DataDynamics.ActiveReports.TextBox txtCambodiaExp;
        private DataDynamics.ActiveReports.TextBox tbCambodiaShare_HKD;
        private DataDynamics.ActiveReports.TextBox tbCambodiaNonShare_HKD;
        private DataDynamics.ActiveReports.TextBox tbCambodia_CNY;
        private DataDynamics.ActiveReports.TextBox tbCambodia_PHP;
        private DataDynamics.ActiveReports.TextBox tbCambodia_AUD;
        private DataDynamics.ActiveReports.TextBox tbCambodia_KRW;
        private DataDynamics.ActiveReports.TextBox tbCambodia_TWD;
        private DataDynamics.ActiveReports.TextBox tbCambodia_TotalHKD;
        private DataDynamics.ActiveReports.TextBox tbMacau_USD;
        private DataDynamics.ActiveReports.TextBox tbMacauExp_USD;
        private DataDynamics.ActiveReports.TextBox tbMacauCardExp_USD;
        private DataDynamics.ActiveReports.TextBox tbPhilippines_USD;
        private DataDynamics.ActiveReports.TextBox tbAust_USD;
        private DataDynamics.ActiveReports.TextBox tbKorea_USD;
        private DataDynamics.ActiveReports.TextBox tbVietnam_USD;
        private DataDynamics.ActiveReports.TextBox tbCambodia_USD;
        private DataDynamics.ActiveReports.TextBox textBox27;
        private DataDynamics.ActiveReports.TextBox textBox28;
        private DataDynamics.ActiveReports.Line line12;
        private DataDynamics.ActiveReports.Line line17;
        private DataDynamics.ActiveReports.TextBox tbTotal_USD;
    }
}
