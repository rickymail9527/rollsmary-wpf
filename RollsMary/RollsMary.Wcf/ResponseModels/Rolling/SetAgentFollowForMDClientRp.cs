using RollsMary.Data.DataContext.RollingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Rolling {

    [DataContract]
    public class SetAgentFollowForMDClientRp : BaseListRp {

        [DataMember]
        public List<SetAgentFollowForMDClientResult> wLst { get; set; }

    }
}