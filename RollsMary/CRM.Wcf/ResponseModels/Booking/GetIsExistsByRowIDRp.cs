using CRM.Data.DataContext.BookingDataContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Booking {

    [DataContract]
    public class GetIsExistsByRowIDRp : BaseListRp {

        [DataMember]
        public List<GetIsExistsByRowIDResult> wLst { get; set; }
    }
}