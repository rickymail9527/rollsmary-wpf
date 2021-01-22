using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetInterestRateRt : BaseListRt {

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}