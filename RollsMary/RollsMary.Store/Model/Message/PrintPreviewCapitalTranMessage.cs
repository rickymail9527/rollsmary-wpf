using RollsMary.Base.Model.Messages;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Store.Model.Message {
    public class PrintPreviewCapitalTranMessage : PrintMessageBase {
        public string wBarcodeText { get; set; }
        public string wRefNo { get; set; }
        public decimal wAmount { get; set; }
        public string wIOURef { get; set; }
        public string wRemark { get; set; }
        public string wDepositor { get; set; }
        public string wEmpty { get; set; }
        public DateTime wCurDateTime { get; set; }
        public bool IsCallShowPrint { get; set; }
        public string wType { get; set; }
        public int wCompNo { get; set; }
        public string pAgentCodeIn { get; set; }
        public string wAgentCode { get; set; }
    }
}
