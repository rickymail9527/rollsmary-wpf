using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    public class GetCheckInServiceRp : BaseListRp {
        [DataMember]
        public List<GetCheckInService_MasterResult> wLst { get; set; }
    }
}