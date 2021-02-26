using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetTenMessageByMessageIdRt : BaseRt {


        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "messageId")]
        public string pMessageId { get; set; }

        [JsonProperty(PropertyName = "smsType")]
        public string pSMSType { get; set; }


    }



    public class GetTenMessageByMessageIdRp {

        private List<GetTenMessageByMessageIdModel> _LatestLst = new List<GetTenMessageByMessageIdModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetTenMessageByMessageIdModel> Lst { get { return _LatestLst; } set { _LatestLst = value; } }
    }

    public class GetTenMessageByMessageIdModel {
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