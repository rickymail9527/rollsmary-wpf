using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class GetLatestCurrentRt : BaseListRt {
        [DataMember]
        public string pYearMth { get; set; }
    }
}
