using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentRelation_DisplayRp : BaseListRp {

        [DataMember]
        public List<GetAgentRelation_DisplayResult> wLst { get; set; }
    }
}