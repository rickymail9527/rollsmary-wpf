using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Marketing {
    [DataContract]
    public class GetAgentPreferenceRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; } = 0;
    }
}
