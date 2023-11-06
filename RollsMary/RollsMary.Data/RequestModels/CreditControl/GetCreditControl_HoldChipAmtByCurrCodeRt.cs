using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControl_HoldChipAmtByCurrCodeRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        
    }
}