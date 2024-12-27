using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.UpdateClient {
    [DataContract]
    public class GetProcessTokenRp : BaseRp {
        [DataMember]
        public DateTimeOffset wDBSysDateTime { get; set; }
        [DataMember]
        public string wProcessToken { get; set; }
    }
}
