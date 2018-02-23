using System.Collections.Generic;

namespace RollsMary.WebAPI.CISCO.Models {
    public class GetCallerInfoResultModel {

        //[JsonProperty(PropertyName = "data_list")]
        public List<Models.CallerInfoDataLst> GetCallerInfoDataLst { get; set; }

        //[JsonProperty(PropertyName = "code")]
        public string wCode { get; set; }

        //[JsonProperty(PropertyName = "msg")]
        public string wMsg { get; set; }
    }


    public class GetCallerInfo_StaffResultModel {
        //[JsonProperty(PropertyName = "Number")]
        public string Number { get; set; }

        //[JsonProperty(PropertyName = "Name")]
        public string Name { get; set; }

        //[JsonProperty(PropertyName = "Type")]
        public string Type { get; set; }

        //[JsonProperty(PropertyName = "Title")]
        public string Title { get; set; }

        //[JsonProperty(PropertyName = "Department")]
        public string Department { get; set; }

        //[JsonProperty(PropertyName = "Gender")]
        public string Gender { get; set; }

        //[JsonProperty(PropertyName = "Language")]
        public string Language { get; set; }

        //[JsonProperty(PropertyName = "Notes")]
        public string Notes { get; set; }
    }



}