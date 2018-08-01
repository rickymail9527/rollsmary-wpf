using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetServiceLogRp : BaseListRp {
        [DataMember]
        public List<GetServiceLogResult> wLst { get; set; }
    }
}