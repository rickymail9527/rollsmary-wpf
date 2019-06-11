using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetPitRequestDtlRt : BaseListRt {

        [DataMember]
        public long pPitTranRequestRID { get; set; }
        
    }
}