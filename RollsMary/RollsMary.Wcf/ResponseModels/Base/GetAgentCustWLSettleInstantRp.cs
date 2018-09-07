using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentCustWLSettleInstantRp : BaseListRp {

        [DataMember]
        public List<GetAgentCustWLSettleInstantResult> wLst { get; set; }
    }
}