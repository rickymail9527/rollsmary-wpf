using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2
{
    public class GetSystemMaintenanceRt : BaseRt {
        [JsonProperty(PropertyName = "pLangCd")]
        public string pLangCd { get; set; }
    }

    public class GetSystemMaintenanceApiRt : BaseReq {
        [JsonProperty(PropertyName = "langCode")]
        public string LangCode { get; set; }
    }

    public class GetSystemMaintenanceRp
    {
        [JsonProperty(PropertyName = "isMaintenance")]
        public bool? isMaintenance { get; set; }

        [JsonProperty(PropertyName = "messageText")]
        public string messageText { get; set; }
    }

    public class GetSystemMaintenance_Rp : BaseReponseModel {
        private List<GetSystemMaintenanceModel> _Lst = new List<GetSystemMaintenanceModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<GetSystemMaintenanceModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }


    public class GetSystemMaintenancResult : CoreBaseResult {
        [JsonProperty(PropertyName = "result")]
        public List<GetSystemMaintenanceModel> Result { get; set; }
    }

    public class GetSystemMaintenanceModel {
        [JsonProperty(PropertyName = "isMaintenance")]
        public string IsMaintenance { get; set; }

        [JsonProperty(PropertyName = "messageText")]
        public string MessageText { get; set; }
    }

}


