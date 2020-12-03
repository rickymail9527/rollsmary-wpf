using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleTranComplexRp : BaseListRp {
        [DataMember]
        public List<GetSettleTranComplexLstResult> wLst { get; set; }
    }
}