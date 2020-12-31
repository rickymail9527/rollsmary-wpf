using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Report {

    [DataContract]
    public class GetRoveDtlListRt : BaseListRt {

        [DataMember]
        public string pTranNo { get; set; }
        
    }
}