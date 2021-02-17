using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetSettleInstantV2Rp : BaseListRp {
        [DataMember]
        public List<SetSettleInstantV2Result> wLst { get; set; }
    }
}