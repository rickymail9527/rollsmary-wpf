using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetVersionRt : BaseRt {
        [DataMember]
        public string pVersion { get; set; }
        [DataMember]
        public string pType { get; set; }
    }
}