using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class CheckSettleItemFinishRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}