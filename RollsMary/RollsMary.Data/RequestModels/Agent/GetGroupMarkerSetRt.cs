using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetGroupMarkerSetRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }
    }
}
