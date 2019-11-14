using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetBPlayTranDtlRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pBPlayTranRefNo { get; set; }
    }
}