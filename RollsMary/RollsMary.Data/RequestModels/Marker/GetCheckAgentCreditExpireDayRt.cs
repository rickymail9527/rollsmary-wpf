using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetCheckAgentCreditExpireDayRt : BaseRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }
        
    }
}