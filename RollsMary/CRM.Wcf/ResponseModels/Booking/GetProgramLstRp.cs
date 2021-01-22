using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {
    [DataContract]
    public class GetProgramLstRp : BaseRp {
        [DataMember]
        public List<GetProgramLstResult> wLst { get; set; }
    }
}