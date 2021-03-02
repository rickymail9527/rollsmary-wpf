using CRM.Data.DataContext.OtherDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Other {
    [DataContract]
    public class GetAdviceRp : BaseListRp {
        [DataMember]
        public List<GetAdviceResult> wLst { get; set; }
    }
}