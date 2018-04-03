using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetUsrSMSTel_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetUsrSMSTel_ByAgentCodeInResult> wLst { get; set; }
    }
}