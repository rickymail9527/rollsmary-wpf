using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetGolfCourseRp : BaseListRp
    {

        [DataMember]
        public List<GetGolfCourseResult> wLst { get; set; }
    }
}
