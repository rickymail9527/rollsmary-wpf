using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {
    [DataContract]
    public class GetIOUTran_BySearchRt : BaseListRt {
        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pAgentCName { get; set; }

        [DataMember]
        public string pAgentEName { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}
