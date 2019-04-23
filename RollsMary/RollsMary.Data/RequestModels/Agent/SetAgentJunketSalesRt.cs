using RollsMary.Data.DataContext.AgentContext;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class SetAgentJunketSalesRt : BaseRt {

        [DataMember]
        public List<GetAgentJunketSales_ByRowIDResult> pData { get; set; }
    }
}