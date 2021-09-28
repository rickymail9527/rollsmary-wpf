using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class GetUsers_ByDeptRp : BaseListRp {

        [DataMember]
        public List<GetUsers_ByDeptResult> wLst { get; set; }
    }
}