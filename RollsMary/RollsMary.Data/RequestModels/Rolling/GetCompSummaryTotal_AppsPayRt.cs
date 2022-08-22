using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetCompSummaryTotal_AppsPayRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }


        [DataMember]
        public string pCageCodeIn { get; set; }

    }
}