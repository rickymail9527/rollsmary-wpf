using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetAgentSummary_ByAgentCodeRt : BaseListRt {

        [DataMember]
        public string pAgentCode { get; set; }

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMonth { get; set; }

        [DataMember]
        public string pCardCodeIn { get; set; }

        [DataMember]
        public string pShowCommDrink { get; set; }

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pCurrCode { get; set; }

        //[DataMember]
        //public char? pShowPlaceInfo { get; set; }
    }
}