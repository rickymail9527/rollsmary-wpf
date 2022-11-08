using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetProcessTelebetRollingSettleRt : BaseRt {
        [DataMember]
        public DateTime pDate { get; set; }

        [DataMember]
        public long? pUpdateUserRid { get; set; }
    }
}
