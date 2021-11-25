using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class SetProcessLimoRt : BaseRt {

        [JsonProperty(PropertyName = "contactName")]
        public string ContactName { get; set; }
        [JsonProperty(PropertyName = "gender")]
        public string Gender { get; set; }
        [JsonProperty(PropertyName = "json")]
        public List<SetSupremeLimo> Data { get; set; }
        [JsonProperty(PropertyName = "dtlJson")]
        public List<SetSupremeLimoDtl> DtlData { get; set; }
       
    }

    public class SetProcessLimoApiRt : BaseReq {

        [JsonProperty(PropertyName = "contactName")]
        public string ContactName { get; set; }
        [JsonProperty(PropertyName = "gender")]
        public string Gender { get; set; }
        [JsonProperty(PropertyName = "json")]
        public List<SetSupremeLimo> Data { get; set; }
        [JsonProperty(PropertyName = "dtlJson")]
        public List<SetSupremeLimoDtl> DtlData { get; set; }
    }


    public class SetSupremeLimo {
        public long RowID { get; set; }
        public string RefNo { get; set; }
        public string AgentCodeIn { get; set; }
        public string DialCode { get; set; }
        public string Tel { get; set; }
        public string ReqAgentCodeIn { get; set; }
        public DateTime CrtTimestamp { get; set; }
        public DateTime BookingDT { get; set; }
        public int PassengerNum { get; set; }
        public string Remark { get; set; }
        public string RecStatus { get; set; }
        public long OrderRid { get; set; }
        public DateTime UpdDT { get; set; }
    }

    public class SetSupremeLimoDtl {
        public long RowID { get; set; }
        public long LimoRid { get; set; }
        public int SeqNo { get; set; }
        public string PointName { get; set; }
        public decimal Latitude { get; set; }
        public decimal Longitude { get; set; }
        public DateTime CrtTimestamp { get; set; }
        public DateTime UpdDT { get; set; }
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



