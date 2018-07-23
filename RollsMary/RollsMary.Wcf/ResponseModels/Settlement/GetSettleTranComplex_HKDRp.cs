using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleTranComplex_HKDRp : BaseListRp {
        [DataMember]
        public List<GetSettleTranComplexLst_HKDResult> wLst { get; set; }
    }
}