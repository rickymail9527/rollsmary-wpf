using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    public class GetCustWinLossTranLogRt : BaseListRt {

        [DataMember]
        public long? pCustWinLossTranRID { get; set; }
    }
}
