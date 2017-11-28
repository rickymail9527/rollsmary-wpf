using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Agent {
    [DataContract]
    public class ActionAccountRelationshipsAnalysisRt : BaseRt {
        [DataMember]
        public ActionAccountRelationshipsAnalysisSubRt pResult { get; set; }
    }
}
