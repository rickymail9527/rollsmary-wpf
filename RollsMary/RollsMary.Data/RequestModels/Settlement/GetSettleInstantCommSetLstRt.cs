using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    public class GetSettleInstantCommSetLstRt : BaseListRt {

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pIncludeDownLine { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pSettleType { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pChipCode { get; set; }

        [DataMember]
        public string pPlayType { get; set; }
    }
}
