using System.ComponentModel.DataAnnotations;
using System.Runtime.Serialization;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    [DataContract]
    public class SUNPOS_CheckAgentPointRt {
        [Required]
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }
    }
}