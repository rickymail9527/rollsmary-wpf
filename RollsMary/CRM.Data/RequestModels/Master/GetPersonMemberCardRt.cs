using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class GetPersonMemberCardRt : BaseListRt
    {
        [DataMember]
        public char @pwStatus { get; set; }

        [DataMember]
        public Int64 @pwPersonId { get; set; }

    }

}
