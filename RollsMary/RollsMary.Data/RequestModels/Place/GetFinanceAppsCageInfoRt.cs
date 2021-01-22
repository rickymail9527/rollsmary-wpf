using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetFinanceAppsCageInfoRt : BaseListRt {
        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pCageName { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pLang { get; set; }

    }
}
