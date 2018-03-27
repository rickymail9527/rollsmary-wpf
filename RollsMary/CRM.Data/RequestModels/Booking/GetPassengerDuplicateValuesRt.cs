using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetPassengerDuplicateValuesRt : BaseListRt {
        [DataMember]
        public long pPassengerRid { get; set; }
        [DataMember]
        public string pBookingType { get; set; }
        [DataMember]
        public string pColumnName { get; set; }
        [DataMember]
        public string pValue { get; set; }
    }
}