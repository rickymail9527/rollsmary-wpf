using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetIOUPenaltyRtnListRt : BaseListRt {
        [DataMember]
        public string pMType { get; set; }

        [DataMember]
        public string pCompLocation { get; set; }

        [DataMember]
        public string pCompLocationGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pActionType { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public bool pIsShowCurrentMth { get; set; }

        [DataMember]
        public string pShowType { get; set; }
    }
}
