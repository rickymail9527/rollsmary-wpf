using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetRoomBookingDetails_ShareRp : BaseListRp {

        [DataMember]
        public List<GetRoomBookingDetails_ShareResult> wLst { get; set; }
    }
}