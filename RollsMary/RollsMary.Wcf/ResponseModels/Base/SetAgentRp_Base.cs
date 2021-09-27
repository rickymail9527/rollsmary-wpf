using RollsMary.Data.DataContext.BaseContext;
using System.Runtime.Serialization;
using System.Collections.Generic;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class SetAgentRp_Base : BaseListRp {

        [DataMember]
        public List<SetAgentResult> wLst { get; set; }
    }
}