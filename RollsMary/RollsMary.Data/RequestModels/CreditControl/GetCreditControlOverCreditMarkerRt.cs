using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.CreditControl {

    [DataContract]
    public class GetCreditControlOverCreditMarkerRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        
    }
}