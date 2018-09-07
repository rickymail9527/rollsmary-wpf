using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Agent {
    [DataContract]
    public class GetExpTran_DtlRt : BaseListRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCardCodeIn { get; set; }

        [DataMember]
        public string pExpGroup { get; set; }

        [DataMember]
        public string pExpType { get; set; }

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pExcludePrePayCard { get; set; }

        [DataMember]
        public string pLocationGrp { get; set; }
        [DataMember]
        public int? pCompNo { get; set; }
        [DataMember]
        public string pCurCode { get; set; }
    }
}
