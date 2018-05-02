using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    public class GetChip_ByLocationRp : BaseListRp {
        [DataMember]
        public List<GetChip_ByLocationResult> wLst { get; set; }
    }
}