using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetEventRt : BaseListRt {
        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public long? pDeptRid { get; set; }

        [DataMember]
        public DateTime? pEventDate { get; set; }

        [DataMember]
        public string pStatus { get; set; }

    }
}
