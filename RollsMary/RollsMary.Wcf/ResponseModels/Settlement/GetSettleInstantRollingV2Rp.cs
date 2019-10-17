using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleInstantRollingV2Rp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantRollingV2Result> wLst { get; set; }
    }
}