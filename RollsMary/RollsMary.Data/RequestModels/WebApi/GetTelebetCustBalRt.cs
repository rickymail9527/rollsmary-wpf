using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    public class GetTelebetCustBalRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long pCustomerRid { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pPlatform { get; set; }

    }
}
