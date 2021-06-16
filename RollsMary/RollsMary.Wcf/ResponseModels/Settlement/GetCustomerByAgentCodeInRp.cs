using RollsMary.Data.DataContext.SettlementContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class GetCustomerByAgentCodeInRp : BaseListRp {
        [DataMember]
        public List<GetCustomerByAgentCodeInResult> m_lst { get; set; }
    }
}