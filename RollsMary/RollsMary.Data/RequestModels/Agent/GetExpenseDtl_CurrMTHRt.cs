using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    
    [DataContract]
    public class GetExpenseDtl_CurrMTHRt : BaseRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string @pIsTelbRolling { get; set; }

        [DataMember]
        public int pDrinkGrp { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}
