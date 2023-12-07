using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetTelLoginDeviceListRt {
        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "pageNum")]
        public int pPageNum { get; set; }

        [JsonProperty(PropertyName = "pageSize")]
        public int pPageSize { get; set; }
    }

    public class GetTelLoginDeviceListRp {
        private List<GetTelLoginDeviceModel> _Lst = new List<GetTelLoginDeviceModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetTelLoginDeviceModel> Lst { get { return _Lst; } set { _Lst = value; } }

        [JsonProperty(PropertyName = "totalCount")]
        public int TotalCount { get; set; }
    }

    public class GetTelLoginDeviceModel {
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