using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCRMPayMethodHistoryRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public DateTime? pFDate { get; set; }

        [DataMember]
        public DateTime? pTDate { get; set; }
    }
}