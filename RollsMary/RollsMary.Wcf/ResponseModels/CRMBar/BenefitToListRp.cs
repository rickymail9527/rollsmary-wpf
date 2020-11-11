using System;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.CRMBar {
    [DataContract]
    public class BenefitToListRp : BaseRp {
        [DataMember]
        public List<BenefitToList_Data> wData { get; set; }
    }
    public class BenefitToList_Data {
        [DataMember]
        public long id { get; set; }
        [DataMember]
        public string user_condition_name { get; set; }
        [DataMember]
        public string user_condition_value { get; set; }
        [DataMember]
        public string benefit_category { get; set; }
        [DataMember]
        public string benefit_type_name { get; set; }
        [DataMember]
        public string benefit_type_icon_url { get; set; }
        [DataMember]
        public string count_total { get; set; }
        [DataMember]
        public string count_unused { get; set; }
        [DataMember]
        public int count_exchanging { get; set; }
        [DataMember]
        public int count_exchanged { get; set; }
        [DataMember]
        public int count_cancelled { get; set; }
        [DataMember]
        public DateTime? last_used_at { get; set; }
    }
}