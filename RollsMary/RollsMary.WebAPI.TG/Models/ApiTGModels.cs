using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;
using RollsMary.Share.Helper;

namespace RollsMary.WebAPI.TG.Models {
     
    // 1.1 Get AgentBal
    public class TG_GetAgentBalLst : WsMsg {
        public List<TG_GetAgentBal> data { get; set; }
        public int wMsgNo { get; set; }
        public TG_GetAgentBalLst() {
            this.Reset();
        }

        public override void Reset() {
         
            base.Reset();
            data = new List<TG_GetAgentBal>();
        }
        
    }

    public class TG_GetAgentBal {
        // public string AgentId { get; set; }
        // public string Currency { get; set; }
        public string Status { get; set; }
        public decimal Amount { get; set; }       
        public int RemainTime { get; set; }
    }

    // 1.2 Get Request ID Remain time
    public class TG_GetRequestIDRemainTime : WsMsg {
        public int RemainTime { get; set; }
        public int wMsgNo { get; set; }        

    }



}