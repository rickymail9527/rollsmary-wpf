using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetMthEndServiceLogRp : BaseListRp {
        [DataMember]
        public List<GetMthEndServiceLogResult> wLst { get; set; }
    }
}