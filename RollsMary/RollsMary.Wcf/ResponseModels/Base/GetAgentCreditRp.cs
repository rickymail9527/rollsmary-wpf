using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentCreditRp : BaseListRp {

        [DataMember]
        public List<GetAgentCreditResult> wLst { get; set; }
    }
}