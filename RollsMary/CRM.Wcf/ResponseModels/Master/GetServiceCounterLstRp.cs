using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetServiceCounterLstRp : BaseRp {
        [DataMember]
        public List<GetServiceCounterLstResult> wLst { get; set; }
    }
}