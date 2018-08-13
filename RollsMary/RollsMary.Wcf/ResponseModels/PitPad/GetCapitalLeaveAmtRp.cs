using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.PitPad {
    public class GetCapitalLeaveAmtRp : BaseRp {
        public string wCapitalLeaveAmtStr { get; set; }
        public decimal wCapitalRemarkAmt { get; set; }
        public decimal wLeaveRemarkAmt { get; set; }
    }
}