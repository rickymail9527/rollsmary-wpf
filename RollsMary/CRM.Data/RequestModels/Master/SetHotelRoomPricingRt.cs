using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetHotelRoomPricingRt : BaseListRt {

        [DataMember]
        public List<SetHotelRoomPricingResult> pLst { get; set; }

    }
}