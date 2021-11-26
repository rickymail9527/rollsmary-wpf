using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class SetProcessLimoRt : BaseRt {

        [JsonProperty(PropertyName = "json")]
        public List<SetSupremeLimo> Data { get; set; }
        [JsonProperty(PropertyName = "dtlJson")]
        public List<SetSupremeLimoDtl> DtlData { get; set; }

    }

    public class SetProcessLimoApiRt : BaseReq {

        [JsonProperty(PropertyName = "json")]
        public List<SetSupremeLimo> Data { get; set; }
        [JsonProperty(PropertyName = "dtlJson")]
        public List<SetSupremeLimoDtl> DtlData { get; set; }
    }


    public class SetSupremeLimo {

        [JsonProperty(PropertyName = "refNo")]
        public string RefNo { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "reqAgentCodeIn")]
        public string ReqAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "bookingDT")]
        public DateTime BookingDT { get; set; }

        [JsonProperty(PropertyName = "passengerNum")]
        public int PassengerNum { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string Remark { get; set; }

        [JsonProperty(PropertyName = "recStatus")]
        public string RecStatus { get; set; }

        [JsonProperty(PropertyName = "orderRid")]
        public long OrderRid { get; set; }

        [JsonProperty(PropertyName = "contactName")]
        public string ContactName { get; set; }

        [JsonProperty(PropertyName = "gender")]
        public string Gender { get; set; }



    }

    public class SetSupremeLimoDtl {
        [JsonProperty(PropertyName = "limoRid")]
        public long LimoRid { get; set; }
        [JsonProperty(PropertyName = "seqNo")]
        public int SeqNo { get; set; }
        [JsonProperty(PropertyName = "pointName")]
        public string PointName { get; set; }
        [JsonProperty(PropertyName = "latitude")]
        public decimal Latitude { get; set; }
        [JsonProperty(PropertyName = "longitude")]
        public decimal Longitude { get; set; }

    }

    public class SetProcessLimoRp : BaseReponseModel {
        private List<SetProcessLimoModel> _Lst = new List<SetProcessLimoModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<SetProcessLimoModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class SetProcessLimoModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }
    }

    public class SetProcessLimoResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<SetProcessLimoModel> Result { get; set; }
    }

}



