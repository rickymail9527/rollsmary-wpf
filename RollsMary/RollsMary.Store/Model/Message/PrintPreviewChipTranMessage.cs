using RollsMary.Base.Model.Messages;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Store.Model.Message {
    public class PrintPreviewChipTranMessage : PrintMessageBase {
        public string wRefNo { get; set; }
        public decimal wCashChip { get; set; }
        public string wIOURef { get; set; }
        public string wRemark { get; set; }
        public string wDepositor { get; set; }
        public string wEmpty { get; set; }
        public DateTime wCurDateTime { get; set; }
        public string pAgentCodeIn { get; set; }
    }
}
