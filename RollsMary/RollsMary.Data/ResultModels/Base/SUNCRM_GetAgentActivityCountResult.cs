using System.Runtime.Serialization;

namespace RollsMary.Data.ResultModels.Base {
    public class SUNCRM_GetAgentActivityCountResult {
        [DataMember]
        public int InProgressTotal { get; set; }

        [DataMember]
        public int Total { get; set; }

        [DataMember]
        public string SearchKey { get; set; }
    }
}