using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class GetCompByUserRidRp : BaseListRp {

        [DataMember]
        public List<GetCompByUserRidResult> wLst { get; set; }
    }
}