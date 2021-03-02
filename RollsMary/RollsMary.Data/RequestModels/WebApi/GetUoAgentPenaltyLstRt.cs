using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetUoAgentPenaltyLstRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pDateTime { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}