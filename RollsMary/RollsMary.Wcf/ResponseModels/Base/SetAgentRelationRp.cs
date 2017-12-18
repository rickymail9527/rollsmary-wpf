using RollsMary.Data.DataContext.BaseContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class SetAgentRelationRp : BaseListRp {

        [DataMember]
        public List<SetAgentRelationResult> wLst { get; set; }
    }
}