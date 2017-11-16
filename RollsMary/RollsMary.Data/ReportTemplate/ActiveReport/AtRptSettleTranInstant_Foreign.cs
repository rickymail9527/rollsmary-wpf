using System;
using System.Collections.Generic;
using System.Drawing;

using DataDynamics.ActiveReports;
using DataDynamics.ActiveReports.Document;
using RollsMary.Data.DataContext.ReportContext;

namespace RollsMary.Data.ReportTemplate.ActiveReport {
    /// <summary>
    /// Summary description for AtRptSettleTranInstant.
    /// </summary>
    public partial class AtRptSettleTranInstant_Foregin : DataDynamics.ActiveReports.ActiveReport
    {
        //*wcf start
        private List<SetSettleInstantResult> __SubDataList;
        private List<GetSettleInstantPrintOutResult> __SubRptDataList;
        private string __sType = "";

        public AtRptSettleTranInstant_Foregin()
        {
            //
            // Required for Windows Form Designer support
            //
            
            InitializeComponent();
            this.Document.Printer.PrinterName = "";
            this.PageSettings.Orientation = PageOrientation.Landscape;
            this.PageSettings.PaperKind = System.Drawing.Printing.PaperKind.A4;
            float _left = float.Parse("0.2");
            float _top = float.Parse("0.1");
            float _right = float.Parse("0.2");
            float _bottom = float.Parse("0.2");
            this.PageSettings.Margins = new Margins(_left, _top, _right, _bottom);           
          
        }

        public void SetParam(List<SetSettleInstantResult> _SubDatalst)
        {
            __SubDataList = _SubDatalst;
            __sType = "PREVIEW";
        }
        public void SetRptParam(List<GetSettleInstantPrintOutResult> _SubRptDatalst) {
            __SubRptDataList = _SubRptDatalst;
            __sType = "REPORT";

        }
        private void detail_Format(object sender, EventArgs e)
        {
            CheckField(wC_Comm);
            CheckField(w_TotalRoll); 
            CheckField(wBFDrink);  
            CheckField(wCurTotExp);
            CheckField(wCurTotExp_Card);
            CheckField(wDrinkRemain);
            CheckField(wExpRemain);
            CheckField(wGlobalPoint_InForeignCurr);
        }

        private void reportFooter1_Format(object sender, EventArgs e)
        {
            if (__sType == "PREVIEW") {
                foreach (var item in __SubDataList) {
                    gwBFExp.Value = item.wBFExp;
                    gwBFExpDeduct.Value = item.wBFExpDeduct;
                    gwCommissionCutoff.Value = item.wCommissionCutoff;
                    gwDrinkToCash.Value = item.wDrinkToCash;
                    gwExpRemain.Value = item.wExpRemain;
                    gwBFPenalty.Value = item.wBFPenalty;
                    gwPenaltyDeduct.Value = item.wPenaltyDeduct;
                    gwC_Comm.Value = item.wC_Comm;
                    gwCommissionCutoffHKD.Value = item.wCommissionCutoffHKD;
                    gwCurrCode.Value = "(" + item.wCurrCode + ")";
                    txtRollDtl_Display.Value = item.wRollDtl_Display;
                    txtCommDtl_Display.Value = item.wCommDtl_Display;
                }
            } else {
                foreach (var item in __SubRptDataList) {
                    gwBFExp.Value = item.wBFExp;
                    gwBFExpDeduct.Value = item.wBFExpDeduct;
                    gwCommissionCutoff.Value = item.wCommissionCutoff;
                    gwDrinkToCash.Value = item.wDrinkToCash;
                    gwExpRemain.Value = item.wExpRemain;
                    gwBFPenalty.Value = item.wBFPenalty;
                    gwPenaltyDeduct.Value = item.wPenaltyDeduct;
                    gwC_Comm.Value = item.wC_Comm;
                    gwCommissionCutoffHKD.Value = item.wCommissionCutoffHKD;
                    gwCurrCode.Value = "(" + item.wCurrCode + ")";
                    txtRollDtl_Display.Value = item.wRollDtl_Display;
                    txtCommDtl_Display.Value = item.wCommDtl_Display;
                }
        }

            CheckField(gwBFExp);
            CheckField(gwBFExpDeduct);
            CheckField(gwBFPenalty);
            CheckField(gwCommissionCutoff);
            CheckField(gwDrinkToCash);
            CheckField(gwExpRemain);
            CheckField(gwPenaltyDeduct);
            CheckField(gwC_Comm);
            CheckField(gwCommissionCutoffHKD);
            if (gwCommissionCutoffHKD.Text != "") {
                gwCommissionCutoffHKD.Visible = true;
                lblPaidByHKD.Visible = true;
                lblPaidByHKD.Text = "以港幣支付:";
            }

        }

        private void CheckField(TextBox txb)
        {
            if (txb == null || txb.Text == null) return;
            string _text = txb.Text.ToString().Trim();
            if (string.IsNullOrEmpty(_text) || _text == "萬" || _text == "$" || _text == "0萬" || _text == "0$")
            {
                txb.Text = string.Empty;
            }
            else
            {
                if (_text.Contains("("))
                {
                    txb.ForeColor = Color.Red;
                }
                else
                {
                    txb.ForeColor = Color.Black;
                }
            }
        }
        
        //* wcf end*/
    }
}
