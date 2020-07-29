using System.ComponentModel.DataAnnotations;
using System.Runtime.Serialization;
using Newtonsoft.Json;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    [DataContract]
    public class SUNPOS_CheckAgentPointRt : BaseRt {
        [Required]
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }
    }
}