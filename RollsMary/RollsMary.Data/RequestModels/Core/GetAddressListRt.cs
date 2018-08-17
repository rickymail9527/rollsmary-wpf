using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetAddressListRt : BaseRt {

        [DataMember]
        public int pLevel { get; set; }
        [DataMember]
        public string pCountryCode { get; set; }
        [DataMember]
        public string pRefCode { get; set; }
    }
}
