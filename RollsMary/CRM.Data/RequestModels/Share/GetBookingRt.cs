using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetBookingRt : BaseRt {
        [DataMember]
        public long pBookingRid { get; set; }
    }
}

