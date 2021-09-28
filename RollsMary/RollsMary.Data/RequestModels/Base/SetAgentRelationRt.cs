using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SetAgentRelationRt : BaseListRt {

        [DataMember]
        public List<GetAgentRelationResult> pLst { get; set; }
    }
}