using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetAdviceFollowRp : BaseRp {
        [DataMember]
        public List<GetAdviceFollowResult> wLst { get; set; }
    }
}