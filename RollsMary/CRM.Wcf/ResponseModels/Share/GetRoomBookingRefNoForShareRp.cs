using CRM.Data.DataContext.ShareContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Share {

    [DataContract]
    public class GetRoomBookingRefNoForShareRp : BaseListRp {

        [DataMember]
        public List<GetRoomBookingRefNoForShareResult> wLst { get; set; }
    }
}