using CRM.Data.DataContext.MasterDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Master {

    [DataContract]
    public class GetRoomBookingDetailsRp : BaseListRp {

        [DataMember]
        public List<GetRoomBookingDetails_MasterResult> wLst { get; set; }
    }
}