using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetCustWinLossTableStaff_ShifCutRt : BaseListRt {
        [DataMember]
        public long pFollowBy { get; set; }

        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
    }
}
