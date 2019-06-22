using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetPersonTravelDocRp : BaseRp {
        [DataMember]
        public List<SetPersonTravelDocResult> wLst { get; set; }
    }
}