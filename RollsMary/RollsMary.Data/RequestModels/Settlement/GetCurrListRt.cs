using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetCurrListRt : BaseListRt {

        [DataMember]
        public string pCurrCode { get; set; }

        [DataMember]
        public string pToCurrCode { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}