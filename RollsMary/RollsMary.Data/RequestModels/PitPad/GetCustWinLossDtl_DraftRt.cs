using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.PitPad {
    public class GetCustWinLossDtl_DraftRt : BaseListRt {
        [DataMember]
        public long pCustWinLossTranRID { get; set; }
    }
}
