using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class GetComplaintFollowRp : BaseListRp {

        [DataMember]
        public List<GetComplaintFollowResult> wLst { get; set; }
    }
}