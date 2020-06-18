using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetHotelRequestNoRt : BaseRt {
        [DataMember]
        public long pHotelRequestRid { get; set; }

        [DataMember]
        public long pHotelRequestDtlRid { get; set; }
    }
}
