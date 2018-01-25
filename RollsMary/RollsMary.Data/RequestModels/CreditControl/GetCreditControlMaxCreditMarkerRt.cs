using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlMaxCreditMarkerRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        
    }
}