using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetSettleLocationPeriodRt : BaseListRt {

        [DataMember]
        public string pUserLineGrp { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}