using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class CounterRollOutSideRt : BaseListRt {

        [DataMember]
        public string pTranNo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime pOutDateTime { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

        [DataMember]
        public AgentAcTypeUDSubmitJobModel pAgentAcTypeUDSubmitJobModel { get; set; }
    }
}