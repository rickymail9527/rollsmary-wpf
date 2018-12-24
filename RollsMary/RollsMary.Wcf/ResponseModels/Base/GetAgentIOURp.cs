using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentIOURp : BaseListRp {

        [DataMember]
        public List<GetAgentIOUResult> wLst { get; set; }
    }
}