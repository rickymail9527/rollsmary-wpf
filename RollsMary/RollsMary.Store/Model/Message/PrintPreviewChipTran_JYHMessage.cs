using RollsMary.Base.Model.Messages;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Store.Model.Message {
    public class PrintPreviewChipTran_JYHMessage : PrintMessageBase {
        public string wDepositor { get; set; }
        public string wCashChip { get; set; }
        public DateTime wCurDateTime { get; set; } 
    }
}
