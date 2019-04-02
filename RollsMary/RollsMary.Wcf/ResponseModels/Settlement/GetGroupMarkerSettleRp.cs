using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetGroupMarkerSettleRp : BaseListRp {
        [DataMember]
        public List<GetGroupMarkerSettleResult> wLst { get; set; }

    }
}