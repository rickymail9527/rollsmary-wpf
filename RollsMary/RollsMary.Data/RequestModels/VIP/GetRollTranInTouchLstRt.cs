using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetRollTranInTouchLstRt : BaseListRt {
        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pInDate { get; set; }

        [DataMember]
        public string pStatus { get; set; }


    }
}
