using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControl_FreezeRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char pShowSubsidiary { get; set; }
        [DataMember]
        public char pShowType { get; set; }

        // Y = 比人凍 N = 凍人地
        [DataMember]
        public char pIsFreezed { get; set; }
    }
}