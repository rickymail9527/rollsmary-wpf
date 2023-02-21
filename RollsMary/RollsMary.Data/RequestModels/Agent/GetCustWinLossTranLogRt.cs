using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    public class GetCustWinLossTranLogRt : BaseListRt {
        [DataMember]
        public long? pCustWinLossTranRID { get; set; }
    }
}
