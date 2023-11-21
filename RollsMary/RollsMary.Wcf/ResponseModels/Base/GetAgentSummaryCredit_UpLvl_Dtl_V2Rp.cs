using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentSummaryCredit_UpLvl_Dtl_V2Rp : BaseListRp {

        [DataMember]
        public List<GetAgentSummaryCredit_UpLvl_Dtl_V2Result> wLst { get; set; }
    }
}