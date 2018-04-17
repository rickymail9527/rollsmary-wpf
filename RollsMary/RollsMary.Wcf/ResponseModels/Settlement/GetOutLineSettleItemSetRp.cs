using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {

    [DataContract]
    public class GetOutLineSettleItemSetRp : BaseListRp {
        [DataMember]
        public List<GetOutLineSettleItemSetResult> wLst { get; set; }
    }
}