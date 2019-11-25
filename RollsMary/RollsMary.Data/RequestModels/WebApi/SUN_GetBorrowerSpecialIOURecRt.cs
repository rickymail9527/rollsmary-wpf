using System;
using System.Runtime.Serialization;
//9.6 Special IOU Record Detail Y(營運單記錄明細)
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class SUN_GetBorrowerSpecialIOURecRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string reference_no { get; set; }
        [DataMember]
        public int company_no { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string locationgrp { get; set; }        
    }
}
