using System.ComponentModel.DataAnnotations;
using System.Runtime.Serialization;
using Newtonsoft.Json;
using RollsMary.Share.Models;

namespace RollsMary.WebAPI.SC.Models.RequestModel {
    [DataContract]
    public class SUNPOS_CheckExpenseRt : BaseRt {
        [Required]
        [JsonProperty(PropertyName = "request_id")]
        public long wRequestId { get; set; }
    }
}