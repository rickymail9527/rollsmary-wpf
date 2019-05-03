using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class SetHotelRoomRt : BaseListRt {
        [DataMember]
        public List<SetHotelRoomResult> pLst { get; set; }

    }
}