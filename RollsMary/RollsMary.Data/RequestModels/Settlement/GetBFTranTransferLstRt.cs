using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetBFTranTransferLstRt : BaseListRt {
        [DataMember]
        public string pCompLocation { get; set; }

        [DataMember]
        public string pCompLocationGrp { get; set; }

        [DataMember]
        public string pFrAgentCodeIn { get; set; }

        [DataMember]
        public string pToAgentCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public bool? pIsShare { get; set; }

        [DataMember]
        public string pPointType { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}
