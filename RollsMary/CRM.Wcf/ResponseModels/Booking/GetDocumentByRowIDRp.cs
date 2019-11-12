using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetDocumentByRowIDRp : BaseRp {

        [DataMember]
        public List<GetDocumentByRowIDResult> wLst { get; set; }
    }
}