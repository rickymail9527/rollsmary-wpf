using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {
    [DataContract]
    public class GetIOUTranOALstRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public DateTime? pLastOfflineDateTime { get; set; }
    }
}
