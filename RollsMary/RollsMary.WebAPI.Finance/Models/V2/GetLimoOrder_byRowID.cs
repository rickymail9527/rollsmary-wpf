using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class GetLimoOrder_ByRowIDRt : BaseRt {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

    }

    public class GetLimoOrder_ByRowIDApiRt : BaseReq {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

    }

    public class GetLimoOrder_ByRowIDRp : BaseReponseModel {
        private List<GetLimoOrder_ByRowIDModel> _Lst = new List<GetLimoOrder_ByRowIDModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetLimoOrder_ByRowIDModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class GetLimoOrder_ByRowIDModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "refNo")]
        public string RefNo { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "cName")]
        public string CName { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCodeDisplay { get; set; }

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

        [JsonProperty(PropertyName = "limoDetails")]
        public List<LimoDetail> LimoDetails { get; set; }
    }
    public class LimoDetail {
        [JsonProperty(PropertyName = "seqNo")]
        public int SeqNo { get; set; }
        [JsonProperty(PropertyName = "pointName")]
        public string PointName { get; set; }
    }

    public class GetLimoOrder_ByRowIDResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetLimoOrder_ByRowIDModel> Result { get; set; }
    }

}



