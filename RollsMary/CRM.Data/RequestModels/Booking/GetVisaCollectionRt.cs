using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
  public  class GetVisaCollectionRt : BaseListRt {
        [DataMember]
        public long pwBookingRid { get; set; }
    }
}
