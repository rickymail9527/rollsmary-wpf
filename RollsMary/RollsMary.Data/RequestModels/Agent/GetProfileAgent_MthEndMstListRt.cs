using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetProfileAgent_MthEndMstListRt : BaseListRt {

        [DataMember]
        public string pSetType { get; set; }

        [DataMember]
        public string pRegionGrp { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
        [DataMember]
        public string pCurrCode { get; set; }
    }
}
