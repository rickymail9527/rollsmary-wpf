using System;

namespace RollsMary.Share.Models {

    public class IVRModel {
        public DateTime wExpireDateTime { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wCheckAgentCodeIn { get; set; }

        public long wReferrerProfileRid { get; set; }

        public string wIVRpw { get; set; }

        public string wAgentCode_Display { get; set; }
    }
}