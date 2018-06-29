using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleTranMthForOpenTranRequestRp : BaseListRp {
        [DataMember]
        public List<GetSettleTranMthForOpenTranRequestResult> wLst { get; set; }
    }
}