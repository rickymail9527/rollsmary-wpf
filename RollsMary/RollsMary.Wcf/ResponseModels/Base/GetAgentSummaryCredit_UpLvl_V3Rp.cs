using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentSummaryCredit_UpLvl_V3Rp : BaseListRp {

        [DataMember]
        public List<GetAgentSummaryCredit_UpLvl_V3Result> wLst { get; set; }
    }
}