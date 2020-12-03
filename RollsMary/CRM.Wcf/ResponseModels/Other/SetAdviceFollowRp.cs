using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class SetAdviceFollowRp : BaseRp {
        [DataMember]
        public List<SetAdviceFollowResult> wLst { get; set; }
    }
}