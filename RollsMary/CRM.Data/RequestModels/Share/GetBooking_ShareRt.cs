using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetBooking_ShareRt : BaseRt {
        [DataMember]
        public long pBookingRid { get; set; }
    }
}

