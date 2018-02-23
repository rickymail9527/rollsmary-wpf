using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {

    [DataContract]
    public class GetAgentSummaryCredit_UpLvl_Dtl_ByCurrCodeRt : BaseRt {    
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pIsUpAgent { get; set; }        
        [DataMember]
        public string pCurrCode { get; set; }
    }
}