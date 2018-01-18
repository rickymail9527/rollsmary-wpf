using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetGroupMarkerTradeRp : BaseListRp {
        [DataMember]
        public List<SetGroupMarkerTradeResult> wLst { get; set; }
    }
}