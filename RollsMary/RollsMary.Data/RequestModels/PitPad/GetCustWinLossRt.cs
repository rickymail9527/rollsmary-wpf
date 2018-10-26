using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetCustWinLossRt : BaseListRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public System.Nullable<long> pRowID { get; set; }
    }
}