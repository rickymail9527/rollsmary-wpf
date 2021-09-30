using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAgentByAgentCodeRp :BaseListRp {
        [DataMember]
        public List<GetAgentByAgentCodeResult> wLst { get; set; }
    }
}