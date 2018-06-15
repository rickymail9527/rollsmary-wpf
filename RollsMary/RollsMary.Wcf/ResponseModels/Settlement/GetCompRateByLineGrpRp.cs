using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetCompRateByLineGrpRp : BaseListRp{
        [DataMember]
        public List<GetCompRateByLineGrpResult> wLst { get; set; }
    }
}