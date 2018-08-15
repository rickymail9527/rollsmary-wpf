using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetRemarkRt : BaseListRt {

        [DataMember]
        public System.Nullable<long> pCustWinLossTranRID { get; set; }

        [DataMember]
        public string pRemarkType { get; set; }
        [DataMember]
        public string pInputType { get; set; }
    }
}