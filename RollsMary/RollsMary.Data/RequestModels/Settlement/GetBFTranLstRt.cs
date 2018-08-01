using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetBFTranLstRt : BaseListRt {
        [DataMember]
        public string pCompLocation { get; set; }

        [DataMember]
        public string pCompLocationGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public bool pIsShare { get; set; }

        [DataMember]
        public string pPointType { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }
    }
}
