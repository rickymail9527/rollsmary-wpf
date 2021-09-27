using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetActiveAppointmentPitRequestListRt {


        [JsonProperty(PropertyName = "createAgentCodeIn")]
        public string pCreateAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "createAgentDialCode")]
        public string pCreateDialCode { get; set; }

        [JsonProperty(PropertyName = "createAgentTel")]
        public string pCreateTel { get; set; }


    }

    public class GetActiveAppointmentPitRequestListRp {

        [JsonProperty(PropertyName = "totalActive")]
        public int? TotalActive { get; set; }

        private List<ActiveAppointmentPitRequestListModel> _DataLst = new List<ActiveAppointmentPitRequestListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<ActiveAppointmentPitRequestListModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class ActiveAppointmentPitRequestListModel {

        [JsonProperty(PropertyName = "uuid")]
        public string UUID { get; set; }


        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

    }

}