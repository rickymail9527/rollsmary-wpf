using System;
using System.Collections.Generic;
using DataDynamics.ActiveReports.Document;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptOperateCompWinLoss .
    /// </summary>
    public partial class AtRptOperateCompWinLoss : DataDynamics.ActiveReports.ActiveReport {
        private List<WS_OPDB.GetRptOperateWinLossCompResult> __SubDataList;
        private List<DataContext.ReportContext.GetRptOperateWinLossCompResult> __info_SubDataList;
        public string _type = "";
        int _sBase = 10000;
        private decimal __wGeniusAmtTotal = 0;
        private decimal _wCompTotalAmount = 0;
        public AtRptOperateCompWinLoss() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.PageSettings.Margins = new Margins((float)0.05, 0, (float)0.05, 0);
            this.PageSettings.Orientation = PageOrientation.Landscape;
        }
        public void SetParam(List<WS_OPDB.GetRptOperateWinLossCompResult> _SubDatalst) {
            __SubDataList = _SubDatalst;

            #region draft
            //float _top = 0.1f;
            //float _left = 8.23f;

            //var _Query = from w in _SubDatalst
            //             group w by new {
            //                 w.wOperateCompRID,
            //                 w.wCompCName
            //             } into g
            //             select new {
            //                 wOperateCompRID = g.Key.wOperateCompRID,
            //                 wCompCName = g.Key.wCompCName,
            //                 //wRollingHKD = g.Sum(w => w.wRollingHKD),
            //                 //wCapitalHKD = g.Sum(w => w.wCapitalHKD),
            //                 //wWinLossUpDown = ((g.Sum(w => w.wWinLossHKD) >= 0) ? Lang.txtUp : Lang.txtDown),
            //                 //wWinLossHKD = g.Sum(w => w.wWinLossHKD),
            //                 wRealWinLossFinalUpDown = ((g.Sum(w => w.wRealWinLossFinalHKD) >= 0) ? Lang.txtUp : Lang.txtDown),
            //                 wRealWinLossFinalHKD = g.Sum(w => w.wRealWinLossFinalHKD),
            //                 //wGeniusUpDown = ((g.Sum(w => w.wGeniusAmtHKD) >= 0) ? Lang.txtUp : Lang.txtDown),
            //                 //wGeniusAmt = g.Sum(w => w.wGeniusAmtHKD)

            //             };


            //int _count = 1000;
            //string _countRow = "";

            //DataDynamics.ActiveReports.Label _lblCompTitleObj = new DataDynamics.ActiveReports.Label();
            //_lblCompTitleObj.Text = Lang.txtCompName;
            //_lblCompTitleObj.Name = "CompTitle";
            //_lblCompTitleObj.Location = new PointF(_left, _top - 0.2f);
            //this.reportFooter1.Controls.Add(_lblCompTitleObj);

            //DataDynamics.ActiveReports.Label _lblGeniusIndTitleObj = new DataDynamics.ActiveReports.Label();
            ////_lblTitleObj.Text = Lang.txtCompName;
            //_lblGeniusIndTitleObj.Name = "GeniusIndTitle";
            //_lblGeniusIndTitleObj.Location = new PointF(_left + 1.09f, _top - 0.2f);
            //this.reportFooter1.Controls.Add(_lblGeniusIndTitleObj);

            //DataDynamics.ActiveReports.Label _lblGeniusTotalTitleObj = new DataDynamics.ActiveReports.Label();
            //_lblGeniusTotalTitleObj.Text = Lang..wComp;
            //_lblGeniusTotalTitleObj.Name = "GeniusTotalTitle";
            //_lblGeniusTotalTitleObj.Location = new PointF(_left + 1.48f, _top - 0.2f);
            //this.reportFooter1.Controls.Add(_lblGeniusTotalTitleObj);

            //_Query.ToList().FirstOrDefault();

            //foreach (var _v in _Query.ToList()) {
            //    string labelCompName = "", labelGrpCompInd = "", labelGrpCompTotal = "";


            //    _count += 1;
            //    _countRow = _count.ToString();
            //    _wCompTotalAmount = _wCompTotalAmount + _v.wRealWinLossFinalHKD ?? 0;
            //    labelCompName = "labelCompName" + _countRow;
            //    labelGrpCompInd = "labelGrpCompInd" + _countRow;
            //    labelGrpCompTotal = "labelGrpCompTotal" + _countRow;

            //    DataDynamics.ActiveReports.Label _lblCompNameObj = new DataDynamics.ActiveReports.Label();
            //    _lblCompNameObj.Text = _v.wCompCName;
            //    _lblCompNameObj.Name = labelCompName;
            //    _lblCompNameObj.Location = new PointF(_left, _top);
            //    this.reportFooter1.Controls.Add(_lblCompNameObj);

            //    DataDynamics.ActiveReports.Label _lblGrpCompIndObj = new DataDynamics.ActiveReports.Label();
            //    _lblGrpCompIndObj.Text = _v.wRealWinLossFinalUpDown;
            //    _lblGrpCompIndObj.Name = labelGrpCompInd;
            //    _lblGrpCompIndObj.Location = new PointF(_left + 1.09f, _top);
            //    this.reportFooter1.Controls.Add(_lblGrpCompIndObj);


            //    DataDynamics.ActiveReports.Label _lblGrpCompTotalObj = new DataDynamics.ActiveReports.Label();
            //    _lblGrpCompTotalObj.Text = string.Format("{0:#,###.0###;-#,###.0###}", Math.Abs((decimal)_v.wRealWinLossFinalHKD));
            //    _lblGrpCompTotalObj.Name = labelGrpCompTotal;
            //    _lblGrpCompTotalObj.Location = new PointF(_left + 1.48f, _top);
            //    this.reportFooter1.Controls.Add(_lblGrpCompTotalObj);

            //    _top += 0.2f;

            //}
            ////---------------------------------------------------------------------
            ////to make group comp total row
            //_count += 1;
            //_top += 0.2f;


            //DataDynamics.ActiveReports.Label _lblCompTotalTitleObj = new DataDynamics.ActiveReports.Label();
            //_lblCompTotalTitleObj.Text = Lang.txtSum;
            //_lblCompTotalTitleObj.Name = "CompTotalTitle";
            //_lblCompTotalTitleObj.Location = new PointF(_left, _top);
            //this.reportFooter1.Controls.Add(_lblCompTotalTitleObj);



            //DataDynamics.ActiveReports.Label _lblGrpCompTotalIndObj = new DataDynamics.ActiveReports.Label();
            //_lblGrpCompTotalIndObj.Text = _wCompTotalAmount >=0 ? Lang.txtUp :Lang.txtDown;
            //_lblGrpCompTotalIndObj.Name = "lblGrpCompTotalIndObj";
            //_lblGrpCompTotalIndObj.Location = new PointF(_left + 1.09f, _top);
            //this.reportFooter1.Controls.Add(_lblGrpCompTotalIndObj);

            //DataDynamics.ActiveReports.Label _lblGrpCompAllTotalObj = new DataDynamics.ActiveReports.Label();
            //_lblGrpCompAllTotalObj.Text = string.Format("{0:#,###.0###;-#,###.0###}", Math.Abs((decimal)_wCompTotalAmount));
            //_lblGrpCompAllTotalObj.Name = "labelGrpCompAllTotal";
            //_lblGrpCompAllTotalObj.Location = new PointF(_left + 1.48f, _top);
            //this.reportFooter1.Controls.Add(_lblGrpCompAllTotalObj);
            #endregion
            //---------------------------------------------------------------------

            #region draft
            foreach (var item in __SubDataList) {

                //this.wCurDateTime.Value = item.wCurDateTime;
                //this.wRefNo.Value = item.wRefNo;
                //this.wCapitalHKD.Value = item.wCapitalHKD / _sBase;
                //this.wRollingHKD.Value = item.wRollingHKD / _sBase;
                //this.wCustCName.Value = item.wCustCName;
                //this.wCapitalCurrCName.Value = item.wCapitalCurrCName;
                //this.wAgentCode_Display.Value = item.wAgentCode_Display;
                //this.wRatio.Value = item.wRatio;
                //this.wWinLossInd.Value = item.wRealWinLossFinalHKD >= 0 ? Lang.txtUp : Lang.txtDown;
                //this.wRealWinLossFinalHKD.Value = Math.Abs((decimal)item.wRealWinLossFinalHKD) / _sBase;
                //this.wCompAmtInd.Value = (item.wRealWinLossFinalHKD + item.wCommissionDiffHKD) >= 0 ? Lang.txtUp : Lang.txtDown;
                //this.wCompAmt.Value = Math.Abs((decimal)(item.wRealWinLossFinalHKD + item.wCommissionDiffHKD));
                //this.wGeniusRealAmtInd.Value = ((item.wCommissionDiffHKD >= 0) ? (((item.wCommissionDiffHKD + item.wRealWinLossHKD) >= 0 ? Lang.txtUp : Lang.txtDown)) : Lang.txtUp);
                //this.wGeniusRealAmt.Value = ((item.wCommissionDiffHKD == 0) ? 0 : Math.Abs(((decimal)(item.wCommissionDiffHKD + item.wRealWinLossHKD) / _sBase)));
                //this.wCommRate.Value = item.wCommRate;

                //__wGeniusAmtTotal += (decimal)(item.wGeniusAmtHKD);
            }
            #endregion
        }

        public void SetParam(List<DataContext.ReportContext.GetRptOperateWinLossCompResult> _SubDatalst) {
            __info_SubDataList = _SubDatalst;

            #region draft
            //float _top = 0.1f;
            //float _left = 8.23f;

            //var _Query = from w in _SubDatalst
            //             group w by new {
            //                 w.wOperateCompRID,
            //                 w.wCompCName
            //             } into g
            //             select new {
            //                 wOperateCompRID = g.Key.wOperateCompRID,
            //                 wCompCName = g.Key.wCompCName,
            //                 //wRollingHKD = g.Sum(w => w.wRollingHKD),
            //                 //wCapitalHKD = g.Sum(w => w.wCapitalHKD),
            //                 //wWinLossUpDown = ((g.Sum(w => w.wWinLossHKD) >= 0) ? Lang.txtUp : Lang.txtDown),
            //                 //wWinLossHKD = g.Sum(w => w.wWinLossHKD),
            //                 wRealWinLossFinalUpDown = ((g.Sum(w => w.wRealWinLossFinalHKD) >= 0) ? Lang.txtUp : Lang.txtDown),
            //                 wRealWinLossFinalHKD = g.Sum(w => w.wRealWinLossFinalHKD),
            //                 //wGeniusUpDown = ((g.Sum(w => w.wGeniusAmtHKD) >= 0) ? Lang.txtUp : Lang.txtDown),
            //                 //wGeniusAmt = g.Sum(w => w.wGeniusAmtHKD)

            //             };


            //int _count = 1000;
            //string _countRow = "";

            //DataDynamics.ActiveReports.Label _lblCompTitleObj = new DataDynamics.ActiveReports.Label();
            //_lblCompTitleObj.Text = Lang.txtCompName;
            //_lblCompTitleObj.Name = "CompTitle";
            //_lblCompTitleObj.Location = new PointF(_left, _top - 0.2f);
            //this.reportFooter1.Controls.Add(_lblCompTitleObj);

            //DataDynamics.ActiveReports.Label _lblGeniusIndTitleObj = new DataDynamics.ActiveReports.Label();
            ////_lblTitleObj.Text = Lang.txtCompName;
            //_lblGeniusIndTitleObj.Name = "GeniusIndTitle";
            //_lblGeniusIndTitleObj.Location = new PointF(_left + 1.09f, _top - 0.2f);
            //this.reportFooter1.Controls.Add(_lblGeniusIndTitleObj);

            //DataDynamics.ActiveReports.Label _lblGeniusTotalTitleObj = new DataDynamics.ActiveReports.Label();
            //_lblGeniusTotalTitleObj.Text = Lang..wComp;
            //_lblGeniusTotalTitleObj.Name = "GeniusTotalTitle";
            //_lblGeniusTotalTitleObj.Location = new PointF(_left + 1.48f, _top - 0.2f);
            //this.reportFooter1.Controls.Add(_lblGeniusTotalTitleObj);

            //_Query.ToList().FirstOrDefault();

            //foreach (var _v in _Query.ToList()) {
            //    string labelCompName = "", labelGrpCompInd = "", labelGrpCompTotal = "";


            //    _count += 1;
            //    _countRow = _count.ToString();
            //    _wCompTotalAmount = _wCompTotalAmount + _v.wRealWinLossFinalHKD ?? 0;
            //    labelCompName = "labelCompName" + _countRow;
            //    labelGrpCompInd = "labelGrpCompInd" + _countRow;
            //    labelGrpCompTotal = "labelGrpCompTotal" + _countRow;

            //    DataDynamics.ActiveReports.Label _lblCompNameObj = new DataDynamics.ActiveReports.Label();
            //    _lblCompNameObj.Text = _v.wCompCName;
            //    _lblCompNameObj.Name = labelCompName;
            //    _lblCompNameObj.Location = new PointF(_left, _top);
            //    this.reportFooter1.Controls.Add(_lblCompNameObj);

            //    DataDynamics.ActiveReports.Label _lblGrpCompIndObj = new DataDynamics.ActiveReports.Label();
            //    _lblGrpCompIndObj.Text = _v.wRealWinLossFinalUpDown;
            //    _lblGrpCompIndObj.Name = labelGrpCompInd;
            //    _lblGrpCompIndObj.Location = new PointF(_left + 1.09f, _top);
            //    this.reportFooter1.Controls.Add(_lblGrpCompIndObj);


            //    DataDynamics.ActiveReports.Label _lblGrpCompTotalObj = new DataDynamics.ActiveReports.Label();
            //    _lblGrpCompTotalObj.Text = string.Format("{0:#,###.0###;-#,###.0###}", Math.Abs((decimal)_v.wRealWinLossFinalHKD));
            //    _lblGrpCompTotalObj.Name = labelGrpCompTotal;
            //    _lblGrpCompTotalObj.Location = new PointF(_left + 1.48f, _top);
            //    this.reportFooter1.Controls.Add(_lblGrpCompTotalObj);

            //    _top += 0.2f;

            //}
            ////---------------------------------------------------------------------
            ////to make group comp total row
            //_count += 1;
            //_top += 0.2f;


            //DataDynamics.ActiveReports.Label _lblCompTotalTitleObj = new DataDynamics.ActiveReports.Label();
            //_lblCompTotalTitleObj.Text = Lang.txtSum;
            //_lblCompTotalTitleObj.Name = "CompTotalTitle";
            //_lblCompTotalTitleObj.Location = new PointF(_left, _top);
            //this.reportFooter1.Controls.Add(_lblCompTotalTitleObj);



            //DataDynamics.ActiveReports.Label _lblGrpCompTotalIndObj = new DataDynamics.ActiveReports.Label();
            //_lblGrpCompTotalIndObj.Text = _wCompTotalAmount >=0 ? Lang.txtUp :Lang.txtDown;
            //_lblGrpCompTotalIndObj.Name = "lblGrpCompTotalIndObj";
            //_lblGrpCompTotalIndObj.Location = new PointF(_left + 1.09f, _top);
            //this.reportFooter1.Controls.Add(_lblGrpCompTotalIndObj);

            //DataDynamics.ActiveReports.Label _lblGrpCompAllTotalObj = new DataDynamics.ActiveReports.Label();
            //_lblGrpCompAllTotalObj.Text = string.Format("{0:#,###.0###;-#,###.0###}", Math.Abs((decimal)_wCompTotalAmount));
            //_lblGrpCompAllTotalObj.Name = "labelGrpCompAllTotal";
            //_lblGrpCompAllTotalObj.Location = new PointF(_left + 1.48f, _top);
            //this.reportFooter1.Controls.Add(_lblGrpCompAllTotalObj);
            #endregion
            //---------------------------------------------------------------------

            #region draft
            foreach (var item in __info_SubDataList) {

                //this.wCurDateTime.Value = item.wCurDateTime;
                //this.wRefNo.Value = item.wRefNo;
                //this.wCapitalHKD.Value = item.wCapitalHKD / _sBase;
                //this.wRollingHKD.Value = item.wRollingHKD / _sBase;
                //this.wCustCName.Value = item.wCustCName;
                //this.wCapitalCurrCName.Value = item.wCapitalCurrCName;
                //this.wAgentCode_Display.Value = item.wAgentCode_Display;
                //this.wRatio.Value = item.wRatio;
                //this.wWinLossInd.Value = item.wRealWinLossFinalHKD >= 0 ? Lang.txtUp : Lang.txtDown;
                //this.wRealWinLossFinalHKD.Value = Math.Abs((decimal)item.wRealWinLossFinalHKD) / _sBase;
                //this.wCompAmtInd.Value = (item.wRealWinLossFinalHKD + item.wCommissionDiffHKD) >= 0 ? Lang.txtUp : Lang.txtDown;
                //this.wCompAmt.Value = Math.Abs((decimal)(item.wRealWinLossFinalHKD + item.wCommissionDiffHKD));
                //this.wGeniusRealAmtInd.Value = ((item.wCommissionDiffHKD >= 0) ? (((item.wCommissionDiffHKD + item.wRealWinLossHKD) >= 0 ? Lang.txtUp : Lang.txtDown)) : Lang.txtUp);
                //this.wGeniusRealAmt.Value = ((item.wCommissionDiffHKD == 0) ? 0 : Math.Abs(((decimal)(item.wCommissionDiffHKD + item.wRealWinLossHKD) / _sBase)));
                //this.wCommRate.Value = item.wCommRate;

                //__wGeniusAmtTotal += (decimal)(item.wGeniusAmtHKD);
            }
            #endregion
        }

        private void groupHeader2_Format(object sender, EventArgs e) {
            //switch (wTranGroup.Text)
            //{
            //    case "SO":
            //        wTranGroup.Text = "股本";
            //        break;
            //    case "IO":
            //        wTranGroup.Text = "IOU";
            //        break;
            //    default:
            //        wTranGroup.Text = "公司U";
            //        break;
            //}

            //wAgentCodeAndName.Text = String.Format("{0} ({1})", this.Fields["wAgentCode"].Value.ToString(), this.Fields["wAgentCName"].Value.ToString());
        }

        private void groupFooter2_Format(object sender, EventArgs e) {
            //switch (wTranTypeInSum.Text) {
            //    case "SO":
            //        wTranTypeInSum.Text = "股本總額:";
            //        break;
            //    case "IO":
            //        wTranTypeInSum.Text = "IOU總額:";
            //        break;
            //    default:
            //        wTranTypeInSum.Text = "公司U總額:";
            //        break;
            //}

        }

        private int r_count;
        private void detail_Format(object sender, EventArgs e) {

        }

        private void groupFooter3_Format(object sender, EventArgs e) {

        }

        private void reportFooter1_Format(object sender, EventArgs e) {
            //subReportSummary.Report = new AtRptOperateWinLoss_Summary();
            //var query = (from t in __SubDataList
            //             group t by new {t.wTranType, t.wTranGroup, t.wCurrCode }
            //                 into grp
            //                 select new
            //                 {
            //                     grp.Key.wTranType,
            //                     grp.Key.wTranGroup,
            //                     grp.Key.wCurrCode,
            //                     wTotalAmount = grp.Sum(t => t.wAmount),
            //                     wTotaldue = grp.Sum(t => t.wOutstanding),
            //                 }).OrderBy(q => q.wTranType).OrderBy(q => q.wCurrCode).ToList();
            //subReportSummary.Report.DataSource = query;
        }

        private void pageHeader_Format(object sender, EventArgs e) {

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            //wAgentSum.Text = wAgentSum.Text + Lang..wAmount +":";
            //this.wCompAmtTotal.Value = wCompRealAmt / _sBase;
            //this.wGeniusAmtTotal.Text = String.Format("{0:#,###.0###;-#,###.0###}", __wGeniusAmtTotal);
            //this.wGeniusAmtTotalInd.Text = (__wGeniusAmtTotal >= 0 ? Lang.txtUp : Lang.txtDown);
        }

        private void AtRptOperateWinLoss_ReportStart(object sender, EventArgs e) {
            // this.wGeniusAmtTotal.Text = String.Format("{0:#,###.0;-#,###.0}", __wGeniusAmtTotal);
        }

        private void groupHeader1_Format(object sender, EventArgs e) {


        }
    }
}
