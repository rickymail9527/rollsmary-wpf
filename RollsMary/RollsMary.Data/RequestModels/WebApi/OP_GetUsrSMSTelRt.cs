using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class OP_GetUsrSMSTelRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public long? pCustomerRid { get; set; }

        [DataMember]
        public string pType { get; set; }
    
        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pSMSType { get; set; }
    }
}