using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetTravelPackageList_ShareRt : BaseRt {
        [DataMember]
        public char pStatus { get; set; }
    }
}