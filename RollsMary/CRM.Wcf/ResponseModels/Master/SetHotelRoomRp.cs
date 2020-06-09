using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {
    [DataContract]
    public class SetHotelRoomRp : BaseRp {
        [DataMember]
        public List<SetHotelRoomResult> wLst { get; set; }
    }
}