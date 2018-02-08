using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    public class GetBookingVisaRp : BaseListRp {
        [DataMember]
        public List<GetBookingVisa_MasterResult> wLst { get; set; }
    }
}