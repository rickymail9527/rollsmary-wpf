using RollsMary.VIP.VIPService;
using System.Collections.Generic;

namespace RollsMary.VIP.Model.Extend {
    public class RegionInTouchModel {

        public string wCode { get; set; }

        public string wTitle { get; set; }

        public int wSeqNo { get; set; }

        public List<GetRollTranInTouchLstResult> GetRollTranInTouchLst { get; set; }

        public bool IsShowDetail { get; set; }
    }
}
