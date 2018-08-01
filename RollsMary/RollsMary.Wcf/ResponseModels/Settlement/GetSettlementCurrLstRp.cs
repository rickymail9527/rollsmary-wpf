using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettlementCurrLstRp : BaseListRp {
        [DataMember]
        public List<GetSettlementCurrListResult> wLst { get; set; }
    }
}