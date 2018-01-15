using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetRoomBookingRefNoByRidRp : BaseListRp {

        [DataMember]
        public List<GetRoomBookingRefNoByRidResult> wLst { get; set; }
    }
}