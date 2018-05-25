using RollsMary.WebAPI.YEALINK.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.YEALINK.Models {
    public class GetYealinkActionHistoryResultModel {
        public List<GetCiscoActionHistoryResult> data_list { get; set; }
        public string code { get; set; }
        public string msg { get; set; }
    }
}