using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetDocumentRp : BaseRp {

        [DataMember]
        public List<SetDocumentResult> wLst { get; set; }
    }
}