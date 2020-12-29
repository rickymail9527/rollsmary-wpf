using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OpCentralDb {
    [DataContract]
    public class GetAppsRegistrationInfoByAppsIDRt : BaseRt {
        [DataMember]
        public string pAppsID { get; set; }
    }
}
