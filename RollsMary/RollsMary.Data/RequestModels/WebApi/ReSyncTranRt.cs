using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class ReSyncTranRt : BaseListRt {

        [DataMember]
        public DateTime? pFromDt { get; set; }

        [DataMember]
        public DateTime? pToDt { get; set; }

        [DataMember]
        public string pASCId { get; set; }

        [DataMember]
        public string pTransType { get; set; }
    }
}
