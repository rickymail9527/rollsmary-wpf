using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GenBaseAccessTokenRt : BaseRt {
        [DataMember]
        public string pParam { get; set; }
    }
}
