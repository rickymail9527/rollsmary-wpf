using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetUpdateFerryHelicopterTicketsCostRt : BaseListRt {
        [DataMember]
        public string pTicketType { get; set; }

        [DataMember]
        public DateTime? pStartDate { get; set; }

        [DataMember]
        public DateTime? pEndDate { get; set; }

        [DataMember]
        public string pRoute { get; set; }

        [DataMember]
        public string pClassCd { get; set; }

        [DataMember]
        public char? pStatus { get; set; }
    }
}
