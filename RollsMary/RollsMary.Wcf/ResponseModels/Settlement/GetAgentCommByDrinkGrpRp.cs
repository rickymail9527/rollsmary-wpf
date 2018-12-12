using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetAgentCommByDrinkGrpRp : BaseListRp {
        [DataMember]
        public List<GetAgentCommByDrinkGrpResult> m_lst { get; set; }
    }
}