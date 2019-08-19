using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetAdviceFollowLstRp : BaseRp {
        [DataMember]
        public List<GetAdviceFollowLstResult> wLst { get; set; }
    }
}