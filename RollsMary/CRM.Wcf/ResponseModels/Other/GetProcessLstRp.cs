using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {

    [DataContract]
    public class GetProcessLstRp : BaseListRp {

        [DataMember]
        public List<GetProcessLst_OtherResult> wLst { get; set; }
    }
}