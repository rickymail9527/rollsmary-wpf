using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class SetPierRp : BaseListRp {

        [DataMember]
        public List<SetPierResult> wLst { get; set; }
    }
}