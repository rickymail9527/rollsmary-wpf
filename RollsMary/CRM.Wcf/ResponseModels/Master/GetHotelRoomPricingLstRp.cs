using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class GetHotelRoomPricingLstRp : BaseRp {
        [DataMember]
        public List<GetHotelRoomPricingLstResult> wLst { get; set; }
    }
}