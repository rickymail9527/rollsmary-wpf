using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetBonusPointsRp : BaseListRp {
        [DataMember]
        public List<GetBonusPointsResult> wLst { get; set; }
    }
}