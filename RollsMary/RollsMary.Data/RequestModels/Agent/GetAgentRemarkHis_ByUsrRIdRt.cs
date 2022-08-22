using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentRemarkHis_ByUsrRIDRt : BaseListRt {

        [DataMember]
        public long pUpdByRid { get; set; }
    }
}