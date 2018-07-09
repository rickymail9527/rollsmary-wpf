using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_AgentSummaryDetailRt
    {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string show_type { get; set; }
        [DataMember]
        public char show_sub { get; set; }
        [DataMember]
        public string yearmth { get; set; }
        [DataMember]
        public string type { get; set; }//2018-05-31 OP#19539  Feature [一熊API] 加返回轉碼數, 即出轉碼和上下數 轉碼類型
    }
}