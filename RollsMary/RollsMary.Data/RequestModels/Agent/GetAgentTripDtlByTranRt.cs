using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetAgentTripDtlByTranRt : BaseListRt {
        [DataMember]
        public string pTranNo { get; set; }
    }
}
