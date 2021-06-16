using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetInterestRateRt : BaseListRt {

        [DataMember]
        public string pUserLineGrp { get; set; }
    }
}