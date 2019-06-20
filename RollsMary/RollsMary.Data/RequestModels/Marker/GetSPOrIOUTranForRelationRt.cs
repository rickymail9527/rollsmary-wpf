using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetSPOrIOUTranForRelationRt : BaseListRt {

        [DataMember]
        public string pRefNo { get; set; }

        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public char? pStatus { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pMode { get; set; }

        [DataMember]
        public string pTranType { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}