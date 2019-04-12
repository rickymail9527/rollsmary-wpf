using System.Runtime.Serialization;


namespace RollsMary.Data.RequestModels.Place {
    public class GetCustWinLossDtl_DraftRt : BaseListRt {
        [DataMember]
        public long pCustWinLossTranRID { get; set; }
    }
}
