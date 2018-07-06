using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Linq;
using System.Collections.Generic;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptCounterBalSettle_Sub.
    /// </summary>
    public partial class AtRptMthEndExpenseTran_Sub : DataDynamics.ActiveReports.ActiveReport
    {
        //private List<GetRptLangResult> __LangLst;
        private string __LangCode;
        private Dictionary<string, string> __LangDict;
        public AtRptMthEndExpenseTran_Sub(Dictionary<string, string> _LangDict, string _LangCode)
        {
            //
            // Required for Windows Form Designer support
            //
            InitializeComponent();
            //__LangLst = _LangLst;
            __LangDict =_LangDict ;
            __LangCode = _LangCode;
        }

        private void reportHeader1_Format(object sender, EventArgs e) {
            /*
            tbOverSpentExp.Text = GetRptTranslatedCode(__LangCode, "txtOverSpentExp", tbOverSpentExp.Text, "rMthEndExpenseTran");
            tbExpiredExp.Text = GetRptTranslatedCode(__LangCode, "txtExpiredExp", tbExpiredExp.Text, "rMthEndExpenseTran");
            tbAmtShouldPaid.Text = GetRptTranslatedCode(__LangCode, "txtAmtShouldPaid", tbAmtShouldPaid.Text, "rMthEndExpenseTran");
            tbBonusPoint.Text = GetRptTranslatedCode(__LangCode, "txtBonusPoint", tbBonusPoint.Text, "rMthEndExpenseTran");
            tbBFBonusPoint.Text = GetRptTranslatedCode(__LangCode, "txtBFBonusPoint", tbBFBonusPoint.Text, "rMthEndExpenseTran");
            tbBonusPointThisMth.Text = GetRptTranslatedCode(__LangCode, "txtBonusPointThisMth", tbBonusPointThisMth.Text, "rMthEndExpenseTran");
            tbTotBonusPoint.Text = GetRptTranslatedCode(__LangCode, "txtTotBonusPoint", tbTotBonusPoint.Text, "rMthEndExpenseTran");
            tbExpSum.Text = GetRptTranslatedCode(__LangCode, "txtSumExpense", tbExpSum.Text, "rMthEndExpenseTran");
            tbCardExp.Text = GetRptTranslatedCode(__LangCode, "txtCardExpense", tbCardExp.Text, "rMthEndExpenseTran");
            tbTotExp.Text = GetRptTranslatedCode(__LangCode, "txtTotExpense", tbTotExp.Text, "rMthEndExpenseTran");
            tbBonusPointBal.Text = GetRptTranslatedCode(__LangCode, "txtExpBal", tbBonusPointBal.Text, "rMthEndExpenseTran");
            tbDueDate.Text = GetRptTranslatedCode(__LangCode, "txtExpDueDate", tbDueDate.Text, "rMthEndExpenseTran");
            tbWynnGrp.Text = GetRptTranslatedCode(__LangCode, "txtWynnGrp", tbWynnGrp.Text, "rMthEndExpenseTran");
            tbCommonGrp.Text = GetRptTranslatedCode(__LangCode, "txtCommonGrp", tbCommonGrp.Text, "rMthEndExpenseTran");
            */

            tbOverSpentExp.Text = __LangDict["txtOverSpentExp"];
            tbExpiredExp.Text = __LangDict["txtExpiredExp"];
            tbAmtShouldPaid.Text = __LangDict["txtAmtShouldPaid"];
            tbBonusPoint.Text = __LangDict["txtBonusPoint"];
            tbBFBonusPoint.Text = __LangDict["txtBFBonusPoint"];
            tbBonusPointThisMth.Text = __LangDict["txtBonusPointThisMth"];
            tbTotBonusPoint.Text = __LangDict["txtTotBonusPoint"];
            tbExpSum.Text = __LangDict["txtSumExpense"];
            tbCardExp.Text = __LangDict["txtCardExpense"];
            tbTotExp.Text = __LangDict["txtTotExpense"];
            tbBonusPointBal.Text = __LangDict["txtExpBal"];
            tbDueDate.Text = __LangDict["txtExpDueDate"];
            tbWynnGrp.Text = __LangDict["txtWynnGrp"];
            tbCommonGrp.Text = __LangDict["txtCommonGrp"];


            //textBox47.Text 
            //decimal i;
        }
        /*
        private string GetRptTranslatedCode(string pLang, string pFieldName, string pDefaultValue, string pType = "GLOBAL") {
            string _rtn = string.Empty;
            _rtn = pDefaultValue;
            if (__LangLst.Count() > 0) {
                if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && pType == q.wType).FirstOrDefault().wValue;
                }
                else if (__LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").Any()) {
                    _rtn = __LangLst.Where(q => pLang == q.wLang && pFieldName == q.wFieldName && q.wType == "GLOBAL").FirstOrDefault().wValue;
                }
            }
            return _rtn;
        }
        */
    }
}
