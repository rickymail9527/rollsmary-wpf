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
    public partial class AtRptSettleTranInstant : DataDynamics.ActiveReports.ActiveReport
    {//*wcf start
        private List<SetSettleInstantResult> __SubDataList;
        private List<SetSettleInstantV2Result> __SubDataListV2;
        private List<GetSettleInstantPrintOutResult> __SubRptDataList;
        private string __sType = "";

        public AtRptSettleTranInstant()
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
            
            textBox.Border.BottomStyle = BorderLineStyle.None;
            textBox2.Border.BottomStyle = BorderLineStyle.None;
            textBox3.Border.BottomStyle = BorderLineStyle.None;
            textBox4.Border.BottomStyle = BorderLineStyle.None;
            textBox5.Border.BottomStyle = BorderLineStyle.None;
            textBox6.Border.BottomStyle = BorderLineStyle.None;
            textBox7.Border.BottomStyle = BorderLineStyle.None;
            textBox8.Border.BottomStyle = BorderLineStyle.None;
            gwC_Comm.Border.BottomStyle = BorderLineStyle.None;            
            label5.Border.BottomStyle = BorderLineStyle.None;
            this.wCompCName.Border.BottomStyle = BorderLineStyle.None;
            this.wCurTotExp.Border.BottomStyle = BorderLineStyle.None;
            this.wBFDrink.Border.BottomStyle = BorderLineStyle.None;
            this.wC_Comm.Border.BottomStyle = BorderLineStyle.None;
            this.w_TotalRoll.Border.BottomStyle = BorderLineStyle.None;
            this.wExpRemain.Border.BottomStyle = BorderLineStyle.None;
            this.wCurTotExp_Card.Border.BottomStyle = BorderLineStyle.None;


            textBox.Border.RightStyle  = BorderLineStyle.None;
            textBox2.Border.RightStyle = BorderLineStyle.None;
            textBox3.Border.RightStyle = BorderLineStyle.None;
            textBox4.Border.RightStyle = BorderLineStyle.None;
            textBox5.Border.RightStyle = BorderLineStyle.None;
            textBox6.Border.RightStyle = BorderLineStyle.None;
            textBox7.Border.RightStyle = BorderLineStyle.None;
            textBox8.Border.RightStyle = BorderLineStyle.None;
            gwC_Comm.Border.RightStyle = BorderLineStyle.None;
            label5.Border.RightStyle = BorderLineStyle.None;
            this.wCompCName.Border.RightStyle = BorderLineStyle.None;
            this.wCurTotExp.Border.RightStyle = BorderLineStyle.None;
            this.wBFDrink.Border.RightStyle = BorderLineStyle.None;
            this.wC_Comm.Border.RightStyle = BorderLineStyle.None;
            this.w_TotalRoll.Border.RightStyle = BorderLineStyle.None;
            this.wExpRemain.Border.RightStyle = BorderLineStyle.None;
            this.wCurTotExp_Card.Border.RightStyle = BorderLineStyle.None;
          
            


        }

        public void SetParam(List<SetSettleInstantResult> _SubDatalst)
        {
            __SubDataList = _SubDatalst;
            __sType = "PREVIEW";
        }
        public void SetParam(List<SetSettleInstantV2Result> _SubDatalstV2) {
            __SubDataListV2 = _SubDatalstV2;
            __sType = "PREVIEWV2";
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
                    txtRollDtl_Display.Value = item.wRollDtl_Display;
                    txtCommDtl_Display.Value = item.wCommDtl_Display;
                }
            
            }
            else if (__sType == "PREVIEWV2") {
                foreach (var item in __SubDataListV2) {
                    gwBFExp.Value = item.wBFExp;
                    gwBFExpDeduct.Value = item.wBFExpDeduct;
                    gwCommissionCutoff.Value = item.wCommissionCutoff;
                    gwDrinkToCash.Value = item.wDrinkToCash;
                    gwExpRemain.Value = item.wExpRemain;
                    gwBFPenalty.Value = item.wBFPenalty;
                    gwPenaltyDeduct.Value = item.wPenaltyDeduct;
                    gwC_Comm.Value = item.wC_Comm;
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
      //*//* wcf end*/
    }
}
