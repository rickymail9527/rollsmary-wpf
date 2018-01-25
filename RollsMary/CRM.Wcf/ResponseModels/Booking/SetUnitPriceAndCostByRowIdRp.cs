using CRM.Data.DataContext.BookingDataContext;
using CRM.Wcf.ResponseModels;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class SetUnitPriceAndCostByRowIdRp : BaseListRp {
        [DataMember]
        public List<SetUnitPriceAndCostByRowIdResult> wLst { get; set; }
    }
}