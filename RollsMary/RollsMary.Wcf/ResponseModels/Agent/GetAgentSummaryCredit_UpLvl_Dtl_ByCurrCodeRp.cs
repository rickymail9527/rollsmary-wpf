using RollsMary.Data.DataContext.AgentContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.Agent {
    [DataContract]
    public class GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRp : BaseListRp {

        [DataMember]
        public List<GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeResult> wLst { get; set; }
    }
}