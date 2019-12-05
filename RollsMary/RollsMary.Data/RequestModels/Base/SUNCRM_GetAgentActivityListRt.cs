using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SUNCRM_GetAgentActivityListRt {
        [DataMember]
        public string pSearchKey { get; set; }

        [DataMember]
        public int pPageSize { get; set; }

        [DataMember]
        public int pPageNum { get; set; }

    }
}