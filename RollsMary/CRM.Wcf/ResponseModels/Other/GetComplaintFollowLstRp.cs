using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;
namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetComplaintFollowLstRp : BaseListRp {
        [DataMember]
        public List<GetComplaintFollowLstResult> wLst { get; set; }
    }
}