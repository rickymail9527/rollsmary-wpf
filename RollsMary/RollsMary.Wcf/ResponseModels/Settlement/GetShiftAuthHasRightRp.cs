using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetShiftAuthHasRightRp : BaseListRp {
        [DataMember]
        public List<GetShiftAuthHasRightResult> m_lst { get; set; }
    }
}