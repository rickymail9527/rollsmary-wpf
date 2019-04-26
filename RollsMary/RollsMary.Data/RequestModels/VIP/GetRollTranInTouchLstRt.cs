using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetRollTranInTouchLstRt : BaseListRt {
        [DataMember]
        public int? pCompNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pStatus { get; set; }


    }
}
