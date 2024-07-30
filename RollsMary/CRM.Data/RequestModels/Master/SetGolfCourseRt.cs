using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetGolfCourseRt : BaseListRt {

        [DataMember]
        public List<SetGolfCourseResult> pLst { get; set; }


    }
}
