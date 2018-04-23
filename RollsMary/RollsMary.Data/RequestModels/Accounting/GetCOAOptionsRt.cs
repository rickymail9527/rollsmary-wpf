using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class GetCOAOptionsRt : BaseRt {
        [DataMember]
        public string pYearMth { get; set; }
    }
}
