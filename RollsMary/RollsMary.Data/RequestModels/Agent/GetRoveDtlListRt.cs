using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetRoveDtlListRt : BaseListRt {

        [DataMember]
        public string pTranNo { get; set; }
        
    }
}