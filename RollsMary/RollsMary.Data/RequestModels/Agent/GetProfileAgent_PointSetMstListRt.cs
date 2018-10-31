using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetProfileAgent_PointSetMstListRt : BaseListRt {
        [DataMember]
        public string pRegionGrp { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }
    }
}
