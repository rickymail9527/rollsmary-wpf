using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetCheckAgentCreditExpiryDateRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        
    }
}