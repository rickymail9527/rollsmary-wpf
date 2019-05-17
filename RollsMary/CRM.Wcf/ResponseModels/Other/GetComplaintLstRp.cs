using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class GetComplaintLstRp : BaseListRp {

        [DataMember]
        public List<GetComplaintLstResult> wLst { get; set; }
    }
}