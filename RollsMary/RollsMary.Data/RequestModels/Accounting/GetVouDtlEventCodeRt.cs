using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Accounting {
    [DataContract]
    public class GetVouDtlEventCodeRt:BaseRt {
        [DataMember]
        public string pEventCode { get; set; }
    }
}
