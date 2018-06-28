using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleTranForOpenTranRequestRp : BaseListRp {
        [DataMember]
        public List<GetSettleTranForOpenTranRequestResult> wLst { get; set; }
    }
}