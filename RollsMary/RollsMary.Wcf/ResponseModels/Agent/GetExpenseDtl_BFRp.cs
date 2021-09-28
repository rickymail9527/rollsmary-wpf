using RollsMary.Data.DataContext.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.Agent
{
    

    [DataContract]
    public class GetExpenseDtl_BFRp : BaseListRp
    {
        [DataMember]
        public List<GetExpenseDtl_BFResult> wLst { get; set; }
    }
}