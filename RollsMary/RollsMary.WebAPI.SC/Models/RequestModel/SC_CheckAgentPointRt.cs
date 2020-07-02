using RollsMary.Share.Models;
using System.Runtime.Serialization;
using Newtonsoft.Json;
using System.ComponentModel.DataAnnotations;

namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    [DataContract]
    public class SC_CheckAgentPointRt : BaseRt {
        [Required]
        [JsonProperty(PropertyName = "agent_codein")]
        public string wAgentCodeIn { get; set; }
    }
}