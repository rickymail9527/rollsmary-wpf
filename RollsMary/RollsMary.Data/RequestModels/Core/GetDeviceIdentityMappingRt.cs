using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetDeviceIdentityMappingRt : BaseRt {

        [DataMember]
        public string pDeviceID { get; set; }
    }
}