using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetSettleInstantSetManilaRp : BaseListRp {
        [DataMember]
        public List<GetSettleInstantSetManilaResult> m_lst { get; set; }
    }
}