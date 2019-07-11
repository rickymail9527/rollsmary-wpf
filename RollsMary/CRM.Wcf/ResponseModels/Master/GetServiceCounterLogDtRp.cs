using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetServiceCounterLogDtRp : BaseListRp {
        [DataMember]
        public List<GetCounterLogLstResult> wLst { get; set; }
    }
}