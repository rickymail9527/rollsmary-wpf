using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace IM.WebAPI.RequestModels.IM {
    public class sendGroupMessageWithFileRt {
        [JsonProperty("responeRid")]
        public long pDeptRespRoomRid { get; set; }

        [JsonProperty("deptStatus")]
        public string pDeptStatus { get; set; }

        [JsonProperty("remark")]
        public string pRemark { get; set; }

        [JsonProperty("updUsrId")]
        public long pUpdBy { get; set; }
    }
}