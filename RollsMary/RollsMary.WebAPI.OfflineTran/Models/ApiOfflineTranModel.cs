using Newtonsoft.Json;
using System;

namespace RollsMary.WebAPI.OfflineTran.Models {
    public class GetOfflineTranLstRt {
        [JsonProperty(PropertyName = "row_id")]
        public long? row_id { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int? comp_no { get; set; }
    }

    public class GetOfflineTranBatchLstRt {
        [JsonProperty(PropertyName = "row_id")]
        public long? row_id { get; set; }
    }

    public class SetOnlineRt {
        [JsonProperty(PropertyName = "comp_no")]
        public int? comp_no { get; set; }

        [JsonProperty(PropertyName = "start_sync_datetime")]
        public DateTime? start_sync_datetime { get; set; }

        [JsonProperty(PropertyName = "last_sync_datetime")]
        public DateTime? last_sync_datetime { get; set; }
    }

    public class GetOfflineOALstRt {
        [JsonProperty(PropertyName = "row_id")]
        public long? row_id { get; set; }

        [JsonProperty(PropertyName = "batch_id")]
        public long? batch_id { get; set; }

        [JsonProperty(PropertyName = "upd_dt")]
        public DateTime? upd_dt { get; set; }
    }

    public class GetOfflineTranDtlMappingLstRt {
        [JsonProperty(PropertyName = "row_id")]
        public long? row_id { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int? comp_no { get; set; }
    }

    public class ClearRollsMary_OfflineRt {
        [JsonProperty(PropertyName = "comp_no")]
        public int? comp_no { get; set; }
    }

    public class SetFailedOARt {
        [JsonProperty(PropertyName = "failed_oa_list_str")]
        public string failed_oa_list_str { get; set; }

        [JsonProperty(PropertyName = "batch_id")]
        public long? batch_id { get; set; }

        [JsonProperty(PropertyName = "comp_no")]
        public int? comp_no { get; set; }

        [JsonProperty(PropertyName = "failed_datetime")]
        public DateTime? failed_datetime { get; set; }
    }
}