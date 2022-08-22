using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;
using DataDynamics.ActiveReports.Document;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptKioskExpenseTran
    /// </summary>
    public partial class AtRptKioskExpenseTran: DataDynamics.ActiveReports.ActiveReport {
        //*wcf start
        private List<GetRptExpTranByFilterResult> __DataList;
        private decimal _wTotalAmount = 0;
        Dictionary<string, string> langDict = new Dictionary<string, string>();
        private string _sLangCode="zh-TW";
        public AtRptKioskExpenseTran() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
          
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.1");
            float _top = float.Parse("0.1");
            float _right = float.Parse("0.1");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);

        }

        public void SetParam(List<GetRptExpTranByFilterResult> _Datalst, Dictionary<string, string> pLang, string pLangCode) {
            __DataList = _Datalst;
            langDict = pLang;
            float _top = 0.38f;
            float _left = 2.18f;

            if (pLangCode != "")
                _sLangCode = pLangCode;

            var _totalVar = from record in __DataList.ToList()
                            //group record by (pLangCode== "en-GB" ? record.wCompEName : record.wCompCName) into _tbl
                            group record by record.wCompNo_LANG into _tbl            
                            select new {
                                wCompName = _tbl.Key,
                                wTotal = _tbl.Sum(s => s.wAmount)
                            };

            _totalVar = _totalVar.ToList();


            int _count = 1000;
            string _countRow = "";

            DataDynamics.ActiveReports.Label _lblTitleObj = new DataDynamics.ActiveReports.Label();            
            _lblTitleObj.Text = langDict["txtCompanySum"];   //  Lang.txtCompanySum;
            _lblTitleObj.Name = "TotalTitle";
            _lblTitleObj.Width = 3f;
            _lblTitleObj.Location = new PointF(_left + 0.84f, _top - 0.2f);
            this.reportFooter1.Controls.Add(_lblTitleObj);


            _totalVar.ToList().FirstOrDefault();
            foreach (var _v in _totalVar.ToList()) {
                string labelCompName = "" ,labelTotalName = "";

                _count += 1;
                _countRow = _count.ToString();
                _wTotalAmount = _wTotalAmount + _v.wTotal ?? 0;
                labelCompName = "labelCompName" + _countRow;
                labelTotalName = "labelTotalName" + _countRow;

                DataDynamics.ActiveReports.Label _lblObj = new DataDynamics.ActiveReports.Label();
                _lblObj.Text = _v.wCompName;
                _lblObj.Name = labelCompName;                
                _lblObj.Location = new PointF(_left, _top);
                this.reportFooter1.Controls.Add(_lblObj);


                DataDynamics.ActiveReports.Label _lblTotalObj = new DataDynamics.ActiveReports.Label();
                _lblTotalObj.Text = string.Format("{0:#,###.0;-#,###.0}", _v.wTotal);
                _lblTotalObj.Name = labelTotalName;
                _lblTotalObj.Location = new PointF(_left + 0.84f, _top);
                this.reportFooter1.Controls.Add(_lblTotalObj);

                _top += 0.2f;

            }
        }


        private void reportFooter1_Format(object sender, EventArgs e) {

             decimal _allTotal = 0;

             foreach (var item in __DataList) {
                 _allTotal += item.wAmount ?? 0;
             
             }

             this.textBox3.Text = String.Format("{0:#,###.0;-#,###.0}",_allTotal);

        }

        private void reportHeader1_Format(object sender, EventArgs e) {
            // "消費記錄報表"
            lblCompany.Text = langDict["txtCompany"] + ":";
            lblExpLocation.Text = langDict["txtExpSite"] + ":";
            lblExpTotalAmount.Text = langDict["txtAgentExpTotal"] + ":";
            lblPrintDate.Text = langDict["txtPrintDate"] + ":";
            lblPrintedSite.Text = langDict["txtPrintLocation"] + ":";
            lblTitle.Text += " "+langDict["txtTitle"];
            txtDate.Text = langDict["txtDate"];
            txtAccountNo.Text = langDict["txtAccountNo"];
            txtCustName.Text = langDict["txtCustName"];
            txtRefNo.Text = langDict["txtRefNo"];
            txtExpense.Text = langDict["txtExpense"];
            txtExpTypeCode.Text = langDict["txtExpTypeCode"];
            txtQty.Text = langDict["txtQty"];
            txtTotAmount.Text = langDict["txtTotAmount"];
            txtInvDate.Text = langDict["txtInvDate"];
            txtRoomNo.Text = langDict["txtRoomNo"];
            txtUpdBy.Text = langDict["txtUpdBy"];
            txtRemark.Text = langDict["txtRemark"];
            txtAgentExpTotal.Text = langDict["txtAgentExpTotal"];
            lblTotal.Text =langDict["txtSum"] + ":";
            txtCompany.Text = langDict["txtCompany"];
        }

        private void detail_Format(object sender, EventArgs e) {
            if (_sLangCode == "en-GB")
                wCompCName.Text = wCompEName.Text;
        }
        //*//* wcf end*/
    }
}
