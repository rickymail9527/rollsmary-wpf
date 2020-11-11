using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetSMSGroupOptionsListRt {

    }

    public class GetSMSGroupOptionsListRp {
        private List<SMSGroupListModel> _DataLst = new List<SMSGroupListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<SMSGroupListModel> Lst { get { return _DataLst; } set { _DataLst = value; } }

    }

    public class SMSGroupListModel {
        private List<SMSTypeListModel> _SubList = new List<SMSTypeListModel>();
        [JsonProperty(PropertyName = "smsGrp")]
        public string wSMSGrp { get; set; }

        [JsonProperty(PropertyName = "smsGrpTitle")]
        public string wSMSGrpTitle { get; set; }

        [JsonProperty(PropertyName = "smsGrpSeq")]
        public short? wSMSGrpSeq { get; set; }

        [JsonProperty(PropertyName = "subList")]
        public List<SMSTypeListModel> SubList { get { return _SubList; } set { _SubList = value; } }
    }



    public class SMSTypeListModel {

        [JsonProperty(PropertyName = "smsType")]
        public string wSMSType { get; set; }

        [JsonProperty(PropertyName = "smsTypeTitle")]
        public string wDesc { get; set; }
    }

}