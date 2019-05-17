using RollsMary.Base.Model.Messages;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Marker.Model.Messages {
    public class PrintPreviewPenaltyRtnReceiptMessage : PrintMessageBase {
        public string wAgentCodeIn { get; set; }
        public DateTime? wCurDateTime { get; set; }
        public string wRefNo { get; set; }
        public decimal wTotPenaltyRtn { get; set; }
        public string wDepositor { get; set; }
        public string wIOUType { get; set; }
    }
}
