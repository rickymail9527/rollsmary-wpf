
using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetMD_AgentDataAnalysis_V2_Manage_MeetingRp : BaseListRp {
        [DataMember]
        public List<GetMD_AgentDataAnalysis_V2_Manage_MeetingResult> wLst { get; set; }
    }
}