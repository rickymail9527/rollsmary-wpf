using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetVLineSyncLogRt : BaseListRt {

        [DataMember]
        public string pFailOnly { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }
    }
}