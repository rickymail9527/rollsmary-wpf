using RollsMary.WebAPI.CISCO.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.CISCO.Models {

    public class GetCiscoActionHistoryResultModel {
        public List<GetCiscoActionHistoryResult> data_list { get; set; }
        public string code { get; set; }
        public string msg { get; set; }
    }
}