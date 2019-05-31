using RollsMary.Base.Model.Messages;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.BPlay.Model.Message {
    public class PrintPreviewConfirmSheetMessage : PrintMessageBase {
        public DateTime? wSettleDateTime { get; set; }
        public decimal? wRolling { get; set; }
        public decimal? wCapitalCommission { get; set; }
        public decimal? wTableCheckOutAmt { get; set; }
        public decimal? wWinLoss { get; set; }
        public decimal? wCapitalWinLoss { get; set; }
        public decimal? wCapitalRealWinLoss { get; set; }
       
        public decimal wTips { get; set; }
        
        public string wRemark { get; set; }
        public string wTipsStr { get; set; }

        //text
        public string sPrintDate { get; set; }
        public string sSettleDate { get; set; }
        public string sSettleTime { get; set; }
        public string sRolling { get; set; }
        public string sCommission { get; set; }
        public string sTableCheckOutAmt { get; set; }
        public string sCustWin { get; set; }
        public string sAgentLoss { get; set; }
        public string sRealLoss { get; set; }
        public string sCustLoss { get; set; }
        public string sAgentWin { get; set; }
        public string sRealWin { get; set; }
        public string sCashOut { get; set; }
        public string sTips { get; set; }
        public string sIOU { get; set; }
        public string sSettleDateTime { get; set; }

    }
}
