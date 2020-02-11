using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class GetComplaintRp : BaseListRp {

        [DataMember]
        public List<GetComplaintResult> wLst { get; set; }
    }
}