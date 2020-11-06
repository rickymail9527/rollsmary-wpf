using RollsMary.Share.Models;
using System.Runtime.Serialization;
using Newtonsoft.Json;
using System.ComponentModel.DataAnnotations;

namespace RollsMary.WebAPI.SC.Models.RequestModel
{
    [DataContract]
    public class SC_CheckExpenseRt : BaseRt {
        [Required]
        [JsonProperty(PropertyName = "request_id")]
        public long wRequestId { get; set; }
    }
}