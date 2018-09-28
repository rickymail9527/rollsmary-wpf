using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetPrivatePlaneRouteDtlLstRp : BaseRp {

        [DataMember]
        public List<GetPrivatePlaneRouteDtlLstResult> wLst { get; set; }
    }
}