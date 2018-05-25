using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetVLineRollingTranDtlRt : BaseListRt {

        [DataMember]
        public string pTranNo { get; set; }

        [DataMember]
        public DateTime? pFromDate { get; set; }

        [DataMember]
        public DateTime? pToDate { get; set; }
    }
}