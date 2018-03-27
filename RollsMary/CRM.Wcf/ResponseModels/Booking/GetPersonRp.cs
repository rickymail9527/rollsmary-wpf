using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetPersonRp : BaseListRp {

        [DataMember]
        public List<GetPerson_BookingResult> wLst { get; set; }
    }
}