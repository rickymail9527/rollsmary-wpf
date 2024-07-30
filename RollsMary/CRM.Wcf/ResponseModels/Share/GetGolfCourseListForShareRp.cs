using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {
    public class GetGolfCourseListForShareRp : BaseListRp {
        [DataMember]
        public List<GetGolfCourseListForShareResult> wLst { get; set; }
    }
}
