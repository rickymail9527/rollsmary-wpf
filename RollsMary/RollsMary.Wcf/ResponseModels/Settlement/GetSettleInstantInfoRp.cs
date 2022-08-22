using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleInstantInfoRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantInfoResult> wLst { get; set; }
    }
}