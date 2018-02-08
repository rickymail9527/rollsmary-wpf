using RollsMary.Base.Model.Messages;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Store.Model.Message {
    public class PrintPreviewCapitalTranBReceiptMessage : PrintMessageBase {
        public decimal wGrpTotAmt { get; set; }
        public decimal wAmount { get; set; }
        public string wCurrCName { get; set; }
        public string wRemark { get; set; }
        public string wDepositor { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string wRefNo { get; set; }
        public string pAgentCodeIn { get; set; }

        public bool IsCallShowPrintFn { get; set; }
        public bool IsCallShowPrintFnWidthAmt { get; set; }
        public decimal pAmt { get; set; }
        public string wTranType { get; set; }
        public string wType { get; set; }
        public string wAgentCode { get; set; }
    }
}
