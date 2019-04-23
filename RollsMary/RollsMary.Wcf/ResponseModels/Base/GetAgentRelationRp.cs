using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentRelationRp : BaseListRp {

        [DataMember]
        public List<GetAgentRelationResult> wLst { get; set; }
    }
}