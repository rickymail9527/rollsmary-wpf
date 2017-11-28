using CRM.Data.DataContext.MasterDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingLeadingRp : BaseListRp {

        [DataMember]
        public List<GetBookingLeading_MasterResult> wLst { get; set; }
    }
}
