using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class ActionPassengerDetailsRt : BaseRt {
        [DataMember]
        public ActionPassengerResult pResult { get; set; }

         [DataMember]
        public string pBookingType { get; set; }
    }
}
