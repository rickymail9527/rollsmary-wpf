using CRM.Data.DataContext.MarketingDataContext;
using System.Runtime.Serialization;

namespace CRM.Wcf.ResponseModels.Marketing {
    [DataContract]
    public class GetRoomBookingRefNoForMarketingRp : BaseRp {
        [DataMember]
        public GetRoomBookingRefNoForMarketingResult wLst { get; set; }
    }
}