using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    public class GetCustWinLossTranEditLogRt : BaseListRt {
        [DataMember]
        public long? pCustWinLossTranRID { get; set; }
    }
}
