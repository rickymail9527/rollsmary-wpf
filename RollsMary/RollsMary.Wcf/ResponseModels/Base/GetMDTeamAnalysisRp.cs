using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    public class GetMDTeamAnalysisRp : BaseListRp {
        [DataMember]
        public List<GetMDTeamAnalysisResult> wLst { get; set; }
    }
}