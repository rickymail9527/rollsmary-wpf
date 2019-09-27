using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetPitGamingInfoTotalAmtRt : BaseListRt {
        [DataMember]
        public long pCustWinLossTranRID { get; set; }
    }
}
