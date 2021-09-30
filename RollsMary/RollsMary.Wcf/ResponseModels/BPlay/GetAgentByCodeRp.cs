using RollsMary.Data.DataContext.BPlayDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.BPlay {
    [DataContract]
    public class GetAgentByCodeRp : BaseListRp {
        [DataMember]
        public List<GetAgentByCodeResult> wLst { get; set; }
    }
}