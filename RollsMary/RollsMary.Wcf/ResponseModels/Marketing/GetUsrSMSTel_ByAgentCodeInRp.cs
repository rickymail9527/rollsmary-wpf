using RollsMary.Data.DataContext.MarketingContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetUsrSMSTel_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public List<GetUsrSMSTel_ByAgentCodeInResult> wLst { get; set; }
    }
}