using Newtonsoft.Json;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetCancelAppointmentPitRequestRt : BaseRt {
        private List<CancelAppointmentPitModel> _DataLst = new List<CancelAppointmentPitModel>();

        [JsonProperty(PropertyName = "sfAppsCancelAppointmentPitList")]
        public List<CancelAppointmentPitModel> Lst { get { return _DataLst; } set { _DataLst = value; } }
    }


    public class CancelAppointmentPitModel {
        [JsonProperty(PropertyName = "uuid")]
        public string uuid { get; set; }

        [JsonProperty(PropertyName = "cancelReason")]
        public string cancelReason { get; set; }
    }

    public class SetCancelAppointmentPitRequestRp {

    }
}