using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetRoomBookingRefNoForMarketingRt : BaseRt {
        [DataMember]
        public long pBookingRid { get; set; }
    }
}
