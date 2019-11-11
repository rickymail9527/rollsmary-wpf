using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetIOUBonusWorkListRt : BaseListRt {

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public int pNormalMDay { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pConditionType { get; set; }

        [DataMember]
        public string pIOURefNos { get; set; }
    }
}