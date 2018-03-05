using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetMUsr_ByIdRt : BaseListRt {
        [DataMember]
        public Int64 pRowId { get; set; }
    }
}
