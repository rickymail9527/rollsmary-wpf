using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetMD_AgentDataAnalysis_BaseRp : BaseListRp {

        [DataMember]
        public List<GetMD_AgentDataAnalysisResult> wLst { get; set; }

    }
}