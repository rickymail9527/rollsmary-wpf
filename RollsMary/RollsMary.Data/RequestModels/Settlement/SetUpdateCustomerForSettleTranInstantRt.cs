using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetUpdateCustomerForSettleTranInstantRt : BaseRt {

        [DataMember]
        public string wCustomerCName { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public int? wCompNo { get; set; }

        [DataMember]
        public string wIDNo { get; set; }

        [DataMember]
        public long? wUpdBy { get; set; }

        [DataMember]
        public DateTime? wUpdDt { get; set; }
    }
}