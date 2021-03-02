using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControl_MthInterestByCompRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
    }
}