using RollsMary.Base.Model.Messages;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Store.Model.Message {
    public class PrintPreviewChipTranReceiptMessage :  PrintMessageBase{
        public string wRefNo { get; set; }
        public DateTime wCurDateTime { get; set; }
        public decimal wCashChip { get; set; }
        public string wCurrCName { get; set; }
        public string wDepositor { get; set; }
        public string wRemark { get; set; }
        public decimal wGrpTotAmt_Cash { get; set; }
        public string pAgentCodeIn { get; set; }
        public string wTranType { get; set; }
    }
}
