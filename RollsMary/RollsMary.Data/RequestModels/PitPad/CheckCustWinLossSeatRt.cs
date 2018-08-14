using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    [DataContract]
    public class CheckCustWinLossSeatRt : BaseListRt {
        [DataMember]
        public string pTableCodeIn { get; set; }

        [DataMember]
        public int pSeatID { get; set; }

        [DataMember]
        public string pSeatType { get; set; }

        [DataMember]
        public long pCustWinLossRowID { get; set; }
    }
}
