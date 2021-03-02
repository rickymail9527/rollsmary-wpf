using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_GetAgent_ExistRt {

        [DataMember]
        public string agentcode { get; set; }

    }
}