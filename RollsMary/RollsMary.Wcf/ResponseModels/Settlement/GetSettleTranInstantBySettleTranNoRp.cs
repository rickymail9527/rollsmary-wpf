using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleTranInstantBySettleTranNoRp : BaseListRp{
        [DataMember]
        public List<GetSettleTranInstantBySettleTranNoResult> wLst { get; set; }
    }
}