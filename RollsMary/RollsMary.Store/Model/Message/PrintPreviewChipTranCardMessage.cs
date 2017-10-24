using RollsMary.Base.Model.Messages;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Store.Model.Message {
    public class PrintPreviewChipTranCardMessage : PrintMessageBase{
        public DateTime wCurDateTime { get; set; }
        public decimal wCashChip { get; set; }
        public decimal wTotSetAmt_Cash { get; set; }
        public string wClientSign { get; set; }
        public string wCompanySign { get; set; }
        public string wRemark { get; set; }
        public string wCName { get; set; }
        public int? wPrtRow { get; set; }
        public int? wPrtPage { get; set; }

        public string pAgentCodeIn { get; set; }
    }
}
