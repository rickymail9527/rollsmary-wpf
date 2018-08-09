using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleTranMgmDtlRp : BaseListRp {
        [DataMember]
        public List<GetSettleTranMgmDtlResult> wLst { get; set; }
    }
}