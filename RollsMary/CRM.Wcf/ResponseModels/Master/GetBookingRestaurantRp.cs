using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetBookingRestaurantRp : BaseListRp {
        [DataMember]
        public List<GetBookingRestaurant_MasterResult> wLst { get; set; }
    }
}