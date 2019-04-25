using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.SCM.Models.RequestModels.V3 {
    public class SetTelebetRequestAccountRt {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime CrtTimestamp { get; set; }
        [JsonProperty(PropertyName = "firstName")]
        public string FirstName { get; set; }
        [JsonProperty(PropertyName = "lastName")]
        public string LastName { get; set; }
        [JsonProperty(PropertyName = "telbDisplayName")]
        public string TelbDisplayName { get; set; }
        [JsonProperty(PropertyName = "telbDialCode")]
        public string TelbDialCode { get; set; }
        [JsonProperty(PropertyName = "telbTel")]
        public string TelbTel { get; set; }
        [JsonProperty(PropertyName = "ratio")]
        public decimal Ratio { get; set; }
        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }
        [JsonProperty(PropertyName = "creditAmount")]
        public decimal CreditAmount { get; set; }
        [JsonProperty(PropertyName = "isReadyRemittance")]
        public string IsReadyRemittance { get; set; }
        [JsonProperty(PropertyName = "contactIM")]
        public string ContactIM { get; set; }
        [JsonProperty(PropertyName = "ivrPwd")]
        public string IVRPwd { get; set; }
        [JsonProperty(PropertyName = "telbPwd")]
        public string TelbPwd { get; set; }
        [JsonProperty(PropertyName = "approvedStatus")]
        public string ApprovedStatus { get; set; }
        [JsonProperty(PropertyName = "worldCheckStatus")]
        public string WorldCheckStatus { get; set; }
        [JsonProperty(PropertyName = "recStatus")]
        public string RecStatus { get; set; }
        [JsonProperty(PropertyName = "address")]
        public string Address { get; set; }
        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }
        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }
        [JsonProperty(PropertyName = "updDT")]
        public DateTime UpdDT { get; set; }
        [JsonProperty(PropertyName = "recordState")]
        public string RecordState { get; set; }
        [JsonProperty(PropertyName = "frontImageByte")]
        public byte[] FrontImageByte { get; set; }
        [JsonProperty(PropertyName = "backImageByte")]
        public byte[] BackImageByte { get; set; }
        public byte[] FrontImageByteM { get; set; }
        public byte[] FrontImageByteS { get; set; }
        public byte[] BackImageByteM { get; set; }
        public byte[] BackImageByteS { get; set; }
    }
}