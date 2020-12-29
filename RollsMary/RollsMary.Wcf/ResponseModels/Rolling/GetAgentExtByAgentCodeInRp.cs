using RollsMary.Data.DataContext.RollingContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Rolling {
    [DataContract]
    public class GetAgentExtByAgentCodeInRp : BaseRp {

        [DataMember]
        public List<GetAgentExtByAgentCodeIn_RollingResult> wLst { get; set; }
    }
}