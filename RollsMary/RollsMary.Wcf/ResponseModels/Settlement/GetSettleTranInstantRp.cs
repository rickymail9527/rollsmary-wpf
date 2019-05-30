using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleTranInstantRp : BaseListRp{
        [DataMember]
        public List<GetSettleTranInstantResult> wLst { get; set; }
    }
}