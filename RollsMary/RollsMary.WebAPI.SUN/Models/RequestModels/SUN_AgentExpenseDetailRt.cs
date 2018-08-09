using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_AgentExpenseDetailRt
    {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string yearmth { get; set; }
        //增加exp_type: Exp,CardExp. API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示(Branch:TeamB-MemberShip) 20180223
        [DataMember]
        public string exp_type { get; set; }
    }
}