using CRM.Data.DataContext.MarketingDataContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetBookingRoomByBookingRidRp : BaseRp {
        [DataMember]
        public GetBookingRoomByBookingRidResult wLst { get; set; }
    }
}