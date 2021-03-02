using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {
    [DataContract]
    public class GetAgentChipSummary_AmountByCurrCodeRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public int pCompNo { get; set; }


    }
}
