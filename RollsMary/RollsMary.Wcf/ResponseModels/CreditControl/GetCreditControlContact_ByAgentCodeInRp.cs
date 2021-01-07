using RollsMary.Data.DataContext.CreditControlContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CreditControl {

    [DataContract]
    public class GetCreditControlContact_ByAgentCodeInRp : BaseListRp {

        [DataMember]
        public GetCreditControlContact_ByAgentCodeInResult wLst { get; set; }
    }
}