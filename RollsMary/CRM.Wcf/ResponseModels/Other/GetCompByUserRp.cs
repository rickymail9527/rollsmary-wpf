using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class GetCompByUserRp : BaseListRp {

        [DataMember]
        public List<GetCompByUser_OtherResult> wLst { get; set; }
    }
}