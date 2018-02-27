using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {

    [DataContract]
    public class GetMUsr_ById_ShareRt : BaseListRt {
        [DataMember]
        public Int64 pRowId { get; set; }
    }
}
