using RollsMary.Data.DataContext.CoreContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetAgentByTelNoRp : BaseRp {

        [DataMember]
        public List<GetAgentByTelNoResult> wLst { get; set; }
    }
}