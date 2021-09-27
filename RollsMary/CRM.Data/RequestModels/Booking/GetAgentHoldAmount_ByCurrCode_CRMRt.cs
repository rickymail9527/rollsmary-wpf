using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {
    [DataContract]
    public class GetAgentHoldAmount_ByCurrCode_CRMRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }


        [DataMember]
        public string pCurrCode { get; set; }
    }
}
