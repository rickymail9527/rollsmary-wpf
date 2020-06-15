using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    [DataContract]
    public class GetDeptFollowUserRp : BaseRp {
        [DataMember]
        public List<GetDeptFollowUserResult> wLst { get; set; }
    }
}