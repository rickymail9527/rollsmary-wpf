using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class SetHotelRoomRp : BaseListRp {
        [DataMember]
        public List<SetHotelRoomResult> wLst { get; set; }
    }
}