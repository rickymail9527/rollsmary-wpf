using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V4 {
    public class SetGunnerTypeRt {
        [JsonProperty(PropertyName = "admissionId")]
        public long pAdmissionID { get; set; }

        [JsonProperty(PropertyName = "isSCGunner")]
        public char pIsSCGunner { get; set; }
    }
}