using Newtonsoft.Json;
using System.Collections.Generic;
using System;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetAgentTelLoginDeviceListRt {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "pageNum")]
        public int pPageNum { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }
    }

    public class GetAgentTelLoginDeviceListRp {
        private List<GetAgentTelLoginDeviceModel> _Lst = new List<GetAgentTelLoginDeviceModel>();
        
        [JsonProperty(PropertyName = "dataList")]
        public List<GetAgentTelLoginDeviceModel> Lst { get { return _Lst; } set { _Lst = value; } }

        [JsonProperty(PropertyName = "totalCount")]
        public int TotalCount { get; set; }
    }

    public class GetAgentTelLoginDeviceModel
    {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "deviceType")]
        public string DeviceType { get; set; }

        [JsonProperty(PropertyName = "deviceName")]
        public string DeviceName { get; set; }

        [JsonProperty(PropertyName = "crtTimestamp")]
        public DateTime CrtTimestamp { get; set; }

        [JsonProperty(PropertyName = "logoutDT")]
        public DateTime? LogoutTimestamp { get; set; }
    }
}