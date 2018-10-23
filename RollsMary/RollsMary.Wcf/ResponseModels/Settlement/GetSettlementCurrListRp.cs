using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettlementCurrListRp : BaseListRp {
        [DataMember]
        public List<spqGetSettlementCurrListResult> wLst { get; set; }
    }
}