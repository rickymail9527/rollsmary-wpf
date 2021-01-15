using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetCompSummaryTotalRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }


        [DataMember]
        public string pCageCodeIn { get; set; }


        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}