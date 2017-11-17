using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetCasinoByPersonRp : BaseListRp {

        [DataMember]
        public List<GetCasinoByPersonResult> wLst { get; set; }
    }
}