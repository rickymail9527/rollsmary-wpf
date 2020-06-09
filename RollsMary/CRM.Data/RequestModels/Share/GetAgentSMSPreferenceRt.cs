using RollsMary.Share.Models;
using System.Runtime.Serialization;
namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetAgentSMSPreferenceRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pSmsType { get; set; }
    }

}
