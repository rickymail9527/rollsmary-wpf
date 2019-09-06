using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels {

    [DataContract]
    public class GenAccessTokenRt : BaseRt {

        [DataMember]
        public string pParam { get; set; }
    }
}