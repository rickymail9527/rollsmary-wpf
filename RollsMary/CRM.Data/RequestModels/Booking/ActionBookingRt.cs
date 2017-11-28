using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class ActionBookingRt : BaseRt {
        [DataMember]
        public ActionBookingSubRt pResult { get; set; }       
    }
}