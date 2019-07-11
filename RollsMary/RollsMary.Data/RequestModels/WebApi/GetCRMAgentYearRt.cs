using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetCRMAgentYearRt : BaseListRt {

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pFYearMth { get; set; }

        [DataMember]
        public string pTYearMth { get; set; }
    }
}