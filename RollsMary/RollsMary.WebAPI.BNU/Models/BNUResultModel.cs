using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.WebAPI.BNU.Models {

    public class PushDataResultModel {
        public string result { get; set; }
        public string errReason { get; set; }
        public string errCode { get; set; }
        public long acsId { get; set; }
    }
}