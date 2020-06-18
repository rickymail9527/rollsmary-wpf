using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetTravelPackageListRt : BaseRt {
        [DataMember]
        public char pStatus { get; set; }
    }
}