using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetCRMDBLookupRt : BaseListRt {
        [DataMember]
        public string pLang { get; set; }
    }
}
