using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetChipIntTmpCountRt : BaseListRt {

        [DataMember]
        public string pYear { get; set; }

        [DataMember]
        public string pMonth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
    }
}