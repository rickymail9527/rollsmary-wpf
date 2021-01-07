using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetByGUIDRt : BaseRt {

        [DataMember]
        public string pGuid { get; set; }
    }
}