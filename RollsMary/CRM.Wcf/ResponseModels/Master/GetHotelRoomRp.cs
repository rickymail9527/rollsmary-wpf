using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetHotelRoomRp : BaseListRp {

        [DataMember]
        public List<GetHotelRoom_MasterResult> wLst { get; set; }
    }
}