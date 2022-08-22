using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetLatestAndUnreadSMSRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        //[JsonProperty(PropertyName = "startDate")]
        //public DateTime pStartDate { get; set; }

        //[JsonProperty(PropertyName = "endDate")]
        //public DateTime pEndDate { get; set; }

        //[JsonProperty(PropertyName = "top")]
        //public int pTop { get; set; }


        //public GetLatestAndUnreadSMSRt() {
        //    this.pStartDate = DateTime.MinValue;
        //    this.pEndDate = DateTime.MaxValue;
        //    this.pTop = 50;
        //}
    }



    public class GetLatestAndUnreadSMSRp {
        private List<LatestAndUnreadSMSModel> _UnreadLst = new List<LatestAndUnreadSMSModel>();

        private List<LatestAndUnreadSMSModel> _LatestLst = new List<LatestAndUnreadSMSModel>();

        [JsonProperty(PropertyName = "unreadList")]
        public List<LatestAndUnreadSMSModel> UnreadLst { get { return _UnreadLst; } set { _UnreadLst = value; } }


        [JsonProperty(PropertyName = "latestList")]
        public List<LatestAndUnreadSMSModel> LatestLst { get { return _LatestLst; } set { _LatestLst = value; } }
    }

    public class LatestAndUnreadSMSModel {
        [JsonProperty(PropertyName = "tel")]
        public string wTel { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "msg")]
        public string wMessage { get; set; }

        [JsonProperty(PropertyName = "messageId")]
        public long wMessageId { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? wSendDateTime { get; set; }

        [JsonProperty(PropertyName = "smsType")]
        public string wSMSType { get; set; }

        [JsonProperty(PropertyName = "smsTypeTitle")]
        public string wDesc { get; set; }

        [JsonProperty(PropertyName = "isReaded")]
        public string IsReaded { get; set; }

    }

}