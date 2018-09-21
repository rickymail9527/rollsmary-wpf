using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentTypeCRMDashRp : BaseListRp {

        [DataMember]
        public List<GetAgentTypeCRMDashResult> wLst { get; set; }
    }
}