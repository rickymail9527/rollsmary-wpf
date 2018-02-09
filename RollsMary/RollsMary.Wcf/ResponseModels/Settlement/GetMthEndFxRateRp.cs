using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetMthEndFxRateRp : BaseListRp{
        [DataMember]
        public List<GetMthEndFxRateResult> wLst { get; set; }
    }
}