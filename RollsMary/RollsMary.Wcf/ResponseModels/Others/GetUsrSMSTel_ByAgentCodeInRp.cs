using RollsMary.Data.DataContext.OthersContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Others {
    [DataContract]
    public class GetUsrSMSTel_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetUsrSMSTel_ByAgentCodeInResult> wLst { get; set; }
    }
}