using System;
using System.Collections.Generic;
using System.Drawing;
using System.Linq;

using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptExpenseTran.
    /// </summary>
    public partial class AtRptMthEndExpenseTran : DataDynamics.ActiveReports.ActiveReport {
        private List<GetRptMthEndExpenseResult> __SubDataList;
        //private List<GetRptLangResult> __LangLst;
        private Dictionary<string, string> __LangDict;
        private string __LangCode = "HKG";
        private int grpFooter;

        public AtRptMthEndExpenseTran() {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Portrait;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            //float _left = float.Parse("0.43");
            //float _top = float.Parse("0.43");
            //float _right = float.Parse("0.2");
            //float _bottom = float.Parse("0.43");
            //this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);
            this.PageSettings.Margins = new Margins((float)0.05, 0, (float)0.05, 0);
           
            //MultiLang
            /*
            lblTitle.DataField = "=param:pTxtTitle";
            lblPrtDate.DataField = "=param:pTxtPrintDate";
            lblLocation.DataField = "=param:pTxtLocation";
            lblCurrCode.DataField = "=param:pTxtCurrCode";
            lblDateFrom.DataField = "=param:pTxtDateFrom";
            lblDateTo.DataField = "=param:pTxtDateTo";
            lblAgentCode.DataField = "=param:pTxtAgentCode";
            lblAgentCName.DataField = "=param:pTxtAgentCName";

            lblOverSpentRemark.DataField = "=param:pTxtOverSpentRemark";
            lblTotAmt.DataField = "=param:pTxtTotExpense";
            lblPageNo.DataField = "=param:pTxtPage";
            lblUpdBy.DataField = "=param:pTxtUpdBy";
            */
        }

        public void SetParam(List<GetRptMthEndExpenseResult> _SubDatalst, Dictionary<string, string> _LangDict, string _LangCode) {
            __SubDataList = _SubDatalst;
            __LangDict = _LangDict;        
            __LangCode = _LangCode;
        }

        private void reportHeader1_Format(object sender, EventArgs e) {

            if (__SubDataList != null) {
                if (__SubDataList.FirstOrDefault().wLocationGrp == "mac01") {
                    subReport1.Report = new AtRptMthEndExpenseTran_Sub(__LangDict, __LangCode);
                    subReport1.Report.DataSource = __SubDataList;
                } else {
                    subReport1.Report = new AtRptMthEndExpenseTranForeign_Sub(__LangDict, __LangCode);
                    subReport1.Size = new SizeF((float)2.49, (float)1.969);
                    subReport1.Location = new PointF((float)5.76, (float)0.546);
                    subReport1.Report.DataSource = __SubDataList;
                }
            }

            //MultiLang
            /*
            lblTitle.Text = GetRptTranslatedCode(__LangCode, "txtTitle", lblTitle.Text, "rMthEndExpenseTran");                          //"太陽城集團戶口消費總結";
            lblPrtDate.Text = GetRptTranslatedCode(__LangCode, "txtDate", lblPrtDate.Text) + ":";                                       //"列印日期: ";
            lblLocation.Text = GetRptTranslatedCode(__LangCode, "txtLocation", lblLocation.Text) + ":";                                 //"地區:";
            lblCurrCode.Text = GetRptTranslatedCode(__LangCode, "txtCurrCode", lblCurrCode.Text) + ":";                                 //"貨幣:";
            lblDateFrom.Text = GetRptTranslatedCode(__LangCode, "txtDateFrom", lblDateFrom.Text, "rMthEndExpenseTran") + ":";           //"日期 由:";
            lblDateTo.Text = GetRptTranslatedCode(__LangCode, "txtDateTo", lblDateTo.Text, "rMthEndExpenseTran") + ":";                 // "到:";
            lblAgentCode.Text = GetRptTranslatedCode(__LangCode, "txtAgentCode", lblAgentCode.Text, "rMthEndExpenseTran") + ":";        //"戶主:";
            lblAgentCName.Text = GetRptTranslatedCode(__LangCode, "txtAgentCName", lblAgentCName.Text, "rMthEndExpenseTran") + ":";     //"戶名:";
            */
            lblTitle.Text = __LangDict["txtTitle"];                    //太陽城集團戶口消費總結
            lblPrtDate.Text = __LangDict["txtDate"]+ ":";              //列印日期: 
            lblLocation.Text = __LangDict["txtLocation"] + ":";        //地區:
            lblCurrCode.Text = __LangDict["txtCurrCode"] + ":";        //貨幣:
            lblDateFrom.Text = __LangDict["txtDateFrom"] + ":";        //日期 由:
            lblDateTo.Text = __LangDict["txtDateTo"] + ":";            //到:
            lblAgentCode.Text = __LangDict["txtAgentCode"] + ":";      //戶主:
            lblAgentCName.Text = __LangDict["txtAgentCName"] + ":";    //戶名:
            
        }

        private void pageHeader_Format(object sender, EventArgs e) {
            /*
            lblDate.Text = GetRptTranslatedCode(__LangCode, "txtDate", lblDate.Text);                                   //日期
            lblExpGroup.Text = GetRptTranslatedCode(__LangCode, "txtExpGroup", lblDate.Text, "rMthEndExpenseTran");     //類別
            lblCage.Text = GetRptTranslatedCode(__LangCode, "txtCageName", lblDate.Text, "rMthEndExpenseTran");         //場館
            lblExpType.Text = GetRptTranslatedCode(__LangCode, "txtExpType", lblDate.Text, "rMthEndExpenseTran");       //類型
            lblRemark.Text = GetRptTranslatedCode(__LangCode, "txtRemark", lblDate.Text, "rMthEndExpenseTran");         //備註
            lblQty.Text = GetRptTranslatedCode(__LangCode, "txtQty", lblDate.Text, "rMthEndExpenseTran");               //數量
            lblPrice.Text = GetRptTranslatedCode(__LangCode, "txtPrice", lblDate.Text, "rMthEndExpenseTran");           //單價
            lblAmt.Text = GetRptTranslatedCode(__LangCode, "txtTotAmount", lblDate.Text, "rMthEndExpenseTran");         //總額
            */
            lblDate.Text = __LangDict["txtDate"];             //日期
            lblExpGroup.Text = __LangDict["txtExpGroup"];     //類別
            lblCage.Text = __LangDict["txtCageName"];         //場館
            lblExpType.Text = __LangDict["txtExpType"];       //類型
            lblRemark.Text = __LangDict["txtRemark"];         //備註
            lblQty.Text = __LangDict["txtQty"];               //數量
            lblPrice.Text = __LangDict["txtPrice"];           //單價
            lblAmt.Text = __LangDict["txtTotAmount"];         //總額

        }

        private void groupFooter1_Format(object sender, EventArgs e) {
            /*
            lblTotAmt.Text = GetRptTranslatedCode(__LangCode, "txtTotAmount", lblTotAmt.Text, "rMthEndExpenseTran") + ":";                  // "總消費:"
            lblOverSpentRemark.Text = GetRptTranslatedCode(__LangCode, "txtOverSpentRemark", lblOverSpentRemark.Text, "rMthEndExpenseTran");  // "* 超額消費會在月息扣除";
            */
            lblTotAmt.Text = __LangDict["txtTotAmount"] + ":";           // "總消費:"
            lblOverSpentRemark.Text = __LangDict["txtOverSpentRemark"];  // "* 超額消費會在月息扣除";
        }

        private void pageFooter_Format(object sender, EventArgs e) {
            /*
            lblPageNo.Text = GetRptTranslatedCode(__LangCode, "txtPage", lblPageNo.Text) + ":";             //"頁數: ";
            lblUpdBy.Text = GetRptTranslatedCode(__LangCode, "txtUpdBy", lblUpdBy.Text) + ":";              //"經手人:";
            */
            lblPageNo.Text = __LangDict["txtPage"] + ":";          //"頁數: ";
            lblUpdBy.Text = __LangDict["txtUpdBy"] + ":";          //"經手人:";
        }

        private void detail_Format(object sender, EventArgs e) {
            CheckField(wAmount);
            CheckField(wTotalAmount);
        }

        private void CheckField(TextBox txb) {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$") {
                txb.Text = string.Empty;
            } else {
                if (_text.Contains("-")) {
                    txb.ForeColor = Color.Red;
                } else {
                    txb.ForeColor = Color.Black;
                }
            }
        }
        /*
        private string GetRptTranslatedCode(string pLang, string pFieldName, string pDefaultValue, string pType = "GLOBAL") {
            string _rtn = string.Empty;
            _rtn = pDefaultValue;
            if (__LangLst.Count() > 0) {
                if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).FirstOrDefault().wValue;
                } else if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").FirstOrDefault().wValue;
                }
            }
            // prevent : char in the db, add in coding
            if (!string.IsNullOrEmpty(_rtn)) {
                _rtn = _rtn.TrimEnd(':', ' ', '：');
            }
            return _rtn;
        }
        */
    }
}
