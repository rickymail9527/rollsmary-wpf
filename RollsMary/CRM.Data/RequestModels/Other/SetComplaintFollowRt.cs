using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Other {
    [DataContract]
    public class SetComplaintFollowRt: BaseListRt {
        [DataMember]
        public List<GetComplaintFollowResult> pLst { get; set; }        

    }
}