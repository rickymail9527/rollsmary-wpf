using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Web;

namespace IM.WebAPI.RequestModels {
    [DataContract]
    public class SetXmppLogRt : BaseRt {
        [DataMember]
        public string pContent { get; set; }
    }
}