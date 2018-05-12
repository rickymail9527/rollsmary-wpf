using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class spqGetSettleInstantInfoRp : BaseListRp {
        [DataMember]
        public List<spqGetSettleInstantInfoResult> wLst { get; set; }
    }
}