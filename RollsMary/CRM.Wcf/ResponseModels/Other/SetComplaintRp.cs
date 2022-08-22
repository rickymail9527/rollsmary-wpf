using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class SetComplaintRp : BaseListRp {
        [DataMember]
        public List<SetComplaintResult> wLst { get; set; }
    }
}