using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class GetAgentRemarkHistoryRp : BaseListRp {

        [DataMember]
        public List<GetAgentRemarkHisForAgentSummayResult> mLst { get; set; }
    }
}