using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    public class GetPersonTravelDocListRp : BaseListRp {
        [DataMember]
        public List<GetPersonTravelDocListResult> wLst { get; set; }
    }
}