using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControl_AllIOUTraceRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pDnAgentCodeIn { get; set; }

        [DataMember]
        public string pShow2ndShareIOU { get; set; }

        [DataMember]
        public DateTime? pStartDateTime { get; set; }

        [DataMember]
        public string pIncludeTraceType { get; set; }
    }
}