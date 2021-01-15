using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {

    [DataContract]
    public class GetBPlayIOURowIDRt : BaseRt {

        [DataMember]
        public string pGuid { get; set; }

    }
}