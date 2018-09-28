using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetPassengerDuplicateValuesRp : BaseRp {

        [DataMember]
        public List<GetPassengerDuplicateValuesResult> wLst { get; set; }
    }
}