using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetServiceCounterLogLstRp : BaseRp {
        [DataMember]
        public List<GetServiceCounterLogLstResult> wLst { get; set; }
    }
}