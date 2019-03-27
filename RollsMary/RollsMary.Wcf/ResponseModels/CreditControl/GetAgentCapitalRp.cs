using RollsMary.Data.DataContext.CreditControlContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetAgentCapitalRp : BaseListRp {

        [DataMember]
        public List<GetAgentCapitalResult> wLst { get; set; }
    }
}