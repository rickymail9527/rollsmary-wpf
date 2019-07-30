using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetGiftTranRedemptionLstRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pEventName { get; set; }

        [DataMember]
        public DateTime? pFormDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }

        [DataMember]
        public string pEventStatus { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}
