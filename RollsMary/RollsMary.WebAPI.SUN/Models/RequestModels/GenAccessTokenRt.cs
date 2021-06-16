using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class GenAccessTokenRt : BaseRt
    {

        [DataMember]
        public string pParam { get; set; }
    }
}