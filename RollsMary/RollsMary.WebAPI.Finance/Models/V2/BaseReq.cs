using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using Newtonsoft.Json;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    // this is the BaseRequest for calling DotNetCore APIs
    public class BaseReq {
        [JsonProperty(PropertyName = "baseRequest")]
        public BaseRequestModel BaseRequest { get; set; }

        //public BaseReq() {
        //    this.BaseRequest = new BaseRequestModel();
        //    this.BaseRequest.MacAddress = "MacAddress";
        //    this.BaseRequest.IpAddr = "IpAddr";
        //    this.BaseRequest.Datetime = DateTime.Now;
        //    this.BaseRequest.UpdBy = 0;
        //    this.BaseRequest.LastUpdDt = null;
        //    this.BaseRequest.AppType = "";
        //}
    }

    public class BaseRequestModel {

        [JsonProperty(PropertyName = "macAddress")]
        public string MacAddress { get; set; }

        [JsonProperty(PropertyName = "ipAddr")]
        public string IpAddr { get; set; }

        [JsonProperty(PropertyName = "datetime")]
        public DateTime Datetime { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }

        [JsonProperty(PropertyName = "lastUpdDt")]
        public DateTime? LastUpdDt { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string AppType { get; set; }
    }

   
}