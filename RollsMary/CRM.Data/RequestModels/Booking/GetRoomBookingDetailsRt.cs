using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetRoomBookingDetailsRt : BaseRt {
        [DataMember]
        public long? pBookingRid { get; set; }

        [DataMember]
        public long? pRoomBookingRID { get; set; }

        [DataMember]
        public long? pCounterRid { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}