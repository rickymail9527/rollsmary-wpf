using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetHotelRoomPricingRp : BaseListRp {
        [DataMember]
        public List<SetHotelRoomPricingResult> wLst { get; set; }
    }
}