using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetChipTranInterestRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pUserLineGrp { get; set; }
    }
}