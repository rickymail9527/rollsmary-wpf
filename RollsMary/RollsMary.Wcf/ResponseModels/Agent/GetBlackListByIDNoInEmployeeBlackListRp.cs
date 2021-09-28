using RollsMary.Data.DataContext.SUNERP.AgentContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetBlackListByIDNoInEmployeeBlackListRp : BaseListRp {

        [DataMember]
        public List<GetBlackListByIDNoInEmployeeBlackListResult> wLst { get; set; }
    }
}