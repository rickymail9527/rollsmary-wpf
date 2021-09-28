using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetIOU_OSListRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDnAgentCodeIn { get; set; }

        [DataMember]
        public string pIncludeSpecial { get; set; }

        [DataMember]
        public string pIsExpire { get; set; }

        [DataMember]
        public string pWithRefNo { get; set; }

        [DataMember]
        public string pMType { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}