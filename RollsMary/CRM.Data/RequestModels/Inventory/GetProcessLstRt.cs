using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Inventory {
    [DataContract]
    public class GetProcessLstRt : BaseRt {
        [DataMember]
        public string pScopeType { get; set; }

        [DataMember]
        public string pProcessType { get; set; }
    }
}
