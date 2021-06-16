using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAllSMSByCompNoRt : BaseRt {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }


        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "startDate")]
        public DateTime pStartDate { get; set; }

        [JsonProperty(PropertyName = "endDate")]
        public DateTime pEndDate { get; set; }

        [JsonProperty(PropertyName = "top")]
        public int pTop { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        public GetAllSMSByCompNoRt() {
            this.pStartDate = DateTime.MinValue;
            this.pEndDate = DateTime.MaxValue;
            this.pTop = 50;
        }
    }



    public class GetAllSMSByCompNoRp {
        private List<AllSMSByCompNoModel> _Lst = new List<AllSMSByCompNoModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AllSMSByCompNoModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class AllSMSByCompNoModel {

        [JsonProperty(PropertyName = "smsType")]
        public string wSMSType { get; set; }

        [JsonProperty(PropertyName = "smsTypeTitle")]
        public string wDesc { get; set; }

        //[JsonProperty(PropertyName = "smsGrp")]
        //public string wSMSGrp { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime? wSendDateTime { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "messageId")]
        public long wMessageId { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "msg")]
        public string wMessage { get; set; }

        [JsonProperty(PropertyName = "isReaded")]
        public string wIsReaded { get; set; }
    }
}