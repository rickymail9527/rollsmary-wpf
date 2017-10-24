using CRM.Data.DataContext.MasterDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetBookingFerryRp : BaseListRp {
        [DataMember]
        public List<GetBookingFerry_MasterResult> wLst { get; set; }
    }

}